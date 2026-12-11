"""Actual InspectData provider and independently pinned native GRM talent reader."""
from functools import lru_cache
from pathlib import Path
import json,os,tempfile,zipfile
from lupa.lua51 import LuaRuntime,LuaError
import release_integration as integration
ROOT=Path(__file__).resolve().parents[1]

def source(name="Core.lua"):
    archive=os.environ.get('INSPECTDATA_TEST_ARCHIVE')
    if archive:
        with zipfile.ZipFile(archive)as z:return z.read('ElvUI_InspectData/'+name).decode('utf-8-sig')
    path=Path(os.environ.get('INSPECTDATA_WITNESS_TEST_SOURCE',ROOT/'Source/ElvUI_InspectData'))/name
    if not path.is_file():path=ROOT/'Source/ElvUI_InspectData'/name
    return path.read_text('utf-8-sig')

@lru_cache(maxsize=1)
def oracle():
    archive=os.environ.get('GRM_NATIVE_ORACLE_ARCHIVE')
    if archive:
        with zipfile.ZipFile(archive)as z:return z.read('ElvUI_GRM/Modules/SpecModel.lua').decode('utf-8-sig')
    lock=json.loads((ROOT/'Development/integration-lock.json').read_text('utf-8'))
    cache=Path(os.environ.get('WOTLK_INTEGRATION_CACHE',str(Path(tempfile.gettempdir())/'wotlk-release-integration')))
    files=integration.installer_files(integration.fetch_input(lock['products']['ElvUI_GRM'],cache,offline=True))
    return files['ElvUI_GRM/Modules/SpecModel.lua'].decode('utf-8-sig')

def run(v,code):
    try:return v.execute(code)
    except LuaError as e:
        if 'assertion failed!'in str(e):raise AssertionError(str(e))from e
        raise

def fixture():
    v=LuaRuntime(unpack_returned_tuples=True)
    v.execute('''
      Now=100;CurrentClass='HUNTER';Group=1;SelfGUID='G';Count=33;Item=123
      Calls={talent=0,gear=0};Frames={};Events={};Commits=0;Errors={};Rows={}
      for g=1,2 do Rows[g]={{},{},{}};local points=g==1 and {7,54,10}or{10,7,54}
        for tab=1,3 do for index=1,33 do Rows[g][tab][index]=math.min(5,math.max(0,points[tab]-(index-1)*5))end end
      end
      function Copy(t)if type(t)~='table'then return t end;local o={};for k,x in pairs(t)do o[k]=Copy(x)end;return o end
      function Equal(a,b)if type(a)~=type(b)then return false end;if type(a)~='table'then return a==b end
        for k,x in pairs(a)do if not Equal(x,b[k])then return false end end;for k in pairs(b)do if a[k]==nil then return false end end;return true end
      E={NewModule=function(_,n)return {GetName=function()return n end}end,RegisterModule=function()end};ElvUI={E}
      GRM335={Enabled=true,Modules={},Util={Trim=function(t)return tostring(t or '')end,DeepCopy=Copy,Clamp=function(v,a,b)return math.max(a,math.min(b,v))end}}
      function GetTime()return Now end;function time()return math.floor(Now)end;function GetLocale()return 'enUS'end
      function UnitGUID(u)if u=='player'or u=='selfalias'then return SelfGUID elseif u=='target'or u=='foreign'then return 'F'end end
      function UnitIsUnit(a,b)return (a=='player'or a=='selfalias')and(b=='player'or b=='selfalias')end
      function UnitClass()return 'FixtureClass',CurrentClass end
      function UnitName(u)return (u=='player'or u=='selfalias')and'Owner'or'Foreign'end
      function UnitLevel()return 80 end;function UnitFactionGroup()return 'Alliance'end
      function GetRealmName()return 'FixtureRealm'end;function GetGuildInfo()return 'FixtureGuild'end
      function GetActiveTalentGroup()return Group end;function GetNumTalentGroups()return 2 end
      function GetTalentTabInfo(tab,inspect,pet,group)
        local sum=0;for _,rank in ipairs(Rows[group or Group][tab])do sum=sum+rank end
        return NativeNames[CurrentClass][tab],nil,sum
      end
      function GetNumTalents()return Count end
      function GetTalentInfo(tab,index,inspect,pet,group)
        Calls.talent=Calls.talent+1;if InvalidTalent then return nil end
        local tier,column=math.floor((index-1)/3)+1,(index-1)%3+1
        if index==3 or index==33 then column=4 end
        if MetaMode=='duplicate'and index==2 then tier,column=1,1 end
        if MetaMode=='tier_zero'then tier=0 end;if MetaMode=='tier_high'then tier=12 end
        if MetaMode=='column_zero'then column=0 end;if MetaMode=='column_high'then column=5 end
        return 'Talent'..tab..':'..index,nil,tier,column,Rows[group or Group][tab][index]
      end
      function GetInventoryItemLink(u,s)Calls.gear=Calls.gear+1;if s==1 then return 'item:'..Item..':0:0:0:0:0:0:0'end end
      function GetInventoryItemTexture()return InvalidGear and true or nil end
      function geterrorhandler()return function(err)Errors[#Errors+1]=tostring(err)end end
      function CreateFrame()local f={events={}};Frames[#Frames+1]=f
        function f:RegisterEvent(e)self.events[e]=true end;function f:SetScript(k,fn)self[k]=fn end
        function f:Hide()self.shown=false end;function f:Show()self.shown=true end;return f end
      function tick()Now=Now+.101;for _,f in ipairs(Frames)do if f.shown and f.OnUpdate then f.OnUpdate(f,.101)end end end
    ''')
    v.execute(source());v.execute('''I=E.InspectData
      for n=1,30 do local k,value=debug.getupvalue(I.Read,n);if k=='trees'then NativeNames=value;break end end
      assert(NativeNames)
      local emit=I.Emit;I.Emit=function(self,event,id)
        Events[#Events+1]={event=event,id=id};if event=='UPDATE'then Commits=Commits+1 end
        return emit(self,event,id)
      end
    ''')
    v.execute(oracle());v.execute(source("Options.lua"))
    v.execute('''M=GRM335.SpecModel;I:Initialize();assert(I.player)
      Calls={talent=0,gear=0};Events={};Commits=0
      function event(e,a)I.worker.OnEvent(I.worker,e,a)end
      function Verify(r)
        local before=Calls.talent;local native=M.ReadGroup(CurrentClass,false,Group)
        assert(Calls.talent-before==3*math.floor(Count))
        local w=assert(r.selfNativeBuild)
        assert(I.selfNativeBuildVersion==1 and w.version==1 and w.class==CurrentClass and w.activeGroup==Group)
        assert(w.signature==native.signature and Equal(w.ranks,native.ranks)and Equal(r.points,native.points))
        assert(r.revision>0 and r.guid==SelfGUID and r.state=='U')
      end
    ''')
    return v
