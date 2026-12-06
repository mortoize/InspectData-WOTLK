-- Compact peer reports are not native inspect snapshots or calculated metrics.
local I=ElvUI[1].InspectData
I.reportedProfilesVersion=1
local allowed={v=true,c=true,r=true,a=true,s=true,g=true,l=true,p=true,t=true,o=true}
local function integer(v,lo,hi) return type(v)=="number" and v==math.floor(v) and v>=lo and v<=hi end
local function array(value,size)
 if type(value)~="table" or #value~=size then return false end
 for k in pairs(value) do if not integer(k,1,size) then return false end end
 return true
end
local function scope()
 local guild=GetGuildInfo("player")
 return guild and (GetRealmName()..":"..guild) or nil
end
local function storage()
 local key=scope();if not key then return end
 if type(ElvUI_InspectDataReports)~="table" then ElvUI_InspectDataReports={version=1,guilds={}} end
 local d=ElvUI_InspectDataReports;d.guilds=d.guilds or {};d.guilds[key]=d.guilds[key] or {}
 return d.guilds[key]
end
local function copy(value)
 if type(value)~="table" then return value end
 local result={};for k,v in pairs(value) do result[k]=copy(v) end;return result
end
function I:SetReportedProfile(key,report,source)
 if type(key)~="string" or #key>160 or type(report)~="table" or report.v~=1 or type(source)~="string" or #source>96 then return false end
 for field in pairs(report) do if not allowed[field] then return false end end
 if not integer(report.t,0,time()+300) or not integer(report.r,1,2147483647) then return false end
 if report.a~=1 and report.a~=2 then return false end
 if not array(report.s,2) or not array(report.g,2) or not array(report.l,4) or type(report.p)~="table" or #report.p>2 or not array(report.p,#report.p) then return false end
 if not array(report.o,4) then return false end
 for _,stamp in ipairs(report.o) do if not integer(stamp,0,time()+300) then return false end end
 for _,v in ipairs(report.s) do if type(v)~="string" or #v>48 then return false end end
 for _,v in ipairs(report.g) do if v~=false and (type(v)~="number" or v<0 or v>100000000 or v~=math.floor(v)) then return false end end
 for index,v in ipairs(report.l) do if index%2==0 then if type(v)~="string" or #v>96 then return false end elseif v~=false and not integer(v,0,100000000) then return false end end
 local professions={[164]=true,[165]=true,[171]=true,[182]=true,[186]=true,[197]=true,[202]=true,[333]=true,[393]=true,[755]=true,[773]=true};local seen={}
 for _,v in ipairs(report.p) do if not array(v,3) or not professions[v[1]] or seen[v[1]] or not integer(v[2],0,450) or v[3]~=false and not integer(v[3],0,100000) then return false end;seen[v[1]]=true end
 if type(report.c)~="string" or #report.c>40 or not report.c:match("^[%w%-]+$") then return false end
 local store=storage();if not store then return false end
 store[key]={data=copy(report),source=source,receivedAt=time()}
 self:Emit("REPORTED",key);return true
end
function I:GetReportedProfile(key)
 local store=storage();local record=store and store[key]
 return record and copy(record) or nil
end
function I:RemoveReportedProfile(key)
 local store=storage();if store then store[key]=nil;self:Emit("REPORTED",key) end
end
function I:ClearReportedGuild(realm,guild)
 if type(realm)~="string" or type(guild)~="string" then return false end
 local d=ElvUI_InspectDataReports
 if d and d.guilds then d.guilds[realm..":"..guild]=nil;self:Emit("REPORTED") end
 return true
end
