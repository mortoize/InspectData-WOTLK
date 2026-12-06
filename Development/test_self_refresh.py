"""Self-domain reuse and event composition through the real Lua Read/Commit API."""
from pathlib import Path
import os,unittest,zipfile
from lupa.lua51 import LuaRuntime
ROOT=Path(__file__).resolve().parents[1]/'Source/ElvUI_InspectData'
def env():
    l=LuaRuntime(unpack_returned_tuples=True)
    l.execute('''Now=100;Group=1;Rank=1;Item=123;Calls={talent=0,gear=0};Commits=0;Frames={}
      E={NewModule=function(_,n)return {GetName=function()return n end}end,RegisterModule=function()end};ElvUI={E}
      function GetTime()return Now end;function time()return Now end;function GetLocale()return 'enUS'end
      function UnitGUID(u)return (u=='player' or u=='selfalias')and 'G' or 'F'end
      function UnitIsUnit(a,b)return a=='selfalias' and b=='player'end
      function UnitClass()return 'Warrior','WARRIOR'end;function UnitName()return 'Owner'end
      function UnitLevel()return 80 end;function UnitFactionGroup()return 'Alliance'end
      function GetActiveTalentGroup()return Group end
      function GetTalentTabInfo(t) return ({'Arms','Fury','Protection'})[t],nil,t==1 and Rank or 0 end
      function GetNumTalents()return 1 end
      function GetTalentInfo(t)Calls.talent=Calls.talent+1;if InvalidTalent then return end;return 'Talent',nil,1,1,t==1 and Rank or 0 end
      function GetInventoryItemLink(u,s)Calls.gear=Calls.gear+1;if s==1 then return 'item:'..Item..':0:0:0:0:0:0:0'end end
      function GetInventoryItemTexture()return InvalidGear and true or nil end
      function CreateFrame()local f={};Frames[#Frames+1]=f
       function f:RegisterEvent()end;function f:SetScript(k,v)self[k]=v end
       function f:Hide()self.shown=false end;function f:Show()self.shown=true end;return f end
      function tick()for _,f in ipairs(Frames)do if f.shown and f.OnUpdate then f.OnUpdate(f,.101)end end end
    ''')
    archive=os.environ.get('INSPECTDATA_TEST_ARCHIVE')
    if archive:
        with zipfile.ZipFile(archive) as z:s=z.read('ElvUI_InspectData/Core.lua').decode('utf-8-sig')
    else:s=(ROOT/'Core.lua').read_text('utf-8-sig')
    l.execute(s);l.execute('''I=E.InspectData;I.HookInspectFrame=function()end;I.GuildStore=function()return {}end
      I.RefreshGroup=function()end;I.wanted={}
      I.Emit=function(self,e,id)Commits=Commits+1;assert(self.player.guid==id and self.player.gearComplete and self.player.talentsComplete)end
      I:Initialize();assert(I.player);Calls={talent=0,gear=0};Commits=0
      function event(e,a)I.worker.OnEvent(I.worker,e,a)end''');return l
class SelfRefreshTests(unittest.TestCase):
    def test_native_or_consumer_exception_stops_the_worker_and_next_event_can_recover(self):
        l=env();l.execute('''local read,commit=I.Read,I.Commit;local errors=0
          function geterrorhandler()return function()errors=errors+1;error('handler failed')end end
          I.Read=function()error('native read failed')end
          event('PLAYER_EQUIPMENT_CHANGED',1);for n=1,20 do tick()end
          assert(errors==1 and not I.selfScheduled and Commits==0)
          I.Read=read;I.Commit=function()error('consumer failed')end
          event('PLAYER_EQUIPMENT_CHANGED',1);for n=1,20 do tick()end
          assert(errors==2 and not I.selfScheduled and Commits==0)
          I.Commit=commit;event('PLAYER_EQUIPMENT_CHANGED',1);tick()
          assert(Commits==1 and not I.selfScheduled)''')
    def test_inventory_and_equipment_burst_read_gear_once_without_talents(self):
        l=env();l.execute('''local old=I.player;Item=222
          for n=1,20 do event('PLAYER_EQUIPMENT_CHANGED',1);event('UNIT_INVENTORY_CHANGED','player')end
          assert(Commits==0);tick();assert(Commits==1 and Calls.gear==17 and Calls.talent==0)
          assert(I.player.equipment[1]=='item:222:0:0:0:0:0:0:0' and I.player.ranks==old.ranks)
          assert(old.equipment[1]=='item:123:0:0:0:0:0:0:0');tick();assert(Commits==1)''')
    def test_talent_only_reuses_gear_but_group_change_refreshes_both(self):
        l=env();l.execute('''Rank=2;event('PLAYER_TALENT_UPDATE');tick()
          assert(Commits==1 and Calls.talent==3 and Calls.gear==0 and I.player.points[1]==2)
          Group=2;event('ACTIVE_TALENT_GROUP_CHANGED');tick()
          assert(Commits==2 and Calls.gear==17 and Calls.talent==6 and I.player.activeGroup==2)''')
    def test_combined_domains_commit_one_consistent_snapshot_and_ignore_foreign_units(self):
        l=env();l.execute('''event('UNIT_INVENTORY_CHANGED','raid7');tick();assert(Commits==0)
          Rank=3;Item=333;event('UNIT_INVENTORY_CHANGED','selfalias');event('PLAYER_TALENT_UPDATE');tick()
          assert(Commits==1 and Calls.talent==3 and Calls.gear==17)
          assert(I.player.points[1]==3 and I.player.equipment[1]=='item:333:0:0:0:0:0:0:0')''')
    def test_incomplete_native_data_never_publishes_and_retry_is_bounded(self):
        l=env();l.execute('''local old=I.player;InvalidTalent=true;event('PLAYER_TALENT_UPDATE');tick()
          assert(Commits==0 and I.player==old);InvalidTalent=false;Rank=2;tick()
          assert(Commits==1 and I.player.points[1]==2)
          InvalidGear=true;event('PLAYER_EQUIPMENT_CHANGED',1)
          for n=1,20 do tick()end;assert(Commits==1 and not I.selfScheduled)
          local calls=Calls.gear;tick();assert(Calls.gear==calls)
          InvalidGear=false;event('PLAYER_EQUIPMENT_CHANGED',1);tick();assert(Commits==2)''')
if __name__=='__main__':unittest.main()
