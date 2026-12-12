"""Self-only additive live talent data, native equivalence and producer lifecycle."""
import unittest
from self_native_build_fixture import fixture,run

class SelfNativeBuildTests(unittest.TestCase):
    def test_all_classes_and_active_groups_match_actual_native_reader_including_zero_ranks(self):
        classes=['DEATHKNIGHT','DRUID','HUNTER','MAGE','PALADIN','PRIEST','ROGUE','SHAMAN','WARLOCK','WARRIOR']
        for cls in classes:
            for group in (1,2):
                with self.subTest(class_token=cls,active_group=group):
                    v=fixture();v.globals().CurrentClass=cls;v.globals().Group=group
                    run(v,"local before=Calls.talent;local r=assert(I:Read('player',false));assert(Calls.talent-before==99);Verify(r)")
                    run(v,"local r=I:Read('player',false);assert(r.selfNativeBuild.signature:find(':0',1,true)and not r.ranks:find(':0',1,true))")

    def test_self_alias_is_supported_but_foreign_and_inspect_reads_have_no_native_build(self):
        for unit,inspect,expected in [('player',False,True),('selfalias',False,True),('target',False,False),('target',True,False),('player',True,False)]:
            with self.subTest(unit=unit,inspect=inspect):
                v=fixture();v.globals().Token=unit;v.globals().Inspect=inspect;v.globals().Expected=expected
                run(v,"local r=assert(I:Read(Token,Inspect));assert((r.selfNativeBuild~=nil)==Expected);if Expected then Verify(r)end")

    def test_gear_only_burst_reuses_read_only_build_without_any_talent_reads(self):
        v=fixture();run(v,"Old=I.player;OldCopy=Copy(Old);Item=222;for i=1,30 do event('PLAYER_EQUIPMENT_CHANGED',1);event('UNIT_INVENTORY_CHANGED','player')end;tick()")
        run(v,"assert(Commits==1 and Calls.talent==0 and Calls.gear==17 and I.player.revision>Old.revision)")
        run(v,"assert(I.player.selfNativeBuild and rawequal(I.player.selfNativeBuild,Old.selfNativeBuild)and Equal(Old,OldCopy));Verify(I.player)")

    def test_talent_only_refresh_replaces_build_and_preserves_prior_snapshot(self):
        v=fixture();run(v,"Old=I.player;OldCopy=Copy(Old);Rows[1][2][1]=4;Rows[1][2][12]=1;event('PLAYER_TALENT_UPDATE');tick()")
        run(v,"assert(Commits==1 and Calls.talent==99 and Calls.gear==0 and Equal(Old,OldCopy))")
        run(v,"assert(not rawequal(I.player.selfNativeBuild,Old.selfNativeBuild)and I.player.selfNativeBuild.signature~=Old.selfNativeBuild.signature);Verify(I.player)")

    def test_guid_class_and_active_group_changes_cannot_reuse_old_build(self):
        changes={'guid':"SelfGUID='NewG'",'class':"CurrentClass='MAGE'",'group':"Group=2"}
        for name,change in changes.items():
            with self.subTest(changed=name):
                v=fixture();run(v,"local old=I.player;Old=old.selfNativeBuild;"+change+";local r=assert(I:Read('player',false,{talents=true,gear=true}));assert(Calls.talent==99 and Calls.gear==17 and not rawequal(r.selfNativeBuild,Old));Verify(r)")

    def test_encode_fingerprints_and_metric_bindings_ignore_live_native_build(self):
        v=fixture();run(v,"""
          local r=I.player;local bare=Copy(r);bare.selfNativeBuild=nil
          assert(r.selfNativeBuild and I:Encode(r)==I:Encode(bare))
          assert(I:Fingerprint(r)==I:Fingerprint(bare)and I:ComputationFingerprint(r)==I:ComputationFingerprint(bare))
          local fp=I:Fingerprint(r)
          assert(I:SetMetric('player','GearScore',{version=1,value=5800,profile='HUNTER',signature='GearScoreLite-3x04',snapshot=fp}))
          assert(I:GetMetric('player','GearScore').snapshot==fp and I:GetMetric('player','GearScore').value==5800)
          local decoded=assert(I:Decode(r.guid,I:Encode(r)));assert(decoded.selfNativeBuild==nil and decoded.revision==nil)
        """)

    def test_self_build_is_ready_before_metric_providers_and_update_consumers(self):
        v=fixture();run(v,"""
          local producer,consumer={},{};local order={}
          I:RegisterMetricProvider(producer,function(_,kind,id)
            assert(kind=='UPDATE'and I.preparingMetrics);local r=assert(I:GetCharacter(id))
            assert(r.selfNativeBuild and r.selfNativeBuild.signature)
            order[#order+1]='provider'
            assert(I:SetMetric(id,'GearScore',{version=1,value=5800,profile='HUNTER',signature='GearScoreLite-3x04',snapshot=I:Fingerprint(r)}))
          end)
          I:RegisterCallback(consumer,function(_,kind,id)
            if kind=='UPDATE'then
              assert(not I.preparingMetrics and #order==1 and order[1]=='provider')
              local r=I:GetCharacter(id);assert(r.selfNativeBuild and I:GetMetric(id,'GearScore').snapshot==I:Fingerprint(r))
              order[#order+1]='consumer'
            end
          end)
          event('PLAYER_TALENT_UPDATE');tick();assert(Commits==1 and #order==2 and #Errors==0)
        """)

    def test_native_failure_keeps_previous_build_and_recovers_on_a_new_event(self):
        v=fixture();run(v,"Old=I.player;OldCopy=Copy(Old);InvalidTalent=true;event('PLAYER_TALENT_UPDATE');for i=1,10 do tick()end")
        run(v,"assert(Commits==0 and I.player==Old and Equal(Old,OldCopy)and not I.selfScheduled)")
        run(v,"InvalidTalent=false;event('PLAYER_TALENT_UPDATE');tick();assert(Commits==1 and I.player~=Old and I.player.selfNativeBuild);Verify(I.player)")

    def test_partial_or_ambiguous_native_metadata_omits_only_optional_build(self):
        for mode in ('duplicate','tier_zero','tier_high','column_zero','column_high'):
            with self.subTest(metadata=mode):
                v=fixture();v.globals().MetaMode=mode
                run(v,"local r=assert(I:Read('player',false));assert(r.talentsComplete and r.selfNativeBuild==nil and Calls.talent==99)")
        for rank in (-1,2.5,6):
            with self.subTest(rank=rank):
                v=fixture();v.globals().BadRank=rank
                run(v,"Rows[1][1][1]=BadRank;local r=assert(I:Read('player',false));assert(r.selfNativeBuild==nil and r.talentsComplete)")

    def test_fractional_native_talent_count_does_not_advertise_optional_build(self):
        v=fixture();run(v,"Count=33.5;local r=assert(I:Read('player',false));assert(r.selfNativeBuild==nil and Calls.talent==99)")

    def test_legacy_record_without_build_remains_usable_and_next_talent_read_restores_capability(self):
        v=fixture();run(v,"I.player.selfNativeBuild=nil;event('PLAYER_EQUIPMENT_CHANGED',1);tick();assert(Commits==1 and Calls.talent==0 and I.player.selfNativeBuild==nil)")
        run(v,"event('PLAYER_TALENT_UPDATE');tick();assert(Commits==2 and Calls.talent==99 and I.player.selfNativeBuild);Verify(I.player)")

    def test_mismatched_prior_build_metadata_is_not_reexported_by_gear_reuse(self):
        for change in ("w.version=2","w.class='MAGE'","w.activeGroup=2"):
            with self.subTest(prior_metadata=change):
                v=fixture();run(v,"local w=assert(I.player.selfNativeBuild);"+change+";event('PLAYER_EQUIPMENT_CHANGED',1);tick();assert(I.player.selfNativeBuild==nil and Commits==1 and Calls.talent==0)")

    def test_foreign_archive_and_purge_do_not_persist_or_remove_current_self_build(self):
        v=fixture();run(v,"""
          local selfBuild=assert(I.player.selfNativeBuild)
          local foreign=assert(I:Read('target',true))
          -- This test isolates optional-build serialization after acceptance;
          -- request/confirmation behavior is exercised by test_capture_evidence.
          foreign.captureVerified=true;I:Commit('target',foreign);I.last=nil
          local archived,state=I:GetCharacter('F');assert(state=='C'and archived.selfNativeBuild==nil)
          I:PurgeStorage();assert(I.player.selfNativeBuild==selfBuild)
          I.last=nil;assert(I:GetCharacter('F')==nil and I:GetCharacter('player')==I.player)
        """)

    def test_repeated_talent_and_gear_refreshes_release_old_graphs(self):
        v=fixture();run(v,"""
          local records=setmetatable({},{__mode='k'});local builds=setmetatable({},{__mode='k'})
          for i=1,60 do records[I.player]=true;builds[assert(I.player.selfNativeBuild)]=true;event('PLAYER_TALENT_UPDATE');tick()end
          records[I.player]=true;builds[I.player.selfNativeBuild]=true
          collectgarbage('collect');local nr,nb=0,0;for _ in pairs(records)do nr=nr+1 end;for _ in pairs(builds)do nb=nb+1 end
          assert(nr==1 and nb==1)
          local witness=I.player.selfNativeBuild
          for i=1,60 do records[I.player]=true;event('PLAYER_EQUIPMENT_CHANGED',1);tick();assert(I.player.selfNativeBuild==witness)end
          records[I.player]=true;collectgarbage('collect');nr=0;for _ in pairs(records)do nr=nr+1 end;assert(nr==1)
        """)

if __name__=='__main__':unittest.main(verbosity=2)
