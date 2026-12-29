KikitaAddonsRegistry=KikitaAddonsRegistry or {}
local registry=KikitaAddonsRegistry
local hub={apiVersion=1}
KikitaWoWSettings=hub
for _,method in ipairs({"AttachVoice","Export","Prepare","Commit","OpenTransfer"}) do
    local name=method
    hub[name]=function(...) return KikitaSettingsIO[name](...) end
end
local window,buttons
local function text(parent,value,x,y,font)
    local label=parent:CreateFontString(nil,"ARTWORK",font or "GameFontHighlight")
    label:SetPoint("TOPLEFT",x,y); label:SetJustifyH("LEFT"); label:SetText(value)
    return label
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
    window.empty:SetText(#list==0 and "Другие аддоны Kikita не загружены." or "Выберите аддон, чтобы открыть его настройки.")
    for index,entry in ipairs(list) do
        local b=buttons[index]
        if not b then
            b=CreateFrame("Button",nil,window)
            b:SetWidth(356); b:SetHeight(54); b:SetPoint("TOPLEFT",22,-84-(index-1)*62)
            b:SetNormalTexture("Interface\\Buttons\\UI-Listbox-Highlight2")
            b:GetNormalTexture():SetAlpha(0.15)
            b:SetHighlightTexture("Interface\\QuestFrame\\UI-QuestTitleHighlight")
            b.title=text(b,"",12,-8,"GameFontNormal")
            b.description=text(b,"",12,-30,"GameFontHighlightSmall")
            buttons[index]=b
        end
        b.title:SetText(entry.title..(entry.version~="" and "  |cffaaaaaa"..entry.version.."|r" or ""))
        b.description:SetText(entry.description)
        b:SetScript("OnClick",function()
            window:Hide()
            local ok,errorText=pcall(entry.open)
            if not ok then DEFAULT_CHAT_FRAME:AddMessage("|cffff5555Kikita:|r не удалось открыть настройки: "..tostring(errorText)) end
        end)
        b:Show()
    end
    window:SetHeight(math.max(210,134+#list*62))
end
function hub.Open()
    if not window then
        local f=CreateFrame("Frame","KikitaWoWSettingsWindow",UIParent)
        window=f; buttons={}; f:SetWidth(400); f:SetPoint("CENTER"); f:SetFrameStrata("DIALOG")
        f:SetBackdrop({bgFile="Interface\\DialogFrame\\UI-DialogBox-Background",edgeFile="Interface\\DialogFrame\\UI-DialogBox-Border",tile=true,tileSize=32,edgeSize=32,insets={left=11,right=12,top=12,bottom=11}})
        f:SetBackdropColor(0,0,0,1); f:EnableMouse(true); f:SetMovable(true); f:SetClampedToScreen(true)
        f:RegisterForDrag("LeftButton"); f:SetScript("OnDragStart",f.StartMoving); f:SetScript("OnDragStop",f.StopMovingOrSizing)
        tinsert(UISpecialFrames,"KikitaWoWSettingsWindow")
        text(f,"Аддоны Kikita",22,-20,"GameFontNormalLarge")
        window.empty=text(f,"",22,-54,"GameFontHighlightSmall")
        local close=CreateFrame("Button",nil,f,"UIPanelCloseButton"); close:SetPoint("TOPRIGHT",-6,-6)
        local done=CreateFrame("Button",nil,f,"UIPanelButtonTemplate")
        done:SetWidth(112); done:SetHeight(24); done:SetPoint("BOTTOMRIGHT",-22,20); done:SetText("Закрыть")
        done:SetScript("OnClick",function() f:Hide() end)
        local export=CreateFrame("Button",nil,f,"UIPanelButtonTemplate")
        export:SetWidth(104); export:SetHeight(24); export:SetPoint("BOTTOMLEFT",22,20); export:SetText("Экспорт")
        export:SetScript("OnClick",function() if hub.OpenTransfer then hub.OpenTransfer(false) end end)
        local import=CreateFrame("Button",nil,f,"UIPanelButtonTemplate")
        import:SetWidth(104); import:SetHeight(24); import:SetPoint("BOTTOMLEFT",134,20); import:SetText("Импорт")
        import:SetScript("OnClick",function() if hub.OpenTransfer then hub.OpenTransfer(true) end end)
        f:SetScript("OnShow",refresh)
    end
    refresh(); window:Show(); window:Raise()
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
local panel=CreateFrame("Frame","KikitaWoWSettingsOptions",UIParent)
panel.name="Kikita WoW"
text(panel,"Аддоны Kikita",16,-16,"GameFontNormalLarge")
text(panel,"Общий центр настроек: /kikita addons",16,-44,"GameFontHighlight")
local open=CreateFrame("Button",nil,panel,"UIPanelButtonTemplate")
open:SetWidth(180); open:SetHeight(24); open:SetPoint("TOPLEFT",16,-72); open:SetText("Открыть настройки")
open:SetScript("OnClick",function() InterfaceOptionsFrame:Hide(); hub.Open() end)
InterfaceOptions_AddCategory(panel)
