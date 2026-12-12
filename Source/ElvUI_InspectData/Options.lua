local function __m(value) local L=_G["ElvUI_InspectData_DocumentationLocale"];return L and L:Source(value)or value end
local E=ElvUI and ElvUI[1]
if not E then return end
local I=E.InspectData
I.displayName="|cff76b8e7Mortoize's|r |cffd7b56dInspectData|r"
function I:StorageStats()
    local db=ElvUI_InspectDataDB
    local s={characters=0,professions=0,metrics=0,bytes=0,gearScore=0,gearLensScore=0}
    if type(db)~="table" then return s end
    local function count(values,kind)
        for id,text in pairs(type(values)=="table" and values or {}) do
            if type(text)=="string" then s[kind]=s[kind]+1;s.bytes=s.bytes+#tostring(id)+#text end
        end
    end
    count(db.members,"characters");count(db.professions,"professions")
    for id,text in pairs(db.captureEvidence or {}) do
        if type(text)=="string" then s.bytes=s.bytes+#tostring(id)+#text end
    end
    for provider,values in pairs(db.metrics or {}) do
        count(values,"metrics")
        if provider=="GearScore" or provider=="GearLensScore" then
            for _,text in pairs(values) do if type(text)=="string" then
                local key=provider=="GearScore" and "gearScore" or "gearLensScore"
                s[key]=s[key]+1
            end end
        end
    end
    return s
end
function I:PurgeStorage()
    local db=ElvUI_InspectDataDB
    if type(db)=="table" then db.members={};db.professions=nil;db.metrics=nil;db.captureEvidence=nil end
    self:ClearRecentForeign()
    self.archiveNameIndex=nil;self.archiveNameStore=nil
    self.professionRevision=(self.professionRevision or 0)+1
    self:Emit("PURGED")
    local registry=E.Libs and E.Libs.AceConfigRegistry
    if registry and registry.NotifyChange then registry:NotifyChange("ElvUI") end
end
local function autoCapture(source, label, order)
    return {type="toggle",name=label,order=order,
        get=function() return I:AutoCaptureEnabled(source) end,
        set=function(_, value) I:SetAutoCapture(source, value) end}
end
function I:InsertOptions()
    if not E.Options or not E.Options.args or E.Options.args.inspectData then return end
    E.Options.args.inspectData={type="group",name=self.displayName,order=97,args={
        capture={type="group",name=function() return __m("Automatikus inspect") end,order=0,inline=true,args={
            group=autoCapture("group",__m("Party és raid tagok"),1),
            target=autoCapture("target",__m("Guildtag kijelölésekor"),2),
            mouseover=autoCapture("mouseover",__m("Guildtag egér alá kerülésekor"),3),
        }},
        statistics={type="description",order=1,fontSize="medium",name=function()
            local s=I:StorageStats()
            return I.L("Mentett guildkarakterek: ")..s.characters.."\n"..I.L("Szakmaadatok: ")..s.professions..
                "\n"..I.L("Mentett pontszámok: ")..s.metrics.." (GS: "..s.gearScore..", GLS: "..s.gearLensScore..")\n"..I.L("Tömör adatok: ")..string.format("%.1f KiB",s.bytes/1024)
        end},
        help={type="description",order=2,name=function() return __m("A tartós tár statisztikája. A méret a tömör adatoké, nem a teljes RAM-használat. A party/raid és az aktuális inspect átmeneti pillanatképei nem részei ennek a mentésnek.") end},
        purge={type="execute",order=3,name=function() return __m("Mentett adatok törlése") end,width="double",
            desc=function() return __m("Törli a mentett guild gear/talent adatokat, szakmákat és pontszámokat. Az aktuális csoport pillanatképei megmaradnak; új beolvasásból ismét készülhet mentés.") end,
            func=function() I:PurgeStorage() end},
    }}
    E.Options.args.inspectData.args.offlineHelp = I.BuildHelpOptions()
    local root=E.Options.args.inspectData
    local values={statistics=root.args.statistics,help=root.args.help,purge=root.args.purge}
    root.args.statistics=nil;root.args.help=nil;root.args.purge=nil
    root.args.storage=I.ConfigSection(function() return I.Translate("Saved guild data","Mentett guildadatok") end,1,values)
    I.LocalizeOptions(E.Options.args.inspectData)
    I:DecorateConfiguration(E.Options.args.inspectData)
end
local plugin=LibStub and LibStub("LibElvUIPlugin-1.0",true)
if plugin then plugin:RegisterPlugin("ElvUI_InspectData",function() I:InsertOptions() end) end
local events=CreateFrame("Frame")
events:RegisterEvent("ADDON_LOADED")
events:SetScript("OnEvent",function(_,_,name) if name=="ElvUI_OptionsUI" then I:InsertOptions() end end)
if IsAddOnLoaded and IsAddOnLoaded("ElvUI_OptionsUI") then I:InsertOptions() end
