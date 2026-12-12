"""Actual Core request ownership, foreign lifetime and useful tooltip recovery."""
import unittest
from test_capture_evidence import fixture,run

def foreign():
    v=fixture()
    run(v, '''
      GetNumRaidMembers=function()return 0 end
      GetGuildInfo=function(u)if u=='player'then return Guild end end
      I:RefreshGroup();Links.A=outfit(51000,true)
      InspectFrame={shown=true,unit='target',IsShown=function(s)return s.shown end,
        HookScript=function(s,k,f)s[k]=f end}
      I:HookInspectFrame()
      function closeInspect()InspectFrame.shown=false;InspectFrame.OnHide()end
    ''')
    return v

class TooltipRecoveryTests(unittest.TestCase):
    def test_inventory_and_talent_event_order_produce_same_confirmed_gemless_input(self):
        for before in [True,False]:
            with self.subTest(inventory_before_talents=before):
                v=fixture();run(v,"I:SetAutoCapture('group',false);Links.A=outfit(51000,false);I:Request('raid1',true);I:Tick()")
                if before:run(v,"event('UNIT_INVENTORY_CHANGED','raid1')")
                run(v,"I:Ready('A')")
                if not before:run(v,"event('UNIT_INVENTORY_CHANGED','raid1')")
                run(v,"settle();assert(I.group.members.A.done and I:IsCaptureVerified(I:GetCharacter('raid1')))")

    def test_repeated_talent_reply_does_not_restart_stable_confirmation(self):
        v=fixture();run(v,"Links.A=outfit(51000,true);begin('raid1');step(.5);I:Ready('A');step(.5);assert(I.group.members.A.done)")

    def test_structured_native_gems_can_confirm_raw_zero_gem_links(self):
        v=fixture();run(v,"Links.A=outfit(51000,false);function GetItemGem(_,n)if n==1 then return 'Gem','item:40111:0:0:0:0:0:0:0'end end;begin('raid1');settle();assert(I.group.members.A.done)")

    def test_visible_target_preempts_answered_background_at_native_request_gap(self):
        v=fixture();run(v, '''
          I:SetAutoCapture('group',false);I:Request('raid1',false,'group');I:Tick();I:Ready('A')
          Now=100.1;I:WatchUnit('visible','raid2');step(2.8);assert(not RequestUnits.B)
          Now=103;I:Tick();assert(RequestUnits.B==1 and not I.group.members.A.done)
          I:Ready('A');assert(not I.reply)
          I:Ready('B');settle();assert(not I.group.members.B.done,'Preempted request accepted without its inventory response')
          event('UNIT_INVENTORY_CHANGED','raid2');settle()
          assert(I.group.members.B.done and not I.group.members.A.done)
        ''')

    def test_preemption_never_takes_an_unanswered_or_manual_native_request(self):
        v=fixture();run(v, '''
          I:SetAutoCapture('group',false);I:Request('raid1',false,'group');I:Tick()
          I:WatchUnit('visible','raid2');step(3);assert(not RequestUnits.B)
          InspectFrame={unit='raid1',IsShown=function()return true end}
          I:Ready('A');step(1);assert(not RequestUnits.B)
        ''')

    def test_external_supersession_needs_the_new_units_inventory_response(self):
        v=fixture();run(v, '''
          begin('raid1');NotifyInspect('raid2');I:Ready()
          settle();assert(not I.group.members.B.done)
          event('UNIT_INVENTORY_CHANGED','raid1');settle();assert(not I.group.members.B.done)
          event('UNIT_INVENTORY_CHANGED','raid2');settle();assert(I.group.members.B.done)
        ''')

    def test_unchanged_inventory_notice_preserves_snapshot_metric_and_quality(self):
        v=fixture();run(v, '''
          Links.A=outfit(51000,true);begin('raid1');settle();local r=I:GetCharacter('raid1')
          assert(I:SetMetric('raid1','GearScore',{version=1,value=6447,profile='HUNTER',signature='GearScoreLite-3x04',snapshot=I:Fingerprint(r)}))
          local proof=ElvUI_InspectDataDB.captureEvidence.A
          event('UNIT_INVENTORY_CHANGED','raid1')
          assert(I:IsCaptureVerified(r)and I.group.members.A.done)
          assert(I:GetMetric('raid1','GearScore').value==6447 and ElvUI_InspectDataDB.captureEvidence.A==proof)
        ''')

    def test_foreign_inspect_close_and_rehover_reuse_native_scores_without_request(self):
        v=foreign();run(v, '''
          begin('target');settle();local r=I:GetCharacter('target');assert(I:IsCaptureVerified(r))
          assert(I:SetMetric('target','GearScore',{version=1,value=6447,profile='HUNTER',signature='GearScoreLite-3x04',snapshot=I:Fingerprint(r)}))
          closeInspect();assert(not I.last)
          I:RefreshGroup()
          local saved,state=I:GetCharacter('target');assert(saved==r and state=='C')
          Now=200;I:WatchUnit('tip','target');I:Tick()
          assert(RequestUnits.A==1 and I:GetMetric('target','GearScore').value==6447)
          I:WatchUnit('tip',nil);assert(I:GetCharacter('A')==r)
          assert(not ElvUI_InspectDataDB.members.A and not(ElvUI_InspectDataDB.metrics and ElvUI_InspectDataDB.metrics.GearScore and ElvUI_InspectDataDB.metrics.GearScore.A))
        ''')

    def test_retained_foreign_metric_recovery_stays_ram_only_after_guild_join(self):
        v=foreign();run(v, '''
          begin('target');settle();closeInspect()
          GetGuildInfo=function()return Guild end
          local r=I:GetCharacter('target');assert(r.transientForeign)
          assert(I:SetMetric('target','GearScore',{version=1,value=6447,profile='HUNTER',signature='GearScoreLite-3x04',snapshot=I:Fingerprint(r)}))
          assert(I:GetMetric('A','GearScore').value==6447)
          assert(not ElvUI_InspectDataDB.members.A)
          assert(not(ElvUI_InspectDataDB.metrics and ElvUI_InspectDataDB.metrics.GearScore and ElvUI_InspectDataDB.metrics.GearScore.A))
        ''')

    def test_foreign_cache_expires_at_300_seconds_without_sliding_on_reads(self):
        v=foreign();run(v, '''
          begin('target');settle();local r=I:GetCharacter('target');local captured=Now;closeInspect()
          Now=captured+299.99;assert(I:GetCharacter('target')==r)
          Now=captured+300;assert(not I:GetCharacter('target'))
          I:WatchUnit('tip','target');I:Tick();assert(RequestUnits.A==2)
        ''')

    def test_expired_visible_foreign_tooltip_wakes_a_sleeping_queue(self):
        v=foreign();run(v, '''
          begin('target');settle();local captured=Now;closeInspect()
          I:WatchUnit('tip','target');Now=104;I:Tick();assert(not I.worker.OnUpdate)
          Now=captured+300;I:WatchUnit('tip','target')
          assert(type(I.worker.OnUpdate)=='function','Expired visible input left the native queue asleep')
          I.worker.OnUpdate(I.worker,.5);assert(RequestUnits.A==2)
        ''')

    def test_foreign_cache_is_bounded_and_eviction_releases_metrics(self):
        v=foreign();run(v, '''
          local native=UnitGUID
          function UnitGUID(u)if u and u:match('^guest%d+$')then return u end;return native(u)end
          local base=I:Read('target',true)
          for n=1,33 do
            Now=100+n;local r={};for k,v in pairs(base)do r[k]=v end
            r.guid='guest'..n;r.name=r.guid;r.captureVerified=true;r.captureKind='native-api';r.stamp=time()
            I:Commit(r.guid,r)
            assert(I:SetMetric(r.guid,'GearScore',{version=1,value=6000+n,profile='HUNTER',signature='GearScoreLite-3x04',snapshot=I:Fingerprint(r)}))
          end
          closeInspect();assert(not I:GetCharacter('guest1'))
          assert(not I.metricTemp.GearScore.guest1)
          assert(I:GetCharacter('guest2')and I:GetCharacter('guest33'))
        ''')

    def test_expired_foreign_snapshot_graph_is_released(self):
        v=foreign();run(v, '''
          begin('target');settle();local r=I:GetCharacter('target');local captured=Now
          local weak=setmetatable({r,r.equipment},{__mode='v'});closeInspect();r=nil
          Now=captured+300;assert(not I:GetCharacter('target'))
          collectgarbage('collect');collectgarbage('collect')
          assert(not weak[1]and not weak[2],'Expired outsider snapshot retained its decoded graph')
        ''')

    def test_foreign_cache_rejects_changed_gear_and_scope(self):
        v=foreign();run(v, '''
          begin('target');settle();local r=I:GetCharacter('target');closeInspect()
          Links.A=outfit(50000,true);event('UNIT_INVENTORY_CHANGED','target')
          assert(not I:IsCaptureVerified(r));I:WatchUnit('tip','target');Now=104;I:Tick();assert(RequestUnits.A==2)
          I:Ready('A');settle();assert(I:IsCaptureVerified(I:GetCharacter('target')))
          I:WatchUnit('tip',nil);Guild='Different';assert(not I:GetCharacter('target'))
        ''')

if __name__=='__main__':unittest.main(verbosity=2)
