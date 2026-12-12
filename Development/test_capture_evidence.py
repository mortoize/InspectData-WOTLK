"""Actual Core native request/read/commit/archive pipeline, controlled 30300 APIs."""
from pathlib import Path
import os
import unittest
import zipfile
from lupa.lua51 import LuaRuntime, LuaError

ROOT = Path(__file__).resolve().parents[1]


def fixture():
    archive = os.environ.get("INSPECTDATA_TEST_ARCHIVE")
    if archive:
        with zipfile.ZipFile(archive) as z:
            source = z.read("ElvUI_InspectData/Core.lua").decode("utf-8-sig")
    else:
        source = (ROOT / "Source/ElvUI_InspectData/Core.lua").read_text("utf-8-sig")
    v = LuaRuntime(unpack_returned_tuples=True)
    v.execute('''
      Now=100;Guild='Guild';Group=1;Hooks={};Requests=0;RequestUnits={};Events={};Frames={}
      E={NewModule=function(_,n)return {GetName=function()return n end}end,RegisterModule=function()end};ElvUI={E}
      function GetTime()return Now end;function time()return math.floor(Now)end
      function GetLocale()return 'enUS'end;function GetRealmName()return 'Realm'end
      function GetGuildInfo()return Guild end
      function UnitGUID(u)return ({player='P',raid1='A',raid2='B',target='A'})[u]end
      function UnitIsUnit(a,b)return UnitGUID(a)==UnitGUID(b)end
      function UnitIsPlayer()return true end;function UnitIsConnected()return true end
      function UnitIsVisible()return true end;function CanInspect()return true end
      function InCombatLockdown()return false end
      function UnitName(u)return ({P='Owner',A='Hunter',B='Other'})[UnitGUID(u)]end
      function UnitClass()return 'Hunter','HUNTER'end;function UnitLevel()return 80 end
      function UnitRace()return 'Draenei','Draenei'end;function UnitFactionGroup()return 'Alliance'end
      function GetActiveTalentGroup()return Group end;function GetNumRaidMembers()return 2 end
      function GetNumPartyMembers()return 0 end
      function GetTalentTabInfo(t)return ({'Beast Mastery','Marksmanship','Survival'})[t],nil,t==2 and 5 or 0 end
      function GetNumTalents()return 1 end
      function GetTalentInfo(t)return 'Talent',nil,1,1,t==2 and 5 or 0 end
      function outfit(id,gems)
        local r={};for s=1,18 do if s~=4 then r[s]='item:'..(id+s)..':0:'..(gems and s==1 and 3628 or 0)..':0:0:0:0:0:80'end end;return r
      end
      Links={P=outfit(50000,true),A=outfit(28000,false),B=outfit(51000,true)}
      function GetInventoryItemLink(u,s)return (Links[UnitGUID(u)]or{})[s]end
      function GetInventoryItemTexture(u,s)return MissingTexture and s==MissingTexture or GetInventoryItemLink(u,s)and true or nil end
      function NotifyInspect(u)Requests=Requests+1;local id=UnitGUID(u);RequestUnits[id]=(RequestUnits[id]or 0)+1;if Hooks.NotifyInspect then Hooks.NotifyInspect(u)end end
      function hooksecurefunc(n,f)Hooks[n]=f end
      function geterrorhandler()return function(e)error(e)end end
      function CreateFrame()local f={};Frames[#Frames+1]=f
        function f:RegisterEvent()end;function f:SetScript(k,x)self[k]=x end
        function f:Hide()self.shown=false end;function f:Show()self.shown=true end;return f end
    ''')
    v.execute(source)
    v.execute('''
      I=E.InspectData;I:Initialize()
      I:RegisterCallback('test',function(_,event,id)Events[#Events+1]={event=event,id=id}end)
      function step(dt)Now=Now+dt;I:Tick()end
      function event(name,unit)I.worker.OnEvent(I.worker,name,unit)end
      function begin(unit)I:Request(unit,true);I:Tick();I:Ready(UnitGUID(unit))end
      function settle()step(.5);step(.5)end
      function accepted(unit)local r,s=I:GetCharacter(unit);return r,s end
    ''')
    return v


def run(v, code):
    try:
        return v.execute(code)
    except LuaError as e:
        if "assertion failed!" in str(e):
            raise AssertionError(str(e)) from e
        raise


class CaptureEvidenceTests(unittest.TestCase):
    def test_appearance_is_not_committed_then_real_gear_recovers_without_second_inspect(self):
        v = fixture()
        run(v, '''
          begin('raid1');step(2)
          assert(not I.group.members.A.done and not ElvUI_InspectDataDB.members.A)
          Links.A=outfit(51000,true);event('UNIT_INVENTORY_CHANGED','raid1');settle()
          local r,s=accepted('raid1')
          assert(r and s=='U'and I:IsCaptureVerified(r)and r.equipment[1]:find('51001',1,true))
          assert(I.group.members.A.done and RequestUnits.A==1 and not I.reply)
          assert(ElvUI_InspectDataDB.members.A and ElvUI_InspectDataDB.captureEvidence.A)
        ''')

    def test_same_guid_commit_updates_last_before_producers_read(self):
        v = fixture()
        run(v, '''
          local old=I:Read('raid1',true);old.captureVerified=true;I:Commit('raid1',old);I.last=old
          Links.A=outfit(51000,true);Now=101;local fresh=I:Read('raid1',true);fresh.captureVerified=true
          local observed
          I:RegisterMetricProvider('reader',function()observed=I:GetCharacter('raid1')end)
          I:Commit('raid1',fresh)
          assert(observed==fresh and I.last==fresh and I.group.members.A.data==fresh)
          assert(I:GetCharacter('target')==fresh)
        ''')

    def test_gemless_gear_requires_post_reply_inventory_witness(self):
        v = fixture()
        run(v, '''
          Links.A=outfit(51000,false);begin('raid1');step(1)
          assert(not I.group.members.A.done)
          event('UNIT_INVENTORY_CHANGED','raid1');settle()
          local r=accepted('raid1');assert(r and I:IsCaptureVerified(r)and r.captureKind=='inspect-inventory')
          assert(Requests==1)
        ''')

    def test_changing_input_restarts_confirmation_and_accepts_real_lower_set(self):
        v = fixture()
        run(v, '''
          Links.A=outfit(55000,true);begin('raid1');step(.5)
          Links.A=outfit(50000,true);event('UNIT_INVENTORY_CHANGED','raid1');step(.5)
          assert(not I.group.members.A.done)
          step(.5);local r=accepted('raid1');assert(r and r.equipment[1]:find('50001',1,true))
          assert(I:IsCaptureVerified(r))
        ''')

    def test_another_request_cannot_commit_previous_same_class_target(self):
        v = fixture()
        run(v, '''
          begin('raid1');NotifyInspect('raid2');I:Ready('A');step(1)
          assert(not I.group.members.A.done and not ElvUI_InspectDataDB.members.A)
          I:Ready('B');event('UNIT_INVENTORY_CHANGED','raid2');settle();assert(I.group.members.B.done and not I.group.members.A.done)
        ''')

    def test_archive_evidence_survives_reload_but_not_gear_or_stamp_changes(self):
        v = fixture()
        run(v, '''
          Links.A=outfit(51000,true);begin('raid1');settle()
          local packed=ElvUI_InspectDataDB.members.A
          local r=I:Decode('A',packed);assert(r.state=='C'and I:IsCaptureVerified(r))
          local stamp=r.stamp;Now=200;assert(I:Decode('A',packed).stamp==stamp)
          local changed=packed:gsub('51001','52001',1)
          assert(not I:IsCaptureVerified(I:Decode('A',changed)))
          assert(not I:IsCaptureVerified(I:Decode('A',packed:gsub('^%d+','199',1))))
          ElvUI_InspectDataDB.captureEvidence.A=nil
          assert(not I:IsCaptureVerified(I:Decode('A',packed)))
        ''')

    def test_unverified_legacy_archive_cannot_republish_old_or_new_metrics(self):
        v = fixture()
        run(v, '''
          local old=I:Read('raid1',true);ElvUI_InspectDataDB.members.A=I:Encode(old)
          local r=I:Decode('A',ElvUI_InspectDataDB.members.A);I.last=nil;I.group.members.A.data=r;I.group.members.A.state='C'
          local fp=I:Fingerprint(r)
          ElvUI_InspectDataDB.metrics={GearScore={A='1\t'..fp..'\tGearScoreLite-3x04\t3583\tHUNTER\t100\t100\t0'}}
          assert(not I:GetMetric('raid1','GearScore'))
          assert(not I:SetMetric('raid1','GearScore',{value=3583,version=1,profile='HUNTER',signature='GearScoreLite-3x04',snapshot=fp}))
          assert(ElvUI_InspectDataDB.members.A and ElvUI_InspectDataDB.metrics.GearScore.A)
        ''')

    def test_inventory_change_revokes_persistent_proof_even_after_temporary_state_is_dropped(self):
        v=fixture()
        run(v, '''
          Links.A=outfit(51000,true);begin('raid1');settle()
          local packed=ElvUI_InspectDataDB.members.A
          assert(I:IsCaptureVerified(I:Decode('A',packed)))
          Links.A=outfit(52000,true)
          event('UNIT_INVENTORY_CHANGED','raid1')
          assert(not ElvUI_InspectDataDB.captureEvidence.A)
          I:DropTemporary('A')
          assert(not I:IsCaptureVerified(I:Decode('A',packed)))
          assert(ElvUI_InspectDataDB.members.A==packed)
        ''')

    def test_tooltip_recovers_revoked_recent_input_with_automatic_group_capture_disabled(self):
        v=fixture()
        run(v, '''
          I:SetAutoCapture('group',false)
          Links.A=outfit(51000,true);begin('raid1');settle()
          local old=I:GetCharacter('raid1');assert(I:IsCaptureVerified(old))
          I:WatchTooltip('ElvUI','raid1');Links.A=outfit(52000,true);event('UNIT_INVENTORY_CHANGED','raid1')
          assert(not I.group.members.A.done and not I:IsCaptureVerified(old))
          step(2);assert(RequestUnits.A==2,'Recent unverified input suppressed the tooltip request')
          I:Ready('A');settle()
          assert(I:IsCaptureVerified(I:GetCharacter('raid1'))and I.group.members.A.done)
        ''')

    def test_timeout_and_guild_change_discard_unconfirmed_input(self):
        for mode in ["timeout", "guild"]:
            with self.subTest(case=mode):
                v = fixture()
                run(v, "begin('raid1')")
                run(v, "Now=Now+8.01" if mode == "timeout" else "Guild='OtherGuild'")
                run(v, "I:TryReply();assert(not I.reply and not I.group.members.A.done and not I.last)")

    def test_missing_link_with_occupied_texture_waits_and_self_stays_native(self):
        v = fixture()
        run(v, '''
          local self=I:GetCharacter('player');assert(self and I:IsCaptureVerified(self))
          Links.A[7]=nil;MissingTexture=7;begin('raid1');settle()
          assert(not I.group.members.A.done and not ElvUI_InspectDataDB.members.A)
          assert(I:GetCharacter('player')==self)
        ''')


if __name__ == "__main__":
    unittest.main()
