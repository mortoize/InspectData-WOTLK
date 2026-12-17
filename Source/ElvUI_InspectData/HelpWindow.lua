-- Route only this addon's ElvUI pages through the optional owned adapter.
local function MortoizeSelectGroup(dialog, app, ...)
 local engine = ElvUI and ElvUI[1]
 if app == 'ElvUI' and engine and engine.Mortoize and type(engine.Mortoize.SelectOptionsPath) == 'function' and type(engine.MortoizeOpenOptions) == 'function' then
  return engine:MortoizeOpenOptions({...})
 end
 return dialog:SelectGroup(app, ...)
end
-- End owned options route adapter.
-- Select only at the native constructor boundary; base retains its semantic kind.
local function MortoizeNativeWidget(gui,kind)
 if gui and gui.GetWidgetVersion and gui:GetWidgetVersion(kind..'-ElvUI')then return kind..'-ElvUI'end
 return kind
end
local E=ElvUI and ElvUI[1]
local A=E and E.InspectData
if not E or not A then return end
local rootKey="inspectData"
local prefix="InspectData"
local blue={118/255,184/255,231/255,1}
local gold={215/255,181/255,109/255,1}
local decorated=setmetatable({},{__mode="k"})
local borders=setmetatable({},{__mode="k"})
local sectionOwners=setmetatable({},{__mode="k"})
local function gui() return LibStub and LibStub("AceGUI-3.0",true) end
local function text(en,hu) return function() return A.Translate(en,hu) end end
local function notify()
    local registry=E.Libs and E.Libs.AceConfigRegistry
    if registry then registry:NotifyChange("ElvUI") end
end

-- Own widget types retain the fork's native skin/font/input callbacks. Standard
-- AceGUI widgets and other addon's pooled controls are never patched globally.
function A:ConfigInputControl()
    local g=gui();if not g then return end
    local kind=prefix.."Input"
    if not g:GetWidgetVersion(kind) then
        g:RegisterWidgetType(kind,function()
            local w=g:Create(MortoizeNativeWidget(g,"EditBox"));w.type=kind
            local edit=w.editbox
            local acquire,release,disable=w.OnAcquire,w.OnRelease,w.SetDisabled
            local state={}
            local function paint(color)
                state.painting=true;state.border:SetBackdropBorderColor(unpack(color));state.painting=nil
            end
            local function focus(off)
                local active=not off and state.leased and not state.disabled and edit:HasFocus()
                    and (not edit.IsVisible or edit:IsVisible())
                if state.active and not active then paint(state.rest);state.active=nil;state.rest=nil end
                if active and state.border then
                    if not state.active then state.rest={state.border:GetBackdropBorderColor()};state.active=true end
                    paint(blue)
                end
            end
            edit:HookScript("OnEditFocusGained",function() focus() end)
            edit:HookScript("OnEditFocusLost",function() focus(true) end)
            edit:HookScript("OnHide",function() edit:ClearFocus();focus(true) end)
            if hooksecurefunc then
                for _,method in ipairs({"EnableMouse","EnableKeyboard"}) do
                    hooksecurefunc(edit,method,function(_,enabled) if not enabled then edit:ClearFocus();focus(true) end end)
                end
            end
            w.OnAcquire=function(self)
                acquire(self);state.leased=true;state.disabled=false
                local skins=E.GetModule and E:GetModule("Skins",true)
                if skins and skins.HandleEditBox then skins:HandleEditBox(edit) end
                state.border=edit.backdrop or edit
                if edit.SetBlinkSpeed then
                    state.blink=edit.GetBlinkSpeed and edit:GetBlinkSpeed();edit:SetBlinkSpeed(.5)
                end
                if not state.hooked and hooksecurefunc then
                    state.hooked=true
                    hooksecurefunc(state.border,"SetBackdropBorderColor",function(_,r,g,b,a)
                        if state.active and not state.painting then
                            if r~=blue[1] or g~=blue[2] or b~=blue[3] or a~=1 then state.rest={r,g,b,a} end
                            focus()
                        end
                    end)
                end
                focus()
            end
            w.OnRelease=function(self)
                focus(true);state.leased=false;edit:ClearFocus()
                if state.blink~=nil and edit.SetBlinkSpeed then edit:SetBlinkSpeed(state.blink) end
                if release then release(self) end
            end
            w.SetDisabled=function(self,value,...)
                state.disabled=not not value;disable(self,value,...)
                if value then edit:ClearFocus() end;focus(value)
            end
            return w
        end,1)
    end
    return kind
end

local function releaseSection(owner)
    local surface=sectionOwners[owner];if not surface then return end;sectionOwners[owner]=nil
    local lease=borders[surface];lease.count=lease.count-1
    if lease.count==0 then surface:SetBackdropBorderColor(unpack(lease.color));borders[surface]=nil end
end
local function sectionControl()
    local g=gui();if not g then return end
    local kind=prefix.."Section"
    if not g:GetWidgetVersion(kind) then
        g:RegisterWidgetType(kind,function()
            local w=g:Create("Label");w.type=kind;local release=w.OnRelease
            w.frame:EnableMouse(false)
            w.frame:HookScript("OnShow",function()
                local parent=w.parent;local surface=parent and parent.content and parent.content:GetParent()
                if surface and surface.GetBackdropBorderColor then
                    if sectionOwners[w]~=surface then
                        releaseSection(w)
                        local lease=borders[surface]
                        if not lease then lease={count=0,color={surface:GetBackdropBorderColor()}};borders[surface]=lease end
                        lease.count=lease.count+1;sectionOwners[w]=surface
                    end
                    surface:SetBackdropBorderColor(unpack(gold))
                end
            end)
            w.frame:HookScript("OnHide",function() releaseSection(w) end)
            w.OnRelease=function(self) releaseSection(self);if release then release(self) end end
            return w
        end,1)
    end
    return kind
end
function A.ConfigSection(name,order,args)
    return {type="group",inline=true,width="full",order=order,name=name,args=args}
end
function A:DecorateConfiguration(root)
    if decorated[root] then return end;decorated[root]=true
    local input=self:ConfigInputControl();local marker=sectionControl()
    local function visit(node)
        if node.type=="group" then
            node.childGroups="tree"
            if node.inline then
                local name=node.name
                node.name=function(info) return "|cffd7b56d"..(type(name)=="function" and name(info) or name).."|r" end
                node.args.sectionBorder={type="description",name=" ",order=-100,width="full",dialogControl=marker}
            end
        elseif node.type=="input" and not node.dialogControl then node.dialogControl=input end
        for _,option in pairs(node.args or {}) do visit(option) end
    end
    visit(root)
end

local state={query="",topic=nil}
local function page(id)
    for _,p in ipairs(A.HelpPages()) do if p.id==id then return p end end
end
local function matches(p)
    return p and (state.query=="" or (p.title.."\n"..p.text):lower():find(state.query:lower(),1,true)~=nil)
end
function A.HelpTopic()
    if matches(page(state.topic)) then return state.topic end
    for _,p in ipairs(A.HelpPages()) do if matches(p) then return p.id end end
    return "noResults"
end
local function selectHelp(id)
    state.topic=id or state.topic
    local dialog=E.Libs and E.Libs.AceConfigDialog
    if dialog and dialog.OpenFrames and dialog.OpenFrames.ElvUI then
        MortoizeSelectGroup(dialog, "ElvUI",rootKey,"offlineHelp",A.HelpTopic())
    end
end
function A:OpenElvUIHelp()
    if InCombatLockdown and InCombatLockdown() then
        self.pendingHelp=true
        if not self.helpEvent then
            self.helpEvent=CreateFrame("Frame");self.helpEvent:RegisterEvent("PLAYER_REGEN_ENABLED")
            self.helpEvent:SetScript("OnEvent",function() if A.pendingHelp then A.pendingHelp=nil;A:OpenElvUIHelp() end end)
        end
        return false
    end
    local dialog=E.Libs and E.Libs.AceConfigDialog
    if not (dialog and dialog.OpenFrames and dialog.OpenFrames.ElvUI) and E.MortoizeOpenOptions then E:MortoizeOpenOptions() end
    self:InsertOptions();dialog=E.Libs and E.Libs.AceConfigDialog
    if dialog and dialog.SelectGroup then MortoizeSelectGroup(dialog, "ElvUI",rootKey,"offlineHelp",self.HelpTopic());return true end
    return false
end
function A.OpenHelp(topic)
    state.query="";state.topic=page(topic) and topic or state.topic
    return A:OpenElvUIHelp()
end
function A.BuildHelpOptions()
    local function reader(id)
        local function selected() return page(id or A.HelpTopic()) end
        return {
            sectionSearch=A.ConfigSection(text("Language and search","Nyelv és keresés"),1,{
                language={type="select",order=1,name=text("Language","Nyelv"),values={en="English",hu="Magyar"},
                    sorting={"en","hu"},get=A.GetLanguage,set=function(_,value) A.SetLanguage(value);selectHelp(id) end},
                search={type="input",order=2,width="double",name=text("Search topics","Témák keresése"),
                    get=function() return state.query end,set=function(_,value) state.query=value;selectHelp(id);notify() end},
            }),
            sectionReader=A.ConfigSection(function()
                local p=selected();return p and p.title or A.Translate("No matching topic.","Nincs megfelelő témakör.")
            end,2,{
                content={type="description",fontSize="medium",width="full",order=1,name=function()
                    local p=selected();return p and p.text or A.Translate("Clear the search to show all chapters.","Töröld a keresést az összes fejezet megjelenítéséhez.")
                end},
            }),
        }
    end
    local args=reader()
    for order,p in ipairs(A.HelpPages()) do
        local id=p.id
        args[id]={type="group",childGroups="tree",order=order,name=function() return page(id).title end,
            hidden=function() return not matches(page(id)) end,args=reader(id)}
    end
    args.noResults={type="group",childGroups="tree",order=999,name=text("No matching topic.","Nincs megfelelő témakör."),
        hidden=function() return A.HelpTopic()~="noResults" end,args=reader("noResults")}
    return {type="group",childGroups="tree",order=90,name=text("Help","Súgó"),args=args}
end
