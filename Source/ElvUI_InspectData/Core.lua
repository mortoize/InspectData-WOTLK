local E=ElvUI and ElvUI[1]
if not E then return end
local I=E:NewModule("InspectData")
E.InspectData=I
I.apiVersion=3;I.metricPipelineVersion=1;I.selfNativeBuildVersion=1;I.observationBundleVersion=1;I.listeners={};I.metricProviders={};I.revision=0
I.captureEvidenceVersion=1
I.recentForeignVersion=1
local function clock() return GetTime and GetTime() or 0 end
local function epoch() return time and time() or 0 end
local function guid(unit) return unit and UnitGUID and UnitGUID(unit) end
local function me(unit) return unit=="player" or (UnitIsUnit and UnitIsUnit(unit,"player")) end
local function captureScope()
    return (GetRealmName and GetRealmName() or "")..":"..tostring(GetGuildInfo and GetGuildInfo("player") or "")
end
local function manual() return InspectFrame and InspectFrame:IsShown() and InspectFrame.unit end
local function inspectable(unit)
    return guid(unit) and (not UnitIsPlayer or UnitIsPlayer(unit)) and (not CanInspect or CanInspect(unit)) and
        (not UnitIsConnected or UnitIsConnected(unit)) and (not UnitIsVisible or UnitIsVisible(unit))
end
local trees={WARRIOR={"Arms","Fury","Protection"},PALADIN={"Holy","Protection","Retribution"},
 HUNTER={"Beast Mastery","Marksmanship","Survival"},ROGUE={"Assassination","Combat","Subtlety"},
 PRIEST={"Discipline","Holy","Shadow"},DEATHKNIGHT={"Blood","Frost","Unholy"},SHAMAN={"Elemental","Enhancement","Restoration"},
 MAGE={"Arcane","Fire","Frost"},WARLOCK={"Affliction","Demonology","Destruction"},DRUID={"Balance","Feral Combat","Restoration"}}
function I:RegisterCallback(owner,callback) self.listeners[owner]=callback end
function I:UnregisterCallback(owner) self.listeners[owner]=nil end
-- Producers run before consumers, independently of Lua table iteration order.
function I:RegisterMetricProvider(owner,callback)
    if owner==nil or type(callback)~="function" then return false end
    self.metricProviders[owner]=callback;return true
end
function I:UnregisterMetricProvider(owner) self.metricProviders[owner]=nil end
function I:Emit(event,id)
    if (event=="UPDATE" or event=="PROFESSIONS") and id and not self.preparingMetrics then
        self.preparingMetrics=true
        for owner,callback in pairs(self.metricProviders) do
            local ok,message=pcall(callback,owner,event,id)
            if not ok and geterrorhandler then geterrorhandler()(message) end
        end
        self.preparingMetrics=nil
    end
    for owner,callback in pairs(self.listeners) do
        local ok,message=pcall(callback,owner,event,id)
        if not ok and geterrorhandler then geterrorhandler()(message) end
    end
end
local fields={"stamp","name","class","level","race","faction","activeGroup","pointsText","ranks","gear"}
function I:Encode(record)
    local values={};for i,key in ipairs(fields) do values[i]=tostring(record[key] or "") end
    return table.concat(values,"\t")
end
-- Evidence binds the original packed observation, not profession reports or a
-- read time. Legacy packed rows remain available as unverified history.
-- Hash only immutable encoded bytes. Encode is still called every time;
-- no record identity, freshness, GUID/spec or public callback is memoized.
local captureHashes,captureKeys,captureNext={},{},1
function I:CaptureKey(record)
    local h=1;local text=self:Encode(record)
    local small=type(text)=="string"and #text<=8192
    if small and captureHashes[text]then return captureHashes[text]end
    for i=1,#text do h=(h*131+text:byte(i))%2147483647 end
    local value=string.format("%.0f",h)
    if small then
        local old=captureKeys[captureNext];if old then captureHashes[old]=nil end
        captureKeys[captureNext]=text;captureHashes[text]=value;captureNext=captureNext%32+1
    end
    return value
end

function I:IsCaptureVerified(record)
    if type(record)~="table" or record.captureVerified==false then return false end
    if record.captureScope and record.captureScope~=captureScope() then return false end
    if record.captureExpires and clock()>=record.captureExpires and
        not(self.group and self.group.members[record.guid]) then return false end
    -- Commit's existing explicit native-record input contract is retained.
    -- Read and Decode always set captureVerified themselves.
    return (record.captureGeneration or 0)==((self.captureDirty or {})[record.guid] or 0)
end
-- A small RAM-only window for confirmed outsiders. Reading never extends TTL.
function I:RecentRecord(id)
    local entry=self.recentForeign and self.recentForeign[id]
    if entry and clock()<entry.expires and entry.scope==captureScope() then return entry.record end
end
function I:PruneRecent()
    if not self.recentForeign then return end
    local now,scope=clock(),captureScope()
    if self.recentScope==scope and now<(self.recentPruneAt or 0) then return end
    self.recentScope,self.recentPruneAt=scope,now+1
    for id,entry in pairs(self.recentForeign) do
        if now>=entry.expires or entry.scope~=scope then
            self.recentForeign[id]=nil
            if self.last==entry.record then self.last=nil end
            if not(self.group and self.group.members[id]) and not(self.last and self.last.guid==id) then self:DropTemporary(id) end
        end
    end
end
function I:RememberForeign(r)
    self:PruneRecent();self.recentForeign=self.recentForeign or {}
    local count,oldest,untilAt=0
    for id,entry in pairs(self.recentForeign) do
        count=count+1
        if not untilAt or entry.expires<untilAt then oldest,untilAt=id,entry.expires end
    end
    if not self.recentForeign[r.guid] and count>=32 then
        local old=self.recentForeign[oldest];self.recentForeign[oldest]=nil
        if self.last==old.record then self.last=nil end
        if not(self.group and self.group.members[oldest]) then self:DropTemporary(oldest) end
    end
    self.recentForeign[r.guid]={record=r,expires=r.captureExpires,scope=r.captureScope}
end
function I:ClearRecentForeign()
    local entries=self.recentForeign;self.recentForeign=nil
    for id,entry in pairs(entries or {}) do
        if not(self.group and self.group.members[id]) then
            if self.last==entry.record then self.last=nil end
            self:DropTemporary(id)
        end
    end
end
function I:SameEquipment(r,unit)
    if not r or guid(unit)~=r.guid then return false end
    for slot=1,18 do if slot~=4 then
        local link=GetInventoryItemLink(unit,slot)
        local payload=link and link:match("item:([%d:%-]+)")
        if (payload and "item:"..payload or nil)~=r.equipment[slot] then return false end
        if not link and GetInventoryItemTexture and GetInventoryItemTexture(unit,slot) then return false end
    end end
    return true
end
function I:Decode(id,text)
    if type(text)~="string" or #text>16384 then return end
    local r={guid=id,state="C",equipment={},gems={}}
    local n=0
    for value in (text.."\t"):gmatch("([^\t]*)\t") do n=n+1;if not fields[n] then return end;r[fields[n]]=value end
    if n~=#fields or not trees[r.class] then return end
    r.level=tonumber(r.level);r.stamp=tonumber(r.stamp);r.activeGroup=tonumber(r.activeGroup)
    if not r.level or not r.stamp or (r.activeGroup~=1 and r.activeGroup~=2) then return end
    r.points={};r.specIndex=0;local most=0
    for v in r.pointsText:gmatch("%d+") do
        local tab=#r.points+1;r.points[tab]=tonumber(v)
        if r.points[tab]>most then most=r.points[tab];r.specIndex=tab end
    end
    if #r.points~=3 then return end
    for slot,payload in r.gear:gmatch("(%d+)=([^;]+)") do
        slot=tonumber(slot);if slot<1 or slot>18 then return end
        local item=payload:match("^[^,]+")
        if not item then return end
        r.equipment[slot]="item:"..item
        local ids={};local i=0
        for id in payload:gmatch(",(%d+)") do i=i+1;id=tonumber(id);if id>0 then ids[i]=id end end
        if next(ids) then r.gems[slot]=ids end
    end
    if r.race=="" then r.race=nil end
    r.gearComplete=true;r.talentsComplete=true;r.captureVerified=false
    local store=self:GuildStore()
    local proof=store and store[id]==text and ElvUI_InspectDataDB.captureEvidence and ElvUI_InspectDataDB.captureEvidence[id]
    if type(proof)=="string" then
        local key,stamp,kind=proof:match("^1\t(%d+)\t(%d+)\t([%w%-]+)$")
        if key==self:CaptureKey(r) and tonumber(stamp)==r.stamp and
            (kind=="inspect-gems" or kind=="inspect-inventory" or kind=="native-api" or kind=="self-native") then
            r.captureVerified=true;r.captureKind=kind
            r.captureGeneration=(self.captureAccepted or {})[id] or 0
        end
    end
    return r
end
function I:GuildStore()
    local guild=GetGuildInfo and GetGuildInfo("player")
    if not guild then self.archiveNameIndex=nil;self.archiveNameStore=nil;return end
    local scope=(GetRealmName and GetRealmName() or "")..":"..guild
    local db=ElvUI_InspectDataDB
    if type(db)~="table" or db.version~=1 or db.scope~=scope then
        db={version=1,scope=scope,members={}};ElvUI_InspectDataDB=db
    end
    if type(db.members)~="table" then db.members={} end
    if self.archiveNameStore~=db.members then
        self.archiveNameIndex=nil;self.archiveNameStore=db.members
    end
    return db.members
end
function I:IsGuild(unit)
    local own=GetGuildInfo and GetGuildInfo("player")
    return own and GetGuildInfo(unit)==own or false
end
function I:ArchiveInfo()
    local count,bytes=0,0
    local store=self:GuildStore()
    for id,text in pairs(store or {}) do count=count+1;bytes=bytes+#id+#text end
    if store then for id,text in pairs(ElvUI_InspectDataDB.professions or {}) do
        if not store[id] then count=count+1 end
        bytes=bytes+#id+#text
    end end
    if store then for _,values in pairs(ElvUI_InspectDataDB.metrics or {}) do
        for id,text in pairs(values) do bytes=bytes+#id+#text end
    end end
    if store then for id,text in pairs(ElvUI_InspectDataDB.captureEvidence or {}) do bytes=bytes+#id+#text end end
    return count,bytes
end
-- Consumer-owned scalar results, bound to an immutable input snapshot. The
-- service knows neither the scoring formula nor GearLens profile definitions.
function I:Fingerprint(r)
    if not r then return end
    local store=self:GuildStore()
    local prof=(self.professionTemp or {})[r.guid] or
        (store and ElvUI_InspectDataDB.professions and ElvUI_InspectDataDB.professions[r.guid]) or ""
    local h=1
    for _,part in ipairs({self:Encode(r),prof}) do
        for i=1,#part do h=(h*131+part:byte(i))%2147483647 end
        h=(h*131+9)%2147483647
    end
    return string.format("%.0f",h)
end
-- A provider may reuse calculation work while issuing fresh snapshot metadata.
-- Presence of a profession report matters; its timestamp/provider label does not.
function I:ComputationFingerprint(r)
    if not r then return end
    local store=self:GuildStore()
    local prof=(self.professionTemp or {})[r.guid] or
        (store and ElvUI_InspectDataDB.professions and ElvUI_InspectDataDB.professions[r.guid])
    local payload=prof and ("known:"..(prof:match("^[^\t]*\t[^\t]*\t(.*)$") or prof)) or "missing"
    local encoded=self:Encode(r):gsub("^[^\t]*\t","",1)
    local h=1
    for _,part in ipairs({encoded,payload}) do
        for i=1,#part do h=(h*131+part:byte(i))%2147483647 end
        h=(h*131+9)%2147483647
    end
    return string.format("%.0f",h)
end
function I:ReadMetric(r,state,provider,snapshotKey)
    if not self:IsCaptureVerified(r) then return end
    if type(provider)~="string" or not provider:match("^[%w_]+$") or #provider>32 then return end
    local store=self:GuildStore();local db=ElvUI_InspectDataDB
    local text=(self.metricTemp and self.metricTemp[provider] or {})[r.guid] or
        (store and db.metrics and db.metrics[provider] and db.metrics[provider][r.guid])
    if not text then return end
    local version,snapshot,signature,value,profile,stamp,computed,partial=text:match(
        "^(%d+)\t([^\t]+)\t([^\t]+)\t(%d+)\t([^\t]+)\t(%d+)\t(%d+)\t([01])$")
    if not version or snapshot~=(snapshotKey or self:Fingerprint(r)) then return end
    return {version=tonumber(version),snapshot=snapshot,signature=signature,value=tonumber(value),
        profile=profile,stamp=tonumber(stamp),computedAt=tonumber(computed),partial=partial=="1"},state
end
function I:GetMetric(key,provider)
    local r,state=self:GetCharacter(key);if not r then return end
    return self:ReadMetric(r,state,provider)
end
-- Both metrics are resolved against the same immutable gear/talent input.
-- Absent/ineligible metrics remain nil, never fabricated zeroes.
local function scoreBundle(r,fingerprint,gs,gls)
    return {gs=gs and gs.value,gls=gls and gls.value,
        gearScore=gs,gearLensScore=gls,snapshot=fingerprint,stamp=r.stamp,activeGroup=r.activeGroup}
end
local function scoresForRecord(self,r,state)
    local fingerprint=self:Fingerprint(r)
    local gs=self:ReadMetric(r,state,"GearScore",fingerprint)
    local gls=self:ReadMetric(r,state,"GearLensScore",fingerprint)
    return scoreBundle(r,fingerprint,gs,gls)
end
function I:GetScores(key)
    local r,state=self:GetCharacter(key);if not r then return nil,state end
    return scoresForRecord(self,r,state),state
end
local nativeGetScores=I.GetScores
-- Optional record predicate rejects consumer-ineligible input before any score
-- work. It receives the original read-only record and opaque caller context.
function I:GetObservation(key,accept,context)
    if accept~=nil and type(accept)~="function" then return nil,"M",nil end
    local r,state=self:GetCharacter(key)
    if type(r)~="table" or (state~="U" and state~="C") then return nil,state,nil end
    if accept and not accept(r,state,context) then return r,state,nil end
    local scores
    if self.GetScores==nativeGetScores then scores=scoresForRecord(self,r,state)
    elseif type(self.GetScores)=="function" then scores=self:GetScores(r.guid)
    elseif type(self.GetMetric)=="function" then
        local fingerprint=self:Fingerprint(r)
        local gs=self:GetMetric(r.guid,"GearScore")
        local gls=self:GetMetric(r.guid,"GearLensScore")
        scores=scoreBundle(r,fingerprint,gs,gls)
    end
    return r,state,scores
end
-- Remove only one provider's current metric; historical GRM builds are untouched.
-- Used when a provider changes model or discovers incomplete native item data.
function I:ClearMetric(key,provider)
    if type(provider)~="string" or not provider:match("^[%w_]+$") or #provider>32 then return false end
    local r=self:GetCharacter(key);if not r then return false end
    local store=self:GuildStore();local changed=false
    local temporary=self.metricTemp and self.metricTemp[provider]
    local persistent=store and ElvUI_InspectDataDB.metrics and ElvUI_InspectDataDB.metrics[provider]
    for _,values in pairs({temporary=temporary,persistent=persistent}) do
        if values[r.guid] then values[r.guid]=nil;changed=true end
    end
    if changed and not self.preparingMetrics then self:Emit("METRIC",r.guid) end
    return changed
end
function I:SetMetric(key,provider,result)
    if type(provider)~="string" or not provider:match("^[%w_]+$") or #provider>32 or type(result)~="table" then return false end
    local r=self:GetCharacter(key);if not r or not self:IsCaptureVerified(r) then return false end
    local value,version=result.value,result.version
    if type(value)~="number" or value<0 or value>100000000 or value~=math.floor(value) or
        type(version)~="number" or version<1 or version>1000000 or version~=math.floor(version) or
        type(result.profile)~="string" or not result.profile:match("^[%w_]+$") or #result.profile>32 or
        type(result.signature)~="string" or result.signature=="" or #result.signature>160 or result.signature:find("[\t\r\n]") or
        result.snapshot~=self:Fingerprint(r) then return false end
    local text=table.concat({version,result.snapshot,result.signature,value,result.profile,r.stamp,epoch(),result.partial and 1 or 0},"\t")
    local id,unit=self:Resolve(key);local store=self:GuildStore()
    local target
    if not r.transientForeign and store and ((unit and self:IsGuild(unit)) or (not unit and store[id])) then
        local db=ElvUI_InspectDataDB;db.metrics=db.metrics or {};db.metrics[provider]=db.metrics[provider] or {}
        target=db.metrics[provider]
    elseif (self.group and self.group.members[id]) or (self.last and self.last.guid==id) or (self.player and self.player.guid==id) or self:RecentRecord(id) then
        self.metricTemp=self.metricTemp or {};self.metricTemp[provider]=self.metricTemp[provider] or {}
        target=self.metricTemp[provider]
    else return false end
    if target[id]==text then return true end
    if type(target[id])=="string" then
        local oldInput,oldPartial=target[id]:match("^(.*)\t%d+\t([01])$")
        local newInput,newPartial=text:match("^(.*)\t%d+\t([01])$")
        if oldInput==newInput and oldPartial==newPartial then return true end
    end
    target[id]=text
    -- UPDATE/PROFESSIONS already notifies all consumers after the provider phase.
    if not self.preparingMetrics then self:Emit("METRIC",id) end
    return true
end
function I:DropTemporary(id)
    if self:RecentRecord(id) then return end
    if self.captureDirty then self.captureDirty[id]=nil end
    if self.captureAccepted then self.captureAccepted[id]=nil end
    if self.professionTemp then self.professionTemp[id]=nil end
    for _,values in pairs(self.metricTemp or {}) do values[id]=nil end
end
-- One short-lived visible-unit lease. It does not alter the group's scan-once
-- policy, and native/manual inspect keeps priority over tooltip requests.
function I:WatchUnit(owner,unit)
    local id=unit and guid(unit)
    if self.hover and self.hover.owner~=owner and not unit then return end
    if self.hover and self.hover.owner==owner and self.hover.guid==id then
        local now=clock()
        if now>=(self.hover.qualityCheckAt or 0) then
            self.hover.qualityCheckAt=now+1
            local r=self:GetCharacter(unit)
            if not r or not self:IsCaptureVerified(r) then self:Wake() end
        end
        return
    end
    local old=self.hover;self.hover=nil
    if old and not (self.group and self.group.members[old.guid]) and not (self.tooltip and self.tooltip.guid==old.guid) and guid(manual())~=old.guid and
        not (self.foreground and self.foreground.guid==old.guid) then
        if self.last and self.last.guid==old.guid then self.last=nil end
        self:DropTemporary(old.guid)
        if self.pending and self.pending.guid==old.guid then self.pending=nil end
        if self.reply and self.reply.guid==old.guid then self.reply=nil end
    end
    if id and not me(unit) and (not UnitIsPlayer or UnitIsPlayer(unit)) then
        self.hover={owner=owner,unit=unit,guid=id,at=clock()}
    end
    self:Wake()
end
-- Separate tooltip lease shares the native queue, without stealing GearLens'
-- hover owner or granting manual InspectFrame/foreground priority.
I.tooltipQueueVersion=1
function I:WatchTooltip(owner,unit)
    local id=unit and guid(unit)
    if not unit then
        if self.tooltip and self.tooltip.owner==owner then
            local old=self.tooltip;self.tooltip=nil
            if not (self.group and self.group.members[old.guid]) and not (self.hover and self.hover.guid==old.guid)
                and not (self.foreground and self.foreground.guid==old.guid) and guid(manual())~=old.guid then
                if self.last and self.last.guid==old.guid then self.last=nil end
                self:DropTemporary(old.guid)
            end
            self:Wake()
        end
        return
    end
    if not id or me(unit) then return end
    if self.tooltip and self.tooltip.owner==owner and self.tooltip.guid==id then return end
    local old=self.tooltip
    self.tooltip={owner=owner,unit=unit,guid=id,at=clock()}
    if old and old.guid~=id and not (self.group and self.group.members[old.guid])
        and not (self.hover and self.hover.guid==old.guid) and guid(manual())~=old.guid
        and not (self.foreground and self.foreground.guid==old.guid) then
        if self.last and self.last.guid==old.guid then self.last=nil end
        self:DropTemporary(old.guid)
    end
    self:Wake()
end
-- Reports from GRM/other providers are separate from immutable gear snapshots.
-- Native skill-line IDs -> known rank; an empty report explicitly means base.
local professionIDs={[164]=true,[165]=true,[171]=true,[182]=true,[186]=true,[197]=true,
    [202]=true,[333]=true,[393]=true,[755]=true,[773]=true}
function I:GetProfessions(key)
    local store=self:GuildStore()
    local db=ElvUI_InspectDataDB
    local id=self:Resolve(key)
    if not id and db and db.professions and db.professions[key] then id=key end
    if not id then return end
    local text=(self.professionTemp or {})[id] or
        (store and db.professions and db.professions[id])
    if not text then return end
    local stamp,source,packed=text:match("^(%d+)\t([^\t]*)\t(.*)$")
    if not stamp then return end
    local skills={}
    for skill,rank in packed:gmatch("(%d+):(%d+)") do skills[tonumber(skill)]=tonumber(rank) end
    return skills,source,tonumber(stamp)
end
function I:SetProfessions(key,skills,source,guildMember)
    if type(skills)~="table" then return false end
    local id,unit=self:Resolve(key)
    if not id and guildMember==true and type(key)=="string" then id=key end
    if not id then return false end
    local values={}
    for skill,rank in pairs(skills) do
        if not professionIDs[skill] or type(rank)~="number" or rank<0 or rank>450 or rank~=math.floor(rank) then return false end
        values[#values+1]=skill..":"..rank
    end
    table.sort(values)
    source=tostring(source or "provider"):gsub("[\t\r\n]"," "):sub(1,32)
    local payload=source.."\t"..table.concat(values,",")
    local text=epoch().."\t"..payload
    local store=self:GuildStore();local persistent=guildMember==true or (unit and self:IsGuild(unit)) or (not unit and store and store[id]~=nil)
    local previous=(self.professionTemp or {})[id] or
        (store and ElvUI_InspectDataDB.professions and ElvUI_InspectDataDB.professions[id])
    if previous and previous:match("^[^\t]*\t(.*)$")==payload then return true end
    if persistent and store then
        ElvUI_InspectDataDB.professions=ElvUI_InspectDataDB.professions or {}
        ElvUI_InspectDataDB.professions[id]=text
    elseif (self.group and self.group.members[id]) or (self.last and self.last.guid==id) or (self.player and self.player.guid==id) then
        self.professionTemp=self.professionTemp or {};self.professionTemp[id]=text
    else return false end
    self.professionRevision=(self.professionRevision or 0)+1
    self:Emit("PROFESSIONS",id);return true
end
function I:TalentRank(record,tab,tier,column)
    return tonumber((record.ranks or ""):match(";"..tab..":"..tier..":"..column..":(%d+);")) or 0
end
function I:Read(unit,inspect,reuse)
    local id=guid(unit);if not id then return end
    local _,class=UnitClass(unit);if not trees[class] then return end
    local active=GetActiveTalentGroup and tonumber(GetActiveTalentGroup(inspect==true))
    if active~=1 and active~=2 then return end
    local r={guid=id,name=UnitName and UnitName(unit) or unit,class=class,level=UnitLevel(unit),
        faction=UnitFactionGroup(unit),activeGroup=active,equipment={},gems={},points={},specIndex=0,
        state="U",stamp=epoch(),ranks=";",gearComplete=true,talentsComplete=true}
    r.captureVerified=not inspect and me(unit) or false
    r.captureKind=r.captureVerified and "self-native" or "pending"
    if UnitRace then local _,race=UnitRace(unit);r.race=race end
    local selfRead=not inspect and me(unit)
    local previous=selfRead and self.player
    if not previous or previous.guid~=id or previous.class~=class or previous.activeGroup~=active
        or not previous.talentsComplete or not previous.gearComplete then previous=nil end
    if previous and reuse and reuse.talents then
        for k,v in pairs(previous.points) do r.points[k]=v end
        r.specIndex,r.pointsText,r.ranks,r.specName=previous.specIndex,previous.pointsText,previous.ranks,previous.specName
        local build=previous.selfNativeBuild
        if type(build)=="table" and build.version==1 and build.class==class and build.activeGroup==active then
            r.selfNativeBuild=build -- Shared snapshot children remain read-only.
        end
    else
    local most,ranks=0,{}
    -- Optional live self data reuses these already executed native talent calls.
    -- It never enters the packed archive or snapshot/metric fingerprint.
    local nativeBuild=selfRead and {version=1,class=class,activeGroup=active,ranks={{},{},{}}}
    local nativeParts=nativeBuild and {}
    local locale=GetLocale and GetLocale() or "enUS"
    for tab=1,3 do
        if not GetTalentTabInfo or not GetNumTalents or not GetTalentInfo then return end
        local ok,name,_,points=pcall(GetTalentTabInfo,tab,inspect==true,false,active)
        points=ok and tonumber(points)
        if not points or points<0 or ((locale=="enUS" or locale=="enGB") and name~=trees[class][tab]) then return end
        r.points[tab]=points
        if points>most then most=points;r.specIndex=tab;r.specName=name end
        local count=GetNumTalents(tab,inspect==true,false) or 0
        if count<1 then return end
        if nativeBuild and count~=math.floor(count) then nativeBuild=nil end
        local sum=0
        for index=1,count do
            local success,talent,_,tier,column,rank=pcall(GetTalentInfo,tab,index,inspect==true,false,active)
            rank=success and tonumber(rank)
            if not talent or not rank or not tier or not column then return end
            sum=sum+rank
            if nativeBuild then
                local row,col=tonumber(tier),tonumber(column)
                local coordinate=tostring(tier)..":"..tostring(column)
                if not row or row<1 or row>11 or row~=math.floor(row)
                    or not col or col<1 or col>4 or col~=math.floor(col)
                    or rank<0 or rank>5 or rank~=math.floor(rank)
                    or nativeBuild.ranks[tab][coordinate]~=nil then
                    nativeBuild=nil -- Preserve the legacy read; omit ambiguous optional data.
                else
                    nativeBuild.ranks[tab][coordinate]=rank
                    nativeParts[#nativeParts+1]=tab..":"..index..":"..rank
                end
            end
            if rank>0 then ranks[#ranks+1]=tab..":"..tier..":"..column..":"..rank end
        end
        if sum~=points then return end
    end
    r.specName=r.specName or NONE or "None"
    r.pointsText=table.concat(r.points,"/")
    r.ranks=";"..table.concat(ranks,";;")..";"
    if nativeBuild then nativeBuild.signature=table.concat(nativeParts,";");r.selfNativeBuild=nativeBuild end
    end
    if previous and reuse and reuse.gear then
        r.gear=previous.gear
        for k,v in pairs(previous.equipment) do r.equipment[k]=v end
        for k,v in pairs(previous.gems or {}) do local g={};for i,id in pairs(v) do g[i]=id end;r.gems[k]=g end
    else
    local gear={}
    for slot=1,18 do if slot~=4 then
        local link=GetInventoryItemLink(unit,slot)
        if link then
            local payload=link:match("item:([%d:%-]+)");if not payload or #payload>180 then return end
            link="item:"..payload;r.equipment[slot]=link
            local ids={}
            if GetItemGem then
                for index=1,4 do
                    local _,gem=GetItemGem(link,index)
                    local gid=gem and tonumber(gem:match("item:(%d+)"));if gid then ids[index]=gid end
                end
            end
            if next(ids) then r.gems[slot]=ids end
            gear[#gear+1]=slot.."="..payload..","..(ids[1] or 0)..","..(ids[2] or 0)..","..(ids[3] or 0)..","..(ids[4] or 0)
        elseif GetInventoryItemTexture and GetInventoryItemTexture(unit,slot) then return end
    end end
    r.gear=table.concat(gear,";");
    end
    self.revision=self.revision+1;r.revision=self.revision
    return r
end
function I:Commit(unit,r)
    if not r or guid(unit)~=r.guid or r.captureVerified==false then return end
    r.captureVerified=true;r.captureKind=r.captureKind or "native-api"
    r.captureGeneration=(self.captureDirty or {})[r.guid] or 0
    self.captureAccepted=self.captureAccepted or {};self.captureAccepted[r.guid]=r.captureGeneration
    if self.request and self.request.guid==r.guid then self.request.committed=true end
    local member=self.group and self.group.members[r.guid]
    r.captureScope=captureScope()
    if not me(unit) and not self:IsGuild(unit) then
        r.transientForeign=true
        if not member then r.captureExpires=clock()+300;self:RememberForeign(r) end
    elseif self.recentForeign then self.recentForeign[r.guid]=nil end
    -- Scan-once controls scheduling, not acceptance of a later valid inspect.
    -- Keep the shared group input current after a manual/foreground refresh.
    if member then
        member.data=r;member.done=true;member.state="U";self.group.revision=(self.group.revision or 0)+1
    end
    if me(unit) then self.player=r
    elseif not member or (self.foreground and self.foreground.guid==r.guid) or guid(manual())==r.guid or (self.tooltip and self.tooltip.guid==r.guid) then
        if self.last and self.last.guid~=r.guid and
            not (self.group and self.group.members[self.last.guid]) then self:DropTemporary(self.last.guid) end
        self.last=r
    end
    -- A foreground alias may outlive its lease while this member remains in
    -- the group. It must not shadow a later committed group observation.
    if self.last and self.last.guid==r.guid then self.last=r end
    if not me(unit) and self:IsGuild(unit) then
        local store=self:GuildStore()
        if store then
            store[r.guid]=self:Encode(r);self.archiveNameIndex=nil
            local db=ElvUI_InspectDataDB;db.captureEvidence=db.captureEvidence or {}
            db.captureEvidence[r.guid]=table.concat({1,self:CaptureKey(r),r.stamp,r.captureKind},"\t")
        end
    end
    self.wanted[r.guid]=nil
    if self.foreground and self.foreground.guid==r.guid then self.foreground=nil end
    if self.pending and self.pending.guid==r.guid then self.pending=nil end
    self:Emit("UPDATE",r.guid)
end
function I:ObserveRequest(unit)
    local id=guid(unit);if not id then return end
    if self.sending and self.request and self.request.guid==id and self.request.at==clock() then return end
    local prior=self.request
    local superseded=prior and prior.guid~=id and prior.replyAt and not prior.committed
    self.requestSerial=(self.requestSerial or 0)+1
    self.request={unit=unit,guid=id,at=clock(),token=self.requestSerial,scope=captureScope(),requireInventory=self.preempting==true or superseded and true or false}
    self.reply=nil;self.lastRequestAt=clock()
    if not self.sending and self.pending and self.pending.guid~=id then self.pending=nil end
    self:Wake()
end
function I:Ready(eventGUID)
    local request=self.request;local native=manual();local id=guid(native)
    if id and (not eventGUID or eventGUID==id) and
        (not request or request.guid==id or clock()-request.at>8) then
        if not request or request.guid~=id or clock()-request.at>8 then self:ObserveRequest(native);request=self.request end
    end
    if not request or (eventGUID and eventGUID~=request.guid) or guid(request.unit)~=request.guid or clock()-request.at>8 then return end
    if not (self.group and self.group.members[request.guid]) and not self:IsGuild(request.unit) and
        not (self.foreground and self.foreground.guid==request.guid) and
        not (self.hover and self.hover.guid==request.guid) and
        not (self.tooltip and self.tooltip.guid==request.guid) and guid(native)~=request.guid then return end
    request.replyAt=request.replyAt or clock()
    self.reply=request;self:TryReply();if self.reply then self:Wake() end
end
function I:TryReply()
    local reply=self.reply
    if not reply or clock()-reply.at>8 or guid(reply.unit)~=reply.guid or reply.scope~=captureScope()
        or not self.request or self.request.token~=reply.token then self.reply=nil;return end
    local r=self:Read(reply.unit,true)
    if not r then reply.candidate=nil;return end
    local input=self:Encode(r):gsub("^[^\t]*\t","",1)
    local candidate=reply.candidate
    if not candidate or candidate.input~=input then
        candidate={input=input,since=clock(),reads=0};reply.candidate=candidate
    end
    candidate.reads=candidate.reads+1
    local gems=false
    for _,link in pairs(r.equipment) do
        local a,b,c,d=link:match("^item:[^:]+:[^:]+:([^:]+):([^:]+):([^:]+):([^:]+)")
        if (tonumber(a) or 0)>0 or (tonumber(b) or 0)>0 or (tonumber(c) or 0)>0 or (tonumber(d) or 0)>0 then gems=true;break end
    end
    if not gems then for _,ids in pairs(r.gems) do if next(ids) then gems=true;break end end end
    -- Readability and a talent reply alone cannot distinguish the visible
    -- appearance set. Confirm coherent repeated post-reply input, plus gems
    -- or an inventory witness from this request, in either event order.
    if candidate.reads<2 or clock()-candidate.since<.75 or clock()-(reply.replyAt or reply.at)<.75
        or not (reply.inventoryWitness or(gems and not reply.requireInventory)) then return end
    r.captureVerified=true;r.captureKind=gems and "inspect-gems" or "inspect-inventory"
    self.reply=nil;self:Commit(reply.unit,r)
end
function I:HookInspectFrame()
    if InspectFrame and not InspectFrame.inspectDataHooked then
        InspectFrame.inspectDataHooked=true
        InspectFrame:HookScript("OnHide",function()
            if I.foreground then I.wanted[I.foreground.guid]=nil end
            if I.last and not (I.group and I.group.members[I.last.guid]) and not (I.hover and I.hover.guid==I.last.guid)
                and not (I.tooltip and I.tooltip.guid==I.last.guid) then
                I:DropTemporary(I.last.guid);I.last=nil
            end
            I.foreground=nil;I:Emit("INSPECT_CLOSED");I:Wake()
        end)
    end
end
function I:Resolve(key)
    self:PruneRecent()
    local id=guid(key);if id then return id,key end
    if self.player and (self.player.guid==key or self.player.name==key) then return self.player.guid,"player" end
    for _,member in pairs(self.group and self.group.members or {}) do
        if member.guid==key or member.name==key then return member.guid,member.unit end
    end
    if self.last and (self.last.guid==key or self.last.name==key) then return self.last.guid end
    for id,entry in pairs(self.recentForeign or {}) do
        if self:RecentRecord(id) and (id==key or entry.record.name==key) then return id end
    end
    local store=self:GuildStore()
    if store and store[key] then return key end
    if not store then return end
    if not self.archiveNameIndex then
        local names={}
        for archived,text in pairs(store) do
            local name=type(text)=="string" and text:match("^[^\t]*\t([^\t]*)\t")
            -- Preserve the first pairs() winner for duplicate archived names.
            if name and names[name]==nil then names[name]=archived end
        end
        self.archiveNameIndex=names
    end
    return self.archiveNameIndex[key]
end
function I:GetCharacter(key)
    local id=self:Resolve(key);if not id then return nil,"M" end
    if self.player and self.player.guid==id then return self.player,"U" end
    if self.last and self.last.guid==id then return self.last,self.last.state end
    local member=self.group and self.group.members[id]
    if member and member.data then return member.data,member.state end
    local recent=self:RecentRecord(id);if recent then return recent,"C" end
    local store=self:GuildStore();local r=store and self:Decode(id,store[id])
    return r,r and "C" or "M"
end
function I:GetCharacters(keys)
    local result={};for index,key in ipairs(keys) do local r,state=self:GetCharacter(key);result[index]={data=r,state=state} end
    return result
end
function I:GetGroup() return self.group end
function I:AutoCaptureEnabled(source)
    local settings = ElvUI_InspectDataSettings
    return not settings or settings[source] ~= false
end

function I:SetAutoCapture(source, enabled)
    ElvUI_InspectDataSettings = ElvUI_InspectDataSettings or {}
    ElvUI_InspectDataSettings[source] = enabled == true
    if not enabled then
        for id, request in pairs(self.wanted or {}) do
            if request.automatic == source then self.wanted[id] = nil end
        end
    end
    self:Wake()
end

function I:Request(key,foreground,automatic)
    local id,unit=self:Resolve(key);if not id or not unit or me(unit) then return false end
    local member=self.group and self.group.members[id]
    if not foreground and not member and not self:IsGuild(unit) then return false end
    if member and member.done and self:IsCaptureVerified(member.data) and not foreground then return true end
    if automatic and self.wanted[id] then return true end
    self.wanted[id]={guid=id,unit=unit,at=clock(),automatic=automatic}
    if foreground then self.foreground={guid=id,unit=unit,at=clock()} end
    self:Wake();return true
end
function I:RefreshGroup()
    local n=GetNumRaidMembers and GetNumRaidMembers() or 0
    local party=n==0 and GetNumPartyMembers and GetNumPartyMembers() or 0
    local old=self.group
    if n==0 and party==0 then
        self.group=nil;self.pending=nil;self.wanted={};self.reply=nil
        if self.last and not (self.hover and self.hover.guid==self.last.guid) and not (self.tooltip and self.tooltip.guid==self.last.guid)
            and guid(manual())~=self.last.guid then self.last=nil end
        for id in pairs(self.professionTemp or {}) do
            if (not self.last or id~=self.last.guid) and (not self.player or id~=self.player.guid) then self:DropTemporary(id) end
        end
        for _,values in pairs(self.metricTemp or {}) do
            for id in pairs(values) do if (not self.last or id~=self.last.guid) and (not self.player or id~=self.player.guid) and not self:RecentRecord(id) then values[id]=nil end end
        end
    else
        local g={members={},order={},revision=(old and old.revision or 0)+1}
        local store=self:GuildStore()
        local function add(unit)
            local id=guid(unit);if not id or g.members[id] then return end
            local member=old and old.members[id]
            if not member then
                local data=store and self:Decode(id,store[id])
                member={guid=id,data=data,state=data and "C" or "M"}
            end
            member.unit=unit;member.name=UnitName and UnitName(unit) or unit;member.self=me(unit)
            if member.self and self.player then member.data=self.player;member.state="U";member.done=true end
            g.members[id]=member;g.order[#g.order+1]=id
        end
        add("player");for index=1,(n>0 and n or party) do add((n>0 and "raid" or "party")..index) end
        self.group=g
        if self.last and not g.members[self.last.guid] and (not self.hover or self.hover.guid~=self.last.guid) and
            (not self.tooltip or self.tooltip.guid~=self.last.guid) and
            guid(manual())~=self.last.guid and (not self.foreground or self.foreground.guid~=self.last.guid) then self.last=nil end
        for id in pairs(self.professionTemp or {}) do
            if not g.members[id] and (not self.last or self.last.guid~=id) and (not self.player or self.player.guid~=id) then self:DropTemporary(id) end
        end
        for _,values in pairs(self.metricTemp or {}) do for id in pairs(values) do
            if not g.members[id] and (not self.last or self.last.guid~=id) and (not self.player or self.player.guid~=id) and not self:RecentRecord(id) then values[id]=nil end
        end end
    end
    self:Emit("ROSTER");self:Wake()
end
function I:Tick()
    self:TryReply()
    self:PruneRecent()
    local now=clock();local pending=self.pending
    if now-(self.lastRequestAt or -10)<3 or (InCombatLockdown and InCombatLockdown()) then return end
    for id,w in pairs(self.wanted) do if guid(w.unit)~=id or now-w.at>12 then self.wanted[id]=nil end end
    local native=manual();local front=self.foreground
    local candidate
    if front and guid(front.unit)==front.guid and (now-front.at<12 or native==front.unit) then candidate=front
    else self.foreground=nil end
    if native and (not candidate or guid(native)~=candidate.guid) then self.worker:SetScript("OnUpdate",nil);return end
    local tooltip=self.tooltip
    if tooltip and (guid(tooltip.unit)~=tooltip.guid or now-tooltip.at>12) then self.tooltip=nil;tooltip=nil end
    local tooltipWaiting=false
    if not candidate and tooltip then
        local r,state=self:GetCharacter(tooltip.unit)
        tooltipWaiting=not (r and self:IsCaptureVerified(r) and r.specName and
            ((state=="U" and epoch()-r.stamp<60) or self:RecentRecord(tooltip.guid)==r))
        if tooltipWaiting and now>=(tooltip.nextTry or 0) then candidate=tooltip end
    end
    local hover=self.hover
    if hover and guid(hover.unit)~=hover.guid then self:WatchUnit(hover.owner,nil);hover=nil end
    local hoverWaiting=false
    if not candidate and hover then
        local member=self.group and self.group.members[hover.guid]
        local r,state=self:GetCharacter(hover.unit)
        hoverWaiting=not (member and member.done and self:IsCaptureVerified(member.data))
            and not (r and self:IsCaptureVerified(r) and
                ((state=="U" and epoch()-r.stamp<60) or self:RecentRecord(hover.guid)==r))
        if hoverWaiting and now>=(hover.nextTry or 0) then candidate=hover end
    end
    local preempt=false
    if self.reply then
        -- Only an already answered background request may yield ownership.
        -- The new owner must receive its own inventory response before commit.
        if candidate and candidate.guid~=self.reply.guid and self.reply.replyAt and not native then
            preempt=true;self.reply=nil;self.pending=nil;pending=nil
        else return end
    end
    if pending and now-pending.at<7 then return end
    if pending then self.pending=nil end
    if not candidate then
        for _,w in pairs(self.wanted) do if now>=(w.nextTry or 0) then candidate=w;break end end
    end
    local waiting=false
    if not candidate and self:AutoCaptureEnabled("group") then
        for _,id in ipairs(self.group and self.group.order or {}) do
            local member=self.group.members[id]
            if not member.done and not member.self then
                waiting=true
                if now>=(member.nextTry or 0) and inspectable(member.unit) then candidate=member;break end
            end
        end
    end
    if candidate then
        if now<(candidate.nextTry or 0) then return end
        candidate.nextTry=now+12
        if inspectable(candidate.unit) then
            self.pending={guid=candidate.guid,unit=candidate.unit,at=now}
            self.sending=true;self.preempting=preempt
            self:ObserveRequest(candidate.unit);NotifyInspect(candidate.unit)
            self.sending=nil;self.preempting=nil
        end
        return
    end
    if not waiting and not hoverWaiting and not tooltipWaiting and not next(self.wanted) and not front then self.worker:SetScript("OnUpdate",nil) end
end
function I:Wake()
    if not self.worker then return end
    self.worker:SetScript("OnUpdate",function(_,dt)
        I.elapsed=(I.elapsed or 0)+dt;if I.elapsed<0.5 then return end;I.elapsed=0;I:Tick()
    end)
end
-- One local refresh window is separate from the single native inspect queue.
function I:QueueSelfRefresh(domain)
    self.selfDirty=self.selfDirty or {}
    if domain=="gear" then self.selfDirty.gear=true
    elseif domain=="talents" then self.selfDirty.talents=true
    else self.selfDirty.gear=true;self.selfDirty.talents=true end
    self.selfAttempts=0
    if not self.selfWorker then self.selfWorker=CreateFrame("Frame");self.selfWorker:Hide() end
    if self.selfScheduled then return end
    self.selfScheduled=true;self.selfElapsed=0;self.selfWorker:Show()
    self.selfWorker:SetScript("OnUpdate",function(_,dt)
        self.selfElapsed=self.selfElapsed+dt;if self.selfElapsed<0.1 then return end
        self.selfElapsed=0
        local dirty=self.selfDirty;self.selfDirty=nil
        local ok,r=pcall(self.Read,self,"player",false,{gear=not dirty.gear,talents=not dirty.talents})
        if ok and r then ok,r=pcall(self.Commit,self,"player",r);self.selfAttempts=0
        elseif ok then self.selfDirty=dirty;self.selfAttempts=self.selfAttempts+1 end
        if not ok then
            self.selfDirty=dirty;self.selfAttempts=3
            if geterrorhandler then pcall(geterrorhandler(),r) end
        end
        if not self.selfDirty or self.selfAttempts>=3 then
            self.selfWorker:SetScript("OnUpdate",nil);self.selfWorker:Hide();self.selfScheduled=nil
        end
    end)
end
function I:Initialize()
    if self.initialized then return end;self.initialized=true;self.wanted={}
    self.worker=CreateFrame("Frame")
    for _,event in ipairs({"PLAYER_ENTERING_WORLD","PLAYER_EQUIPMENT_CHANGED","PLAYER_TALENT_UPDATE","ACTIVE_TALENT_GROUP_CHANGED",
        "PARTY_MEMBERS_CHANGED","RAID_ROSTER_UPDATE","PLAYER_GUILD_UPDATE","INSPECT_TALENT_READY","ADDON_LOADED",
        "PLAYER_TARGET_CHANGED","UPDATE_MOUSEOVER_UNIT","UNIT_INVENTORY_CHANGED","PLAYER_REGEN_ENABLED"}) do self.worker:RegisterEvent(event) end
    self.worker:SetScript("OnEvent",function(_,event,arg)
        if event=="INSPECT_TALENT_READY" then self:Ready(arg);return end
        if event=="ADDON_LOADED" then self:HookInspectFrame();return end
        if event=="UNIT_INVENTORY_CHANGED" then
            if me(arg) then self:QueueSelfRefresh("gear")
            else
                local id=guid(arg);local reply=self.reply;local request=self.request
                local member=id and self.group and self.group.members[id]
                local matching=request and request.guid==id and guid(request.unit)==id and
                    request.scope==captureScope() and clock()-request.at<=8
                if matching then request.inventoryWitness=true end
                if id and (member or (self.last and self.last.guid==id) or self:RecentRecord(id) or matching) then
                    local known=(member and member.data)or(self.last and self.last.guid==id and self.last)or self:RecentRecord(id)
                    local unchanged=known and self:IsCaptureVerified(known)and self:SameEquipment(known,arg)
                    if not unchanged then
                        self.captureDirty=self.captureDirty or {};self.captureDirty[id]=(self.captureDirty[id] or 0)+1
                        -- A reload must not resurrect the pre-change archive proof.
                        local db=ElvUI_InspectDataDB
                        if db and db.captureEvidence then db.captureEvidence[id]=nil end
                        if member then member.done=false end
                    end
                    if reply and reply.guid==id and self.request and self.request.token==reply.token then
                        self:TryReply();self:Wake()
                    elseif not unchanged and member and self:AutoCaptureEnabled("group") then
                        member.done=false;self:Request(arg,false,"group")
                    end
                    if not unchanged then self:Emit("GEAR_PENDING",id) end;self:Wake()
                end
            end
            return
        end
        if event=="PLAYER_TARGET_CHANGED" or event=="UPDATE_MOUSEOVER_UNIT" then
            local unit=event=="PLAYER_TARGET_CHANGED" and "target" or "mouseover"
            if self.hover and self.hover.unit==unit and guid(unit)~=self.hover.guid then self:WatchUnit(self.hover.owner,nil) end
            if self:AutoCaptureEnabled(unit) and guid(unit) and self:IsGuild(unit) then
                self:Request(unit, false, unit)
            end
            return
        end
        if event=="PLAYER_EQUIPMENT_CHANGED" then self:QueueSelfRefresh("gear");return end
        if event=="PLAYER_TALENT_UPDATE" or event=="ACTIVE_TALENT_GROUP_CHANGED" then self:QueueSelfRefresh("talents");return end
        if event=="PLAYER_REGEN_ENABLED" then self:Wake();return end
        if event=="PARTY_MEMBERS_CHANGED" or event=="RAID_ROSTER_UPDATE" then self:RefreshGroup();return end
        self:QueueSelfRefresh();self:GuildStore();self:RefreshGroup()
    end)
    if NotifyInspect then hooksecurefunc("NotifyInspect",function(unit) self:ObserveRequest(unit) end) end
    self:HookInspectFrame();self:GuildStore();self:Commit("player",self:Read("player",false));self:RefreshGroup()
end
E:RegisterModule(I:GetName(),function() I:Initialize() end)
