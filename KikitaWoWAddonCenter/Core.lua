KikitaAddonsRegistry=KikitaAddonsRegistry or {}
local registry=KikitaAddonsRegistry
local hub={apiVersion=1}
KikitaWoWSettings=hub
for _,method in ipairs({"AttachVoice","Export","Prepare","Commit","OpenTransfer"}) do
    local name=method
    hub[name]=function(...) return KikitaSettingsIO[name](...) end
end
local UI=KikitaUI
assert(UI and UI.apiVersion==1,"KikitaWoWUI API 1 required")
local window,buttons,listFrame,scroll,empty
local function label(parent,value,x,y,font)
    local l=UI.Label(parent,value,nil,nil,font or "GameFontHighlight")
    l:SetPoint("TOPLEFT",x,y)
    l:SetJustifyH("LEFT")
    return l
end
function hub.Register(id,descriptor)
    assert(type(id)=="string" and type(descriptor)=="table" and type(descriptor.open)=="function","invalid addon registration")
    registry[id]=descriptor
end

-- Compatibility with existing Voice installations: the Windows companion may
-- restore its bundled Lua files during an update. No patch to State.lua needed.
local function compatible()
    if not registry["voice-input"] and KikitaWoWVoice and KikitaWoWVoice.OpenSettings then
        hub.Register("voice-input",{addon="KikitaWoWVoiceInput",title="Kikita WoW Voice Input",description="Голосовой ввод в чат",open=function()
            if KikitaWoWVoiceWindow and KikitaWoWVoiceWindow:IsShown() then KikitaWoWVoiceWindow:Raise() else KikitaWoWVoice.OpenSettings() end
        end})
    end
    if hub.AttachVoice then hub.AttachVoice(registry["voice-input"]) end
end
function hub.List()
    compatible()
    local found={}
    for id,entry in pairs(registry) do
        if type(entry.open)=="function" and entry.addon and IsAddOnLoaded(entry.addon) then
            found[#found+1]={id=id,title=entry.title or id,description=entry.description or "",open=entry.open,
                version=GetAddOnMetadata(entry.addon,"Version") or ""}
        end
    end
    table.sort(found,function(a,b) return a.title<b.title end)
    return found
end
local function refresh()
    local list=hub.List()
    for _,button in ipairs(buttons) do button:Hide() end
    empty:SetText(#list==0 and "Другие аддоны Kikita не загружены." or "Выберите аддон, чтобы открыть его настройки.")
    for index,entry in ipairs(list) do
        local b=buttons[index]
        if not b then
            b=UI.Button(listFrame,{label="",width=346,height=54})
            b:SetPoint("TOPLEFT",0,-(index-1)*58)
            b.title=label(b,"",12,-8,"GameFontNormal")
            b.description=label(b,"",12,-29,"GameFontHighlightSmall")
            b.description:SetWidth(322)
            b.description:SetJustifyV("TOP")
            buttons[index]=b
        end
        b.title:SetText(entry.title..(entry.version~="" and "  "..entry.version or ""))
        b.description:SetText(entry.description)
        b:SetScript("OnClick",function()
            window:Hide()
            local ok,errorText=pcall(entry.open)
            if not ok then DEFAULT_CHAT_FRAME:AddMessage("|cffff5555Kikita:|r не удалось открыть настройки: "..tostring(errorText)) end
        end)
        b:Show()
    end
    listFrame:SetHeight(math.max(1,#list*58))
    scroll:SetVerticalScroll(0)
end
function hub.Open()
    if not window then
        window=UI.Dialog("KikitaWoWSettingsWindow","Kikita WoW Addon Center",420,436)
        buttons={}
        empty=label(window,"",22,-54,"GameFontHighlightSmall")
        scroll=UI.Frame("ScrollFrame","KikitaWoWCenterScroll",window,"UIPanelScrollFrameTemplate")
        scroll:SetPoint("TOPLEFT",22,-82);scroll:SetSize(350,280)
        listFrame=UI.Frame("Frame",nil,scroll)
        listFrame:SetSize(346,1);scroll:SetScrollChild(listFrame)
        local export=UI.Button(window,{label="Экспорт",width=106,onClick=function() hub.OpenTransfer(false) end})
        export:SetPoint("BOTTOMLEFT",22,20)
        local import=UI.Button(window,{label="Импорт",width=106,onClick=function() hub.OpenTransfer(true) end})
        import:SetPoint("BOTTOMLEFT",138,20)
        local done=UI.Button(window,{label="Закрыть",width=110,onClick=function() window:Hide() end})
        done:SetPoint("BOTTOMRIGHT",-22,20)
    end
    if window:IsShown() then window:Raise();return end
    refresh();window:Show();window:Raise()
end
local function command(message)
    local action=(message or ""):lower():match("^%s*(.-)%s*$")
    if action=="" or action=="addons" or action=="settings" then hub.Open(); return end
    if action=="inventory" or action=="sort" then action="bag-sort" end
    compatible()
    local entry=registry[action]
    if entry and IsAddOnLoaded(entry.addon) then entry.open(); return end
    DEFAULT_CHAT_FRAME:AddMessage("|cffffd100Kikita:|r /kikita — все настройки; /kikita voice-input, inventory, who-filter — отдельный аддон.")
end
SLASH_KIKITAADDONS1="/kikita"
SLASH_KIKITAADDONS2="/keket"
SlashCmdList.KIKITAADDONS=command
-- Voice 0.2.1 used /kikita as its second alias. Remove that exact old alias
-- before the client constructs its slash-command lookup table.
if SLASH_KIKITAWOWVOICE2=="/kikita" then SLASH_KIKITAWOWVOICE2=nil end
local panel=UI.Frame("Frame","KikitaWoWSettingsOptions",UIParent)
panel.name="Kikita WoW"
label(panel,"Kikita WoW Addon Center",16,-16,"GameFontNormalLarge")
label(panel,"Общий центр настроек: /kikita addons",16,-44)
local open=UI.Button(panel,{label="Открыть настройки",width=180,onClick=function() InterfaceOptionsFrame:Hide();hub.Open() end})
open:SetPoint("TOPLEFT",16,-72)
InterfaceOptions_AddCategory(panel)