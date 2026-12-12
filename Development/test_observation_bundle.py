"""Optional provider-owned single acquisition, legacy shapes and hook boundaries."""
import unittest
from self_native_build_fixture import fixture,run


def prepared(archive=False):
    v=fixture()
    run(v,"""
      assert(I.observationBundleVersion==1 and type(I.GetObservation)=='function')
      local r=I.player;local fp=I:Fingerprint(r)
      assert(I:SetMetric('player','GearScore',{version=1,value=5800,profile='HUNTER',signature='GearScoreLite-3x04',snapshot=fp}))
      assert(I:SetMetric('player','GearLensScore',{version=6,value=4900,profile='MM',signature='fixture-gls',snapshot=fp}))
      Events={}
    """)
    if archive:run(v,'''I:GuildStore().G=I:Encode(I.player)
      ElvUI_InspectDataDB.captureEvidence={G=table.concat({1,I:CaptureKey(I.player),I.player.stamp,'self-native'},'\t')}
      I.archiveNameIndex=nil;I.player=nil;I.last=nil;I.group=nil''')
    run(v,"""
      Reads={character=0,decode=0,fingerprint=0,metric=0}
      for method,counter in pairs({GetCharacter='character',Decode='decode',Fingerprint='fingerprint',GetMetric='metric'})do
        local original=I[method];I[method]=function(self,...)Reads[counter]=Reads[counter]+1;return original(self,...)end
      end
    """)
    return v


class ObservationBundleTests(unittest.TestCase):
    def test_native_live_and_archive_use_one_acquisition_and_preserve_scores(self):
        for archive in (False,True):
            with self.subTest(archive=archive):
                v=prepared(archive)
                run(v,"""
                  local r,state,scores=I:GetObservation('Owner')
                  assert(r and scores and scores.gs==5800 and scores.gls==4900)
                  assert(scores.snapshot==scores.gearScore.snapshot and scores.snapshot==scores.gearLensScore.snapshot)
                  assert(scores.stamp==r.stamp and scores.activeGroup==r.activeGroup)
                  assert(Reads.character==1 and Reads.decode==(state=='C'and 1 or 0)and Reads.fingerprint==1 and Reads.metric==0)
                  assert(Calls.talent==0 and Calls.gear==0 and #Events==0)
                  assert(Equal(scores,I:GetScores('Owner')))
                  assert(I.apiVersion==3 and I.metricPipelineVersion==1 and I.selfNativeBuildVersion==1)
                """)

    def test_getscores_keeps_exact_two_returns_and_preexisting_field_set(self):
        v=prepared()
        run(v,"""
          assert(select('#',I:GetScores('Owner'))==2)
          assert(select('#',I:GetObservation('Owner'))==3)
          local scores,state=I:GetScores('Owner');assert(state=='U')
          local fields={gs=true,gls=true,gearScore=true,gearLensScore=true,snapshot=true,stamp=true,activeGroup=true}
          local n=0;for key in pairs(scores)do assert(fields[key]);n=n+1 end;assert(n==7)
          assert(select('#',I:GetScores('missing'))==2)
          assert(select('#',I:GetObservation('missing'))==3)
          local r,missing,s=I:GetObservation('missing');assert(r==nil and missing=='M'and s==nil)
        """)

    def test_predicate_runs_before_metrics_and_receives_original_record_and_context(self):
        v=prepared(True)
        run(v,"""
          local token={};local predicates=0;local old=I.ReadMetric;local metrics=0
          I.ReadMetric=function(...)metrics=metrics+1;return old(...)end
          local r,state,scores=I:GetObservation('Owner',function(record,status,context)
            predicates=predicates+1;assert(context==token and status=='C'and record.guid=='G');return false end,token)
          assert(r and state=='C'and scores==nil and predicates==1 and metrics==0 and Reads.fingerprint==0)
          local r2,state2,b=I:GetObservation('Owner',function(record,status,context)
            assert(context==token and record.guid==r.guid and status=='C');return true end,token)
          assert(r2 and b.gs==5800 and metrics==2)
        """)

    def test_predicate_errors_keep_token_identity_and_do_no_metric_or_native_work(self):
        v=prepared()
        run(v,"""
          local token={};local ok,err=pcall(I.GetObservation,I,'Owner',function()error(token,0)end)
          assert(not ok and err==token and Reads.fingerprint==0 and Reads.metric==0)
          assert(Calls.talent==0 and Calls.gear==0 and #Events==0)
          local r,state,s=I:GetObservation('Owner',42);assert(r==nil and state=='M'and s==nil)
        """)

    def test_public_getscores_override_is_honored_with_original_guid_argument(self):
        v=prepared(True)
        run(v,"""
          local scores=I.GetScores;local calls=0
          I.GetScores=function(self,key)
            calls=calls+1;assert(key=='G');local s=scores(self,key);s.gs=5900;return s,'custom' end
          local r,state,s=I:GetObservation('Owner');assert(r and state=='C'and s.gs==5900)
          assert(calls==1 and Reads.character==2 and Reads.decode==2)
        """)

    def test_missing_getscores_honors_public_metric_fallback(self):
        v=prepared(True)
        run(v,"""
          I.GetScores=nil;local r,state,s=I:GetObservation('Owner')
          assert(r and state=='C'and s.gs==5800 and s.gls==4900)
          assert(Reads.character==3 and Reads.decode==3 and Reads.metric==2)
          I.GetMetric=nil;local r2,state2,s2=I:GetObservation('Owner');assert(r2 and state2=='C'and s2==nil)
        """)

    def test_missing_and_stale_metrics_remain_unknown_and_profession_changes_rebind(self):
        v=prepared()
        run(v,"""
          I:ClearMetric('player','GearScore');local r,state,s=I:GetObservation('player')
          assert(r and state=='U'and s.gearScore==nil and s.gs==nil and s.gls==4900)
          assert(I:SetProfessions('player',{[202]=450},'fixture'))
          local nextRecord,nextState,nextScores=I:GetObservation('player')
          assert(nextRecord==r and nextState=='U'and nextScores.snapshot~=s.snapshot)
          assert(nextScores.gearScore==nil and nextScores.gearLensScore==nil)
        """)

    def test_archive_observation_graph_is_not_retained_by_service(self):
        v=prepared(True)
        run(v,"""
          do local r,state,s=I:GetObservation('Owner');assert(state=='C')
            Weak=setmetatable({r,r.equipment,r.points,s},{__mode='v'}) end
          collectgarbage('collect');collectgarbage('collect');assert(next(Weak)==nil)
          assert(I.player==nil and I.last==nil and I.group==nil)
        """)

    def test_existing_readmetric_hooks_keep_false_alias_values_and_state(self):
        v=prepared()
        run(v,"""
          I.ReadMetric=function(self,r,state,provider)
            if provider=='GearScore'then return false,state end
            return {value=false},state
          end
          local scores,state=I:GetScores('Owner')
          assert(state=='U'and scores.gs==false and scores.gls==false)
          assert(scores.gearScore==false and scores.gearLensScore.value==false)
        """)

    def test_commit_and_metric_provider_order_is_visible_to_new_observation_consumer(self):
        v=prepared()
        run(v,"""
          local order={};local producer,consumer={},{}
          I:RegisterMetricProvider(producer,function(_,kind,id)
            order[#order+1]='provider';local r=I:GetCharacter(id)
            assert(I:SetMetric(id,'GearScore',{version=1,value=5900,profile='HUNTER',signature='GearScoreLite-3x04',snapshot=I:Fingerprint(r)}))
          end)
          I:RegisterCallback(consumer,function(_,kind,id)
            if kind=='UPDATE'then
              local r,state,s=I:GetObservation(id)
              assert(order[1]=='provider'and #order==1 and not I.preparingMetrics)
              assert(r==I.player and state=='U'and s.gs==5900 and s.gearScore.snapshot==s.snapshot)
              order[#order+1]='consumer'
            end
          end)
          event('PLAYER_EQUIPMENT_CHANGED');tick();assert(#order==2 and #Errors==0)
        """)


if __name__=='__main__':unittest.main(verbosity=2)
