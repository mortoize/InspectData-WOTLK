"""Tooltip leases exercise the existing native inspect queue, not another timer."""
from pathlib import Path
import unittest
from lupa.lua51 import LuaRuntime
ROOT=Path(__file__).resolve().parents[1]
def env():
 l=LuaRuntime(unpack_returned_tuples=True)
 l.execute("""
 now=100;shift=true;sent={};units={player='SELF',mouseover='A',target='T',raid1='R'};frames={}
 E={myguid='SELF',NewModule=function(_,n)return {GetName=function()return n end}end,
  RegisterModule=function()end};ElvUI={E};NONE='None'
 function GetTime()return now end;function time()return now end;function GetLocale()return 'enUS'end
 function UnitGUID(u)return units[u]end;function UnitIsUnit(a,b)return units[a]~=nil and units[a]==units[b]end
 function UnitIsPlayer()return true end;function UnitIsConnected()return true end
 function UnitIsVisible()return not invisible end;function CanInspect()return not outOfRange end
 function InCombatLockdown()return combat end;function UnitClass()return 'Warrior','WARRIOR'end
 function UnitName(u)return u end;function UnitLevel()return 80 end
 function UnitFactionGroup()return 'Alliance'end;function GetRealmName()return 'Realm'end
 function GetNumRaidMembers()return 0 end;function GetNumPartyMembers()return 0 end
 function GetActiveTalentGroup()return 1 end
 function GetTalentTabInfo(t)return ({'Arms','Fury','Protection'})[t],nil,t==1 and 1 or 0 end
 function GetNumTalents()return 1 end
 function GetTalentInfo(t)return 'Talent',nil,1,1,t==1 and 1 or 0 end
 function GetInventoryItemLink(u,s)if s==1 then return 'item:123:0:40001:0:0:0:0:0'end end
 function GetItemInfo()return 'Item',nil,nil,264 end
 function CreateFrame()local f={};frames[#frames+1]=f
  function f:SetScript(k,v)self[k]=v end;function f:RegisterEvent()end
  function f:HookScript(k,v)self[k]=v end;function f:Show()self.shown=true end
  function f:Hide()self.shown=false end;return f end
 function NotifyInspect(u)sent[#sent+1]={u,now,UnitGUID(u)}end
 function hooksecurefunc(name,fn)local old=_G[name];_G[name]=function(...)local r=old(...);fn(...);return r end end
 InspectFrame={shown=false,unit='raid1',IsShown=function(self)return self.shown end,HookScript=function(self,k,v)self[k]=v end}
 """)
 l.execute((ROOT/'Source/ElvUI_InspectData/Core.lua').read_text('utf-8-sig'))
 l.execute('I=E.InspectData;I:Initialize();sent={}')
 return l
class TooltipQueueTests(unittest.TestCase):
 def test_twenty_tooltips_share_one_request_and_do_not_steal_hover_owner(self):
  l=env();l.execute("""
   I:WatchUnit('GearLens','target')
   for n=1,20 do units.mouseover='A'..n;I:WatchTooltip('ElvUI','mouseover');I:Tick();now=now+.05 end
   assert(#sent==1 and I.hover.owner=='GearLens' and I.tooltip.guid=='A20')
   now=107;I:Tick();assert(#sent==2 and sent[2][3]=='A20')
  """)
 def test_combat_manual_and_external_inspect_keep_shared_priority(self):
  l=env();l.execute("""
   I:WatchTooltip('ElvUI','mouseover');combat=true;I:Tick();assert(#sent==0)
   combat=false;InspectFrame.shown=true;I:Tick();assert(#sent==0)
   NotifyInspect('raid1');assert(#sent==1 and I.lastRequestAt==100)
   InspectFrame.shown=false;InspectFrame.OnHide();now=102.99;I:Tick();assert(#sent==1)
   now=103;I:Tick();assert(#sent==2 and sent[2][1]=='mouseover')
  """)
 def test_guid_swap_and_late_reply_never_commit_to_another_character(self):
  l=env();l.execute("""
   I:WatchTooltip('ElvUI','mouseover');I:Tick();units.mouseover='B'
   I:WatchTooltip('ElvUI','mouseover');I:Ready('A');assert(not I.last)
   now=107;I:Tick();assert(#sent==2 and sent[2][3]=='B')
   I:Ready('A');assert(not I.last);I:Ready('B');assert(not I.last)
   now=now+.8;I:Tick()
   assert(I.last and I.last.guid=='B' and I.last.equipment[1]=='item:123:0:40001:0:0:0:0:0')
   assert(not I.foreground)
  """)
 def test_range_loss_timeout_and_same_guid_retry_are_bounded(self):
  l=env();l.execute("""
   I:WatchTooltip('ElvUI','mouseover');outOfRange=true;I:Tick();assert(#sent==0)
   outOfRange=false;now=111.99;I:Tick();assert(#sent==0)
   now=112;I:Tick();assert(#sent==1)
   now=113;I:Tick();assert(#sent==1)
   I:WatchTooltip('ElvUI',nil);I:WatchTooltip('ElvUI','mouseover')
   now=119;I:Tick();assert(#sent==2)
   local retry=I.tooltip.nextTry;I:WatchTooltip('ElvUI','mouseover');assert(I.tooltip.nextTry==retry)
  """)
 def test_complete_live_record_is_reused_and_hidden_tooltip_cancels_only_its_lease(self):
  l=env();l.execute("""
   I:WatchTooltip('ElvUI','mouseover');I:Tick();I:Ready('A');now=now+.8;I:Tick()
   local r=I:GetCharacter('mouseover');assert(r.specName=='Arms')
   I:WatchUnit('GearLens','mouseover');I:WatchUnit('GearLens',nil)
   I:RefreshGroup();InspectFrame.OnHide();assert(I.last==r)
   now=108;I:Tick();assert(#sent==1)
   I:WatchUnit('GearLens','target');I:WatchTooltip('ElvUI',nil)
   assert(I.tooltip==nil and I.hover.owner=='GearLens' and I.hover.guid=='T'and I.last==nil)
  """)
if __name__=='__main__':unittest.main()
