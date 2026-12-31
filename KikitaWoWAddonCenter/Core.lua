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
    for _,card in ipairs(buttons) do card:Hide() end
    empty:SetText(#list==0 and "Другие аддоны Kikita не загружены." or "Выберите аддон, чтобы открыть его настройки.")
    for index,entry in ipairs(list) do
        local card=buttons[index]
        if not card then
            card=UI.Frame("Button",nil,listFrame)
            card:SetSize(348,60)
            card.title=UI.Label(card,"",13,"textMain","GameFontNormalSmall")
            card.title:SetPoint("TOPLEFT",12,-10)
            card.version=UI.Label(card,"",11,"textMuted","GameFontHighlightSmall")
            card.version:SetPoint("TOPRIGHT",-12,-10)
            card.description=UI.Label(card,"",12,"textMuted","GameFontHighlightSmall")
            card.description:SetPoint("TOPLEFT",12,-30)
            card.description:SetWidth(324);card.description:SetHeight(26)
            card.description:SetJustifyH("LEFT");card.description:SetJustifyV("TOP")
            card.hover=false
            UI.OnTheme(card,function()
                local p=UI.Pal()
                UI.Surface(card,7,card.hover and p.accentSoft or p.bgElevated,card.hover and p.accentBd or p.bdSubtle)
            end)
            card:SetScript("OnEnter",function()
                card.hover=true;local p=UI.Pal();UI.Surface(card,7,p.accentSoft,p.accentBd)
            end)
            card:SetScript("OnLeave",function()
                card.hover=false;local p=UI.Pal();UI.Surface(card,7,p.bgElevated,p.bdSubtle)
            end)
            buttons[index]=card
        end
        card:ClearAllPoints();card:SetPoint("TOPLEFT",0,-(index-1)*68)
        card.title:SetText(entry.title);card.version:SetText(entry.version)
        card.description:SetText(entry.description)
        card:SetScript("OnClick",function()
            window:Hide()
            local ok,errorText=pcall(entry.open)
            if not ok then DEFAULT_CHAT_FRAME:AddMessage("|cffff5555Kikita:|r не удалось открыть настройки: "..tostring(errorText)) end
        end)
        card:Show()
    end
    local height=math.max(1,#list*68-8)
    listFrame:SetHeight(height)
    scroll:SetHeight(math.min(280,height));scroll:SyncScroll()
    window:SetHeight(150+math.min(280,height))
end
function hub.Open()
    if not window then
        window=UI.Dialog("KikitaWoWSettingsWindow","Аддоны Kikita",392,250,"Kikita WoW Addon Center — 0.3.1 Beta")
        buttons={}
        empty=label(window,"",16,-66,"GameFontHighlightSmall")
        scroll=UI.Scroll(window,360,200);scroll:SetPoint("TOPLEFT",16,-92)
        listFrame=UI.Frame("Frame",nil,scroll.scroll)
        listFrame:SetSize(348,1);scroll:SetContent(listFrame)
        local divider=window:CreateTexture(nil,"ARTWORK")
        divider:SetHeight(1);divider:SetPoint("BOTTOMLEFT",16,55);divider:SetPoint("BOTTOMRIGHT",-16,55)
        UI.OnTheme(divider,UI.DividerPaint or function() UI.SetSolid(divider,UI.Pal().bdSubtle) end)
        local export=UI.Button(window,{label="Экспорт",width=176,onClick=function() hub.OpenTransfer(false) end})
        export:SetPoint("BOTTOMLEFT",16,16)
        local import=UI.Button(window,{label="Импорт",width=176,onClick=function() hub.OpenTransfer(true) end})
        import:SetPoint("BOTTOMLEFT",200,16)
    end
    if not window:IsShown() then refresh();window:Show() end
    UI.FocusDialog(window)
end
UI.RegisterView("addon-center",function()
    KikitaWoWAddonCenterView=KikitaWoWAddonCenterView or {}
    return KikitaWoWAddonCenterView
end,function()
    local position=UI.CaptureDialog(window)
    if position then position.scroll=scroll.scroll:GetVerticalScroll();return position end
end,function(state)
    hub.Open();UI.RestoreDialog(window,state)
    if state.scroll then scroll.scroll:SetVerticalScroll(state.scroll) end
end)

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
