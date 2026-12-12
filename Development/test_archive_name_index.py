"""Archive lookup work and lifecycle through the actual Lua 5.1 provider."""
from pathlib import Path
import os,unittest,zipfile
from lupa.lua51 import LuaRuntime

ROOT=Path(__file__).resolve().parents[1]/'Source/ElvUI_InspectData'

def fixture():
    v=LuaRuntime(unpack_returned_tuples=True)
    v.execute('''Guild='Guild';Realm='Realm';Units={};Frames={};Walks=0;Visits=0
      E={NewModule=function(_,n)return {GetName=function()return n end}end,RegisterModule=function()end};ElvUI={E}
      function GetGuildInfo()return Guild end;function GetRealmName()return Realm end
      function UnitGUID(u)return Units[u]end
      function geterrorhandler()return function(message)error(message)end end
      function CreateFrame()local f={};function f:RegisterEvent()end;function f:SetScript(k,fn)self[k]=fn end;Frames[#Frames+1]=f;return f end
      local original=pairs
      function pairs(t)
        local it,s,k=original(t)
        if t~=Watched then return it,s,k end
        Walks=Walks+1
        return function(state,key)local id,value=it(state,key);if id~=nil then Visits=Visits+1 end;return id,value end,s,k
      end
    ''')
    for name in ('Core.lua','Options.lua'):
        archive=os.environ.get('INSPECTDATA_TEST_ARCHIVE')
        if archive:
            with zipfile.ZipFile(archive)as z:source=z.read('ElvUI_InspectData/'+name).decode('utf-8-sig')
        else:source=(Path(os.environ.get('INSPECTDATA_TEST_SOURCE',ROOT))/name).read_text('utf-8-sig')
        v.execute(source)
    v.execute('''I=E.InspectData;I.wanted={};Watched=I:GuildStore()
      function Record(id,name)return {guid=id,name=name,stamp=100,class='WARRIOR',level=80,race='Human',faction='Alliance',activeGroup=1,
        pointsText='71,0,0',ranks='1',gear='',gearComplete=true,talentsComplete=true}end
      function Save(id,name)local r=Record(id,name);Watched[id]=I:Encode(r);return r end
    ''')
    return v

class ArchiveNameIndexTests(unittest.TestCase):
    def test_warm_names_and_misses_walk_archive_once_without_rewriting_records(self):
        v=fixture();v.execute('''local original={};for n=1,64 do Save('G'..n,'Name'..n);original['G'..n]=Watched['G'..n]end
          for n=1,100 do local i=(n-1)%64+1;assert(I:Resolve('Name'..i)=='G'..i);assert(I:Resolve('Missing')==nil)end
          assert(Walks==1 and Visits==64,'warm name lookup repeated archive work')
          for id,text in pairs(original)do assert(Watched[id]==text)end
          local r,state=I:GetCharacter('Name17');assert(r.guid=='G17'and r.name=='Name17'and r.stamp==100 and state=='C')''')

    def test_empty_archive_caches_misses_and_direct_guid_needs_no_walk(self):
        v=fixture();v.execute('''assert(I:Resolve('Nobody')==nil);assert(I:Resolve('Nobody')==nil);assert(Walks==1 and Visits==0)
          ElvUI_InspectDataDB.members={};Watched=I:GuildStore();Save('G','Archived');Walks=0;Visits=0
          assert(I:Resolve('G')=='G');assert(Walks==0 and Visits==0)''')

    def test_live_player_group_last_and_direct_guid_keep_resolution_priority(self):
        v=fixture();v.execute('''Save('Archive','Same');Save('Same','Other')
          Units.Same='Live';local id,unit=I:Resolve('Same');assert(id=='Live'and unit=='Same')
          Units.Same=nil;I.player={guid='Player',name='Same'};id,unit=I:Resolve('Same');assert(id=='Player'and unit=='player')
          I.player=nil;I.group={members={Group={guid='Group',name='Same',unit='raid2'}}};id,unit=I:Resolve('Same');assert(id=='Group'and unit=='raid2')
          I.group=nil;I.last={guid='Last',name='Same'};assert(I:Resolve('Same')=='Last')
          I.last=nil;assert(I:Resolve('Same')=='Same');assert(Walks==0)''')

    def test_names_are_exact_and_duplicate_names_keep_first_pairs_winner(self):
        v=fixture();v.execute('''Save('A','Same');Save('B','Same');Save('C','same');Save('D','Same-Realm')
          local expected;for id,text in pairs(Watched)do if text:match('^[^\\t]*\\t([^\\t]*)\\t')=='Same'then expected=id;break end end
          assert(I:Resolve('Same')==expected);assert(I:Resolve('same')=='C');assert(I:Resolve('Same-Realm')=='D');assert(I:Resolve('SAME')==nil)''')

    def test_commit_new_guid_and_rename_are_visible_inside_update_callback(self):
        v=fixture();v.execute('''Save('A','Old');assert(I:Resolve('Old')=='A');assert(I:Resolve('New')==nil)
          local checked=0;I:RegisterCallback('consumer',function(_,event,id)if event=='UPDATE'then
            checked=checked+1;I.last=nil;assert(I:Resolve('New')=='A');assert(I:Resolve('Old')==nil)
          end end)
          Units.target='A';I:Commit('target',Record('A','New'));assert(checked==1)
          I:UnregisterCallback('consumer');assert(I:Resolve('Added')==nil)
          Units.target='B';I:Commit('target',Record('B','Added'));I.last=nil
          local r,state=I:GetCharacter('Added');assert(r.guid=='B'and r.name=='Added'and state=='C')''')

    def test_rejected_and_failed_commits_preserve_archive_and_cached_lookup(self):
        v=fixture();v.execute('''Save('A','Old');assert(I:Resolve('Old')=='A');local text=Watched.A;local walks=Walks
          Units.target='Wrong';I:Commit('target',Record('A','New'));assert(Watched.A==text and I:Resolve('New')==nil)
          Units.target='A';local encode=I.Encode;I.Encode=function()error('synthetic encoder failure')end
          assert(not pcall(I.Commit,I,'target',Record('A','New')));I.Encode=encode;I.last=nil
          assert(Watched.A==text and I:Resolve('Old')=='A'and I:Resolve('New')==nil and Walks==walks)''')

    def test_non_guild_commit_stays_transient_and_does_not_invalidate_archive(self):
        v=fixture();v.execute('''Save('A','Archived');assert(I:Resolve('Archived')=='A');local walks=Walks
          I.IsGuild=function()return false end;Units.target='B';I:Commit('target',Record('B','Transient'));I.last=nil
          assert(Watched.B==nil and I:Resolve('Transient')=='B'and I:Resolve('Archived')=='A'and Walks==walks)
          GetTime=function()return 300 end
          assert(I:Resolve('Transient')==nil and I:Resolve('Archived')=='A'and Walks==walks)''')

    def test_explicit_purge_releases_retained_foreign_records_and_temporary_metrics(self):
        v=fixture();v.execute('''
          I.IsGuild=function()return false end;Units.target='B';I:Commit('target',Record('B','Transient'));I.last=nil
          assert(I:GetCharacter('Transient'));I.metricTemp={GearScore={B='temporary'}}
          I:PurgeStorage();assert(not I:GetCharacter('Transient')and not I.metricTemp.GearScore.B)
        ''')

    def test_purge_clears_index_before_callbacks_and_releases_old_members(self):
        v=fixture();v.execute('''Save('A','Old');assert(I:Resolve('Old')=='A');local weak=setmetatable({Watched},{__mode='v'})
          local called=0;I:RegisterCallback('purge',function(_,event)if event=='PURGED'then called=called+1;assert(I:Resolve('Old')==nil)end end)
          Watched=nil;I:PurgeStorage();collectgarbage('collect');assert(called==1 and weak[1]==nil)
          Watched=I:GuildStore();Units.target='B';I:Commit('target',Record('B','New'));I.last=nil;assert(I:Resolve('New')=='B')''')

    def test_purge_releases_index_without_a_followup_read_or_callback(self):
        v=fixture();v.execute('''Save('A','Old');assert(I:Resolve('Old')=='A')
          local weak=setmetatable({Watched},{__mode='v'});Watched=nil
          I:PurgeStorage();collectgarbage('collect');assert(weak[1]==nil,'purge retained the old archive')''')

    def test_member_table_and_database_replacement_discard_cached_names(self):
        v=fixture();v.execute('''Save('A','Old');assert(I:Resolve('Old')=='A')
          ElvUI_InspectDataDB.members={B=I:Encode(Record('B','New'))};Watched=I:GuildStore()
          assert(I:Resolve('Old')==nil and I:Resolve('New')=='B')
          ElvUI_InspectDataDB={version=1,scope='Realm:Guild',members={C=I:Encode(Record('C','Third'))}}
          assert(I:Resolve('New')==nil and I:Resolve('Third')=='C')''')

    def test_scope_change_and_guild_leave_release_index_without_resolve(self):
        v=fixture();v.execute('''Save('A','Old');assert(I:Resolve('Old')=='A')
          Realm='Other';Watched=I:GuildStore();assert(Watched.A==nil);Save('B','Current');assert(I:Resolve('Old')==nil and I:Resolve('Current')=='B')
          Guild='OtherGuild';Watched=I:GuildStore();assert(Watched.B==nil);Save('C','Latest');assert(I:Resolve('Current')==nil and I:Resolve('Latest')=='C')
          local weak=setmetatable({Watched},{__mode='v'});Guild=nil;Watched=nil;ElvUI_InspectDataDB=nil
          assert(I:GuildStore()==nil);collectgarbage('collect');assert(weak[1]==nil)
          Guild='Guild';Watched=I:GuildStore();assert(I:Resolve('Latest')==nil)''')

    def test_invalid_archive_entries_cannot_hide_valid_names_or_create_records(self):
        v=fixture();v.execute('''Watched.Bad={};Watched.Short='not a record';Save('Good','Valid')
          assert(I:Resolve('Valid')=='Good');assert(I:Resolve('Absent')==nil)
          local r,state=I:GetCharacter('Bad');assert(r==nil and state=='M')
          assert(type(Watched.Bad)=='table'and Watched.Short=='not a record')''')

if __name__=='__main__':unittest.main(verbosity=2)
