REPOS=REPOS or (arg and arg[1] and arg[1]:gsub("/kikita%-wow%-addon%-center/KikitaWoWAddonCenter/?$","")) or "outputs"
local checks=0
local function check(ok,text) assert(ok,text);checks=checks+1 end
local function nop() end
local frames={}
local methods={}
local meta={__index=function(_,key)
    if methods[key] then return methods[key] end
    if key:match("^Get") then return function() return 100 end end
    if key:match("^%u") then return nop end
end}
function CreateFrame(kind,name,parent,template)
    local f=setmetatable({name=name,parent=parent,scripts={},shown=true,text=""},meta)
    frames[#frames+1]=f
    if name then _G[name]=f end
    if name and template=="UIPanelScrollFrameTemplate" then
        _G[name.."ScrollBar"]=CreateFrame("Slider")
        _G[name.."ScrollBarScrollUpButton"]=CreateFrame("Button")
        _G[name.."ScrollBarScrollDownButton"]=CreateFrame("Button")
    end
    return f
end
function methods:SetScript(key,fn) self.scripts[key]=fn end
function methods:GetScript(key) return self.scripts[key] end
function methods:GetParent() self.parent=self.parent or CreateFrame("Frame");return self.parent end
function methods:HookScript(key,fn)
    local old=self.scripts[key]
    self.scripts[key]=function(...) if old then old(...) end;fn(...) end
end
function methods:SetText(value)
    local changed=self.text~=value;self.text=value
    if changed and self.scripts.OnTextChanged then self.scripts.OnTextChanged(self,false) end
end
function methods:GetText() return self.text end
function methods:GetName() return self.name end
function methods:GetFont() return "Font",12,"" end
function methods:GetStringWidth() return #(self.text or "")*6 end
function methods:GetFrameLevel() return 1 end
function methods:GetChildren() end
function methods:GetHeight() return self.height or 100 end
function methods:GetWidth() return self.width or 100 end
function methods:SetSize(w,h) self.width=w;self.height=h end
function methods:SetWidth(w) self.width=w end
function methods:SetHeight(h) self.height=h end
function methods:CreateFontString() return CreateFrame("FontString") end
function methods:CreateTexture() return CreateFrame("Texture") end
function methods:GetFontString() self.font=self.font or CreateFrame("FontString");return self.font end
function methods:GetNormalTexture() return CreateFrame("Texture") end
function methods:Show()
    local was=self.shown;self.shown=true
    if not was and self.scripts.OnShow then self.scripts.OnShow(self) end
end
function methods:Hide()
    local was=self.shown;self.shown=false
    if was and self.scripts.OnHide then self.scripts.OnHide(self) end
end
function methods:IsShown() return self.shown end
function methods:SetFocus()
    if self.scripts.OnEditFocusGained then self.scripts.OnEditFocusGained(self) end
end
function methods:ClearFocus() end
function methods:HighlightText() self.highlighted=true end
function methods:EnableKeyboard(value) self.keyboard=value end
function methods:Enable() self.enabled=true end
function methods:Disable() self.enabled=false end
function methods:LockHighlight() end
function methods:UnlockHighlight() end
UIParent=CreateFrame("Frame","UIParent")
DEFAULT_CHAT_FRAME={AddMessage=nop};UISpecialFrames={};SlashCmdList={};tinsert=table.insert
ChatFontNormal={};InterfaceOptionsFrame=CreateFrame("Frame")
function InterfaceOptions_AddCategory() end
local loaded={KikitaWoWInventory=true,KikitaWoWVoiceInput=true,KikitaWoWWhoFilter=false}
function IsAddOnLoaded(name) return loaded[name] end
function GetAddOnMetadata() return "0.1.0" end
function time() return 1000 end
local combat=false
function InCombatLockdown() return combat end
local bindings={F5="KIKITA_WOW_SORT",["ALT-F6"]="TOGGLEBAGS"}
function GetBindingKey(action)
    local result={}
    for key,value in pairs(bindings) do if value==action then result[#result+1]=key end end
    table.sort(result);return unpack(result)
end
function GetBindingAction(key) return bindings[key] or "" end
function SetBinding(key,action) if key=="INVALID" then return false end;bindings[key]=action;return true end
function SaveBindings() end
function GetCurrentBindingSet() return 1 end
function GetBindingText(key) return key end
function IsAltKeyDown() return false end
function IsControlKeyDown() return false end
function IsShiftKeyDown() return false end
function CloseDropDownMenus() end
function UIDropDownMenu_SetWidth() end
function UIDropDownMenu_Initialize() end
function UIDropDownMenu_SetText() end
function ScrollingEdit_OnTextChanged() end
ScrollingEdit_OnCursorChanged=nop;ScrollingEdit_OnUpdate=nop
local reloaded=false
function ReloadUI() reloaded=true end
function GetLocale() return "ruRU" end
local center=REPOS.."/kikita-wow-addon-center/KikitaWoWAddonCenter/"
local inventory=REPOS.."/kikita-wow-inventory/KikitaWoWInventory/"
local who=REPOS.."/kikita-wow-who-filter/"
for _,file in ipairs({"Locale","Locale-enUS","Locale-ruRU"}) do assert(loadfile(center.."Lib/"..file..".lua"))() end
assert(loadfile(center.."Lib/UI.lua"))("KikitaWoWAddonCenter")
assert(loadfile(center.."Lib/Json.lua"))()
assert(loadfile(center.."Lib/SettingsIO.lua"))()
assert(loadfile(center.."Lib/TransferUI.lua"))()
assert(KikitaSettingsIO.revision==5 and KikitaUI.transferRevision==6)
GameTooltip=CreateFrame("GameTooltip")
-- As in the game: an addon with a newer bundled kit replaces the older copy.
assert(loadfile(inventory.."Lib/UI.lua"))("KikitaWoWInventory")
local inventoryNs={}
for _,file in ipairs({"enUS","ruRU"}) do assert(loadfile(inventory.."Locales/"..file..".lua"))("KikitaWoWInventory",inventoryNs) end
for _,file in ipairs({"Bootstrap","Schema","Categories","Planner","Config","SettingsData","Options"}) do
    assert(loadfile(inventory..file..".lua"))("KikitaWoWInventory",inventoryNs)
end
local UF={}
for _,file in ipairs({"enUS","ruRU"}) do assert(loadfile(who.."Locales/"..file..".lua"))("KikitaWoWWhoFilter",UF) end
assert(loadfile(who.."Client.lua"))("KikitaWoWWhoFilter",UF)
assert(loadfile(who.."Filters.lua"))("KikitaWoWWhoFilter",UF)
UF.current=UF.Copy();UF.scan={rows={}};UF.Refresh=nop
UF.Apply=function(value) UF.current=UF.Normalize(value);KikitaWoWUsersFilterDB=UF.Copy(UF.current) end
assert(loadfile(who.."Settings.lua"))("KikitaWoWWhoFilter",UF)
UF.BuildSettings()
KikitaWoWVoice_State={stamp=1,key="F8",mic="private-device-id",lang="ru",words="",autoSend=true,sounds=true}
KikitaWoWVoice={OpenSettings=nop,LoadSettings=nop}
SLASH_KIKITAWOWVOICE2="/kikita"
local centerNs={}
for _,file in ipairs({"enUS","ruRU"}) do assert(loadfile(center.."Locales/"..file..".lua"))("KikitaWoWAddonCenter",centerNs) end
assert(loadfile(center.."Core.lua"))("KikitaWoWAddonCenter",centerNs)
local H,J=KikitaWoWSettings,KikitaSettingsJSON
check(#H.List()==2,"only loaded addons")
loaded.KikitaWoWWhoFilter=true
check(#H.List()==3,"loaded Who appears")
check(SLASH_KIKITAADDONS1=="/kikita" and not SLASH_KIKITAWOWVOICE2,"slash command compatibility")
SlashCmdList.KIKITAADDONS("")
check(KikitaWoWSettingsWindow:IsShown(),"center opens")
KikitaWoWSort.OpenSettings()
local keyButton
for _,frame in ipairs(frames) do
    if frame.GetValue and frame.GetText and frame.scripts.OnClick then
        local label=frame:GetText()
        if type(label)=="string" and label:find("Клавиша ",1,true)==1 then keyButton=frame end
    end
end
check(keyButton~=nil,"shared key selector exists")
keyButton:GetScript("OnClick")(keyButton)
check(keyButton.keyboard,"capture starts")
keyButton:GetScript("OnKeyDown")(keyButton,"F7")
check(not keyButton.keyboard and keyButton:GetValue()=="F7" and bindings.F7=="KIKITA_WOW_SORT" and not bindings.F5,"capture applies binding immediately")
keyButton:GetScript("OnClick")(keyButton)
KikitaWoWInventorySettings:Hide()
check(not keyButton.keyboard,"hiding inventory cancels capture")
local original=assert(H.Export())
check(not original:find("private-device-id",1,true),"private microphone excluded")
local data=assert(J.Decode(original))
check(data.addons["bag-sort"].settingsVersion==4 and data.addons["who-filter"] and data.addons["voice-input"],"all modules exported")
check(J.Encode(data)==original,"deterministic JSON")
data.addons["bag-sort"].data.keys={"ALT-F6"}
data.addons["who-filter"].data.minLevel=20;data.addons["who-filter"].data.maxLevel=50
data.addons["voice-input"].data.words="Тест, ёж 😀"
local changed=assert(J.Encode(data))
local batch=assert(H.Prepare(changed))
check(bindings["ALT-F6"]=="TOGGLEBAGS" and UF.current.minLevel==1 and KikitaWoWVoiceDB==nil,"prepare has no mutations")
check(batch.summary:find("TOGGLEBAGS",1,true),"preview describes displaced binding")
check(H.Commit(batch),"full import succeeds")
check(bindings["ALT-F6"]=="KIKITA_WOW_SORT" and not bindings.F5,"inventory binding imported")
check(UF.current.minLevel==20 and KikitaWoWUsersFilterDB.maxLevel==50,"Who imported")
check(KikitaWoWVoiceDB.words=="Тест, ёж 😀" and KikitaWoWVoiceDB.mic=="private-device-id","voice imported without changing local device")
check(not reloaded,"commit does not reload")
local exported=assert(H.Export())
local single=assert(H.Export("bag-sort"))
local record=assert(J.Decode(single))
check(record.addons["bag-sort"] and not record.addons["voice-input"],"scoped export")
check(#assert(H.Prepare(single)).plans==1 and #assert(H.Prepare(exported,"bag-sort")).plans==1,"scoped import")
check(not H.Prepare(single,"voice-input"),"missing scoped data rejected")
record=assert(J.Decode(exported));record.addons["voice-input"].settingsVersion=999
check(H.Prepare(assert(J.Encode(record)),"bag-sort")~=nil,"unrelated future schema ignored")
check(not H.Prepare(assert(J.Encode(record))),"future schema rejected")
record=assert(J.Decode(exported));record.formatVersion=2
check(not H.Prepare(assert(J.Encode(record))),"future format rejected")
record=assert(J.Decode(exported));record.addons.absent={settingsVersion=1,data={a=true}}
check(assert(H.Prepare(assert(J.Encode(record)))).summary:find("absent",1,true),"absent addons reported")
loaded.KikitaWoWVoiceInput=false
check(#assert(H.Prepare(exported)).plans==2,"missing addon skipped")
loaded.KikitaWoWVoiceInput=true
local inventoryModule=KikitaWoWSort
local view=inventoryModule.GetViewSettings()
local oldPlan=assert(inventoryModule.PrepareImport({keys={"F9"}},1))
check(not bindings.F9 and oldPlan.apply(),"legacy inventory schema applies")
check(inventoryModule.GetViewSettings().columns==view.columns and oldPlan.rollback(),"legacy view preserved and rollback")
check(not inventoryModule.PrepareImport({keys={},columns=0,scale=1},2),"invalid inventory rejected")
local fault=0
loaded.Fault=true
H.Register("zzfault",{addon="Fault",title="Fault",settingsVersion=1,open=nop,
    exportSettings=function() return {value=fault} end,
    prepareImport=function()
        local previous=fault
        return {apply=function() fault=99;return nil,"test failure" end,rollback=function() fault=previous;return true end}
    end})
record=assert(J.Decode(assert(H.Export())))
record.addons["bag-sort"].data.keys={"F10"};bindings.F10="JUMP"
record.addons["voice-input"].data.words="Must roll back"
batch=assert(H.Prepare(assert(J.Encode(record))))
check(not H.Commit(batch),"late failure reported")
check(bindings.F10=="JUMP" and bindings["ALT-F6"]=="KIKITA_WOW_SORT","foreign and own bindings restored")
check(KikitaWoWVoiceDB.words=="Тест, ёж 😀" and fault==0,"earlier and failed plans rolled back")
loaded.Fault=false;KikitaAddonsRegistry.zzfault=nil
batch=assert(H.Prepare(exported));bindings.F9="KIKITA_WOW_SORT"
check(not H.Commit(batch),"stale preview rejected");bindings.F9=nil
combat=true;check(not H.Commit(assert(H.Prepare(exported))),"combat blocks commit");combat=false
for _,bad in ipairs({'{"a":1,"a":2}','[1,]','01','1e999','{"a":null} trailing','loadstring("evil")','{"x":NaN}'}) do
    check(not J.Decode(bad),"invalid JSON rejected")
end
check(J.Decode('"\\uD83D\\uDE00"')=="😀","Unicode surrogate pair")
check(not J.Decode(string.rep("[",18).."0"..string.rep("]",18)),"depth limit")
check(not J.Decode(string.rep(" ",65537)),"size limit")
local cycle={};cycle.self=cycle
check(not J.Encode(cycle) and not J.Encode({value=math.huge}),"invalid values rejected")
H.OpenTransfer(false,"bag-sort")
local transfer=KikitaWoWTransferWindow
check(transfer.box:GetText():find("kikita-settings",1,true) and transfer.box.highlighted,"export text selected automatically")
check(transfer.onlyId=="bag-sort","transfer scoped to module")
H.OpenTransfer(true)
check(transfer.box:GetText()=="" and transfer.importing,"import starts empty")
record=assert(J.Decode(exported));record.addons["who-filter"].data.minLevel=25
transfer.box:SetText(assert(J.Encode(record)))
transfer.apply:GetScript("OnClick")(transfer.apply)
check(UF.current.minLevel==25 and transfer.reload:IsShown(),"one click validates and imports")
check(not reloaded,"import does not force reload")
transfer.reload:GetScript("OnClick")(transfer.reload)
check(reloaded,"reload occurs only on explicit action")
H.OpenTransfer(false)
check(KikitaWoWTransferWindow==transfer,"transfer window reused")
local stableJson,stableIO,stableNull=KikitaSettingsJSON,KikitaSettingsIO,KikitaSettingsJSON.null
assert(loadfile(center.."Lib/Json.lua"))()
assert(loadfile(center.."Lib/SettingsIO.lua"))()
assert(loadfile(center.."Lib/TransferUI.lua"))()
check(KikitaSettingsJSON==stableJson and KikitaSettingsIO==stableIO and KikitaSettingsJSON.null==stableNull,"shared APIs preserve identity")
check(KikitaSettingsIO.revision==5 and KikitaUI.transferRevision==6,"shared revisions current")
print("PASS: "..checks.." ecosystem checks, full transfer and transactional rollback")
