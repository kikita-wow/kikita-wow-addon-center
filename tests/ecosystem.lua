local checks=0
local unpack=unpack or table.unpack
local function check(ok,text) assert(ok,text);checks=checks+1 end
local frames,loaded={}, {KikitaWoWInventory=true,KikitaWoWVoiceInput=true,['KikitaWoWWhoFilter']=false}
local methods={}
local function nop() end
local function object(name)
    local result=setmetatable({name=name,scripts={},shown=true,text=''}, {__index=function(_,key) return methods[key] or (key:match('^%u') and nop or nil) end})
    if name then _G[name]=result end
    return result
end
function CreateFrame(_,name) local f=object(name);frames[#frames+1]=f;return f end
function methods:SetScript(key,fn) self.scripts[key]=fn end
function methods:GetScript(key) return self.scripts[key] end
function methods:SetText(value) self.text=value;if self.scripts.OnTextChanged then self.scripts.OnTextChanged(self) end end
function methods:GetText() return self.text end
function methods:CreateFontString() return object() end
function methods:GetNormalTexture() return object() end
function methods:GetFrameLevel() return 1 end
function methods:Show() self.shown=true;if self.scripts.OnShow then self.scripts.OnShow(self) end end
function methods:Hide() self.shown=false;if self.scripts.OnHide then self.scripts.OnHide(self) end end
function methods:IsShown() return self.shown end
function methods:EnableKeyboard(value) self.keyboard=value end
function methods:Enable() self.enabled=true end
function methods:Disable() self.enabled=false end
UIParent=object();DEFAULT_CHAT_FRAME={AddMessage=nop};UISpecialFrames={};SlashCmdList={};tinsert=table.insert
ChatFontNormal={};InterfaceOptionsFrame=object();function InterfaceOptions_AddCategory() end
function IsAddOnLoaded(name) return loaded[name] end
function GetAddOnMetadata() return '0.1.0' end
function time() return 1000 end
local combat=false
function InCombatLockdown() return combat end
local bindings={F5='KIKITA_WOW_SORT',['ALT-F6']='TOGGLEBAGS'}
local saves=0
function GetBindingKey(action)
    local result={};for key,value in pairs(bindings) do if value==action then result[#result+1]=key end end;table.sort(result);return unpack(result)
end
function GetBindingAction(key) return bindings[key] or '' end
function SetBinding(key,action) if key=='INVALID' then return false end;bindings[key]=action;return true end
function SaveBindings() saves=saves+1 end
function GetCurrentBindingSet() return 1 end
function GetBindingText(key) return key end
function IsAltKeyDown() return false end
function IsControlKeyDown() return false end
function IsShiftKeyDown() return false end
function ScrollingEdit_OnTextChanged() end
ScrollingEdit_OnCursorChanged=nop;ScrollingEdit_OnUpdate=nop
local reloaded=false;function ReloadUI() reloaded=true end
KikitaWoWSort={version='2.0.0',IsRunning=function()return false end,Start=nop,Print=nop}
assert(loadfile('outputs/kikita-wow-inventory/KikitaWoWInventory/Config.lua'))()
assert(loadfile('outputs/kikita-wow-inventory/KikitaWoWInventory/Settings.lua'))()
local UF={}
assert(loadfile('outputs/kikita-wow-who-filter/Filters.lua'))('KikitaWoWWhoFilter',UF)
UF.current=UF.Copy();UF.scan={rows={}};UF.Refresh=nop
assert(loadfile('outputs/kikita-wow-who-filter/Settings.lua'))('KikitaWoWWhoFilter',UF)
KikitaWoWVoice_State={stamp=1,key='F8',mic='private-device-id',lang='ru',words='',autoSend=true,sounds=true}
KikitaWoWVoice={OpenSettings=nop,LoadSettings=nop}
SLASH_KIKITAWOWVOICE2='/kikita'
assert(loadfile('outputs/kikita-wow-addon-center/KikitaWoWAddonCenter/Json.lua'))()
assert(loadfile('outputs/kikita-wow-addon-center/KikitaWoWAddonCenter/SettingsIO.lua'))()
assert(loadfile('outputs/kikita-wow-addon-center/KikitaWoWAddonCenter/Core.lua'))()
local H,J=KikitaWoWSettings,KikitaSettingsJSON
check(#H.List()==2,'shows only loaded addons')
loaded['KikitaWoWWhoFilter']=true
check(#H.List()==3,'loaded third addon appears')
check(SLASH_KIKITAADDONS1=='/kikita' and not SLASH_KIKITAADDONS3,'primary command, no /kit alias')
check(not SLASH_KIKITAWOWVOICE2,'old Voice alias collision removed')
SlashCmdList.KIKITAADDONS('');check(KikitaWoWSettingsWindow:IsShown(),'primary command opens hub')
KikitaWoWSort.OpenSettings();local sortWindow=KikitaWoWSortWindow
check(sortWindow and sortWindow:IsShown(),'sort settings open independently')
-- Key selection is in the custom addon window, not a jump to native settings.
local keyButton
for _,frame in ipairs(frames) do if frame.text=='Выбрать клавишу' then keyButton=frame end end
check(keyButton~=nil,'direct key selector exists')
keyButton.scripts.OnClick();check(sortWindow.capturing and sortWindow.keyboard,'capture active')
sortWindow.scripts.OnKeyDown(sortWindow,'F7')
check(not sortWindow.capturing and not sortWindow.keyboard and sortWindow.newKey=='F7','capture ends after key')
check(bindings.F7==nil,'draft key does not apply immediately')
local apply
for _,frame in ipairs(frames) do if frame.text=='Применить' then apply=frame end end
apply.scripts.OnClick();check(bindings.F7=='KIKITA_WOW_SORT' and not bindings.F5,'key applied and saved')
keyButton.scripts.OnClick();sortWindow:Hide();check(not sortWindow.keyboard,'hidden window releases keyboard')
local source=assert(H.Export())
check(not source:find('private-device-id',1,true),'device ID excluded')
local decoded=assert(J.Decode(source))
check(decoded.formatVersion==1 and decoded.addons["bag-sort"].settingsVersion==2,'versioned export')
decoded.addons["bag-sort"].data.keys={'ALT-F6'}
decoded.addons["who-filter"].data.minLevel=20;decoded.addons["who-filter"].data.maxLevel=50
decoded.addons["voice-input"].data.words='Тест, ёж 😀'
local changed=assert(J.Encode(decoded))
local batch=assert(H.Prepare(changed))
check(bindings['ALT-F6']=='TOGGLEBAGS' and UF.current.minLevel==1,'prepare has no mutations')
check(batch.summary:find('TOGGLEBAGS',1,true),'preview includes displaced binding')
check(H.Commit(batch),'commit succeeds')
check(bindings['ALT-F6']=='KIKITA_WOW_SORT' and not bindings.F7,'sort bindings imported')
check(UF.current.minLevel==20 and KikitaWoWUsersFilterDB.maxLevel==50,'filters imported')
check(KikitaWoWVoiceDB.words=='Тест, ёж 😀' and KikitaWoWVoiceDB.mic=='private-device-id','Voice imports portable settings and keeps local microphone')
check(not reloaded,'core import does not reload early')
check(KikitaWoWVoiceDB.stamp>1000-1,'Voice import beats old stamp')
local exported=assert(H.Export())
check(J.Encode(J.Decode(exported))==exported,'round-trip deterministic JSON')
decoded=assert(J.Decode(exported));decoded.addons["bag-sort"].settingsVersion=3
check(not H.Prepare(assert(J.Encode(decoded))),'future module schema rejected')

local inventory=KikitaWoWSort
local beforeView=inventory.GetViewSettings()
local oldPlan=assert(inventory.PrepareImport({keys={'F9'}},1))
check(inventory.GetViewSettings().columns==beforeView.columns and bindings.F9==nil,'old Inventory import prepares without mutation')
check(oldPlan.apply(),'schema 1 key-only settings migrate')
check(inventory.GetViewSettings().columns==beforeView.columns,'old import preserves current view settings')
check(oldPlan.rollback(),'old Inventory import can roll back')
check(not inventory.PrepareImport({keys={},columns=0,scale=1},2),'invalid Inventory view rejected')
local viewPlan=assert(inventory.PrepareImport({keys={},columns=14,scale=1.2},2))
check(viewPlan.apply() and inventory.GetViewSettings().columns==14,'new Inventory view imported')
check(viewPlan.rollback() and inventory.GetViewSettings().columns==beforeView.columns,'view settings roll back with key bindings')
decoded=assert(J.Decode(exported));decoded.formatVersion=2
check(not H.Prepare(assert(J.Encode(decoded))),'future export format rejected')
decoded=assert(J.Decode(exported));decoded.addons["voice-input"].data.autoSend='yes'
check(not H.Prepare(assert(J.Encode(decoded))),'incorrect field type rejected')
decoded=assert(J.Decode(exported));decoded.addons["who-filter"].data={guild='NO'}
check(H.Prepare(assert(J.Encode(decoded)))~=nil,'missing new fields get defaults')
decoded=assert(J.Decode(exported));decoded.addons.absent={settingsVersion=1,data={a=true}}
check(assert(H.Prepare(assert(J.Encode(decoded)))).summary:find('absent',1,true),'uninstalled addon explicitly skipped')
-- Changing settings after preview invalidates the batch.
batch=assert(H.Prepare(exported));bindings.F9='KIKITA_WOW_SORT'
check(not H.Commit(batch),'stale preview rejected');bindings.F9=nil
-- Simulate a failure after Sort and Voice and verify rollback restores a stolen key too.
local fault=0
loaded.Fault=true
H.Register('zzfault',{addon='Fault',title='Fault',settingsVersion=1,open=nop,exportSettings=function()return {value=fault}end,
    prepareImport=function()local previous=fault;return {apply=function()fault=99;return nil,'test failure'end,rollback=function()fault=previous;return true end}end})
decoded=assert(J.Decode(assert(H.Export())));decoded.addons["bag-sort"].data.keys={'F10'};bindings.F10='JUMP'
decoded.addons["voice-input"].data.words='Must roll back'
batch=assert(H.Prepare(assert(J.Encode(decoded))))
check(not H.Commit(batch),'failed transaction reports error')
check(bindings.F10=='JUMP' and bindings['ALT-F6']=='KIKITA_WOW_SORT','rollback restores both own and foreign binding')
check(KikitaWoWVoiceDB.words=='Тест, ёж 😀' and fault==0,'rollback restores Voice and failed module')
loaded.Fault=false;KikitaAddonsRegistry.zzfault=nil
combat=true;check(not H.Commit(assert(H.Prepare(exported))),'combat blocks import');combat=false
for _,bad in ipairs({'{"a":1,"a":2}','[1,]','01','1e999','{"a":null} trailing','{"x":"\\uD800"}','loadstring("evil")','{"x":NaN}','{"x":.5}'}) do check(not J.Decode(bad),'invalid JSON rejected: '..bad) end
check(J.Decode('"\\uD83D\\uDE00"')=='😀','Unicode surrogate pair')
check(J.Decode('"\\u0451"')=='ё','Unicode Cyrillic escape')
check(not J.Decode(string.rep('[',18)..'0'..string.rep(']',18)),'depth bounded')
check(not J.Decode(string.rep(' ',65537)),'size bounded')
local cycle={};cycle.self=cycle;check(not J.Encode(cycle),'cycle rejected')
check(not J.Encode({value=math.huge}),'nonfinite number rejected')
H.OpenTransfer(false);check(KikitaWoWTransferWindow.box:GetText():find('kikita-settings',1,true),'export UI populated')
H.OpenTransfer(true);check(KikitaWoWTransferWindow.importing and KikitaWoWTransferWindow.box:GetText()=='','import UI starts empty')
print('PASS: '..checks..' ecosystem checks: hub, key capture, JSON, schema, import/export, rollback and compatibility')
local single=assert(H.Export('bag-sort'))
local record=assert(J.Decode(single))
check(record.addons['bag-sort'] and not record.addons['voice-input'],'single export contains only selected addon')
check(#assert(H.Prepare(single)).plans==1,'center accepts single export')
check(#assert(H.Prepare(exported,'bag-sort')).plans==1,'single addon extracts itself from full export')
check(not H.Prepare(single,'voice-input'),'single addon rejects export without its own data')
record=assert(J.Decode(exported));record.addons['voice-input'].settingsVersion=999
check(H.Prepare(assert(J.Encode(record)),'bag-sort')~=nil,'unrelated future schema ignored by scoped import')
loaded.KikitaWoWVoiceInput=false
local partial=assert(H.Prepare(exported))
check(#partial.plans==2 and partial.summary:find('voice-input',1,true),'center skips module missing on new computer')
loaded.KikitaWoWVoiceInput=true
record=assert(J.Decode(single));record.addons.sort=record.addons['bag-sort'];record.addons['bag-sort']=nil
check(H.Prepare(assert(J.Encode(record)))~=nil,'old development IDs migrate')
H.OpenTransfer(false,'bag-sort')
check(KikitaWoWTransferWindow.onlyId=='bag-sort','per-addon transfer UI scoped by stable ID')
print('PASS: '..checks..' checks including bidirectional one/all import and missing addons')
record=assert(J.Decode(single));record.addons['bag-sort'].data.keys=J.null
check(not H.Prepare(assert(J.Encode(record))),'JSON null is not an empty binding array')
local stableJson,stableIO,stableNull=KikitaSettingsJSON,KikitaSettingsIO,KikitaSettingsJSON.null
stableJson.revision=1;stableIO.revision=1
local oldWindow=KikitaWoWTransferWindow
assert(loadfile('outputs/kikita-wow-addon-center/KikitaWoWAddonCenter/Json.lua'))()
assert(loadfile('outputs/kikita-wow-addon-center/KikitaWoWAddonCenter/SettingsIO.lua'))()
check(KikitaSettingsJSON==stableJson and KikitaSettingsIO==stableIO,'shared APIs upgrade in place')
check(KikitaSettingsJSON.null==stableNull,'shared JSON null identity survives upgrades')
check(KikitaSettingsIO.revision==2 and KikitaSettingsJSON.revision==2,'newest shared revision is active')
H.OpenTransfer(false,'bag-sort')
check(KikitaWoWTransferWindow==oldWindow,'shared UI survives library upgrades without duplicate windows')
local originalExport=KikitaAddonsRegistry['bag-sort'].exportSettings
KikitaAddonsRegistry['bag-sort'].exportSettings=function()error('export failed')end
local valid,problem=pcall(H.Prepare,single)
check(valid and problem==nil,'module export failures do not crash import preview')
KikitaAddonsRegistry['bag-sort'].exportSettings=originalExport
print('PASS: '..checks..' ecosystem checks including null validation and mixed library revisions')
