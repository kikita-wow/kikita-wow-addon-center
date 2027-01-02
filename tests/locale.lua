-- Localisation checks (Lua 5.1): python tools/check.py KikitaWoWAddonCenter --test tests/locale.lua
local root=(arg and arg[1]) or 'KikitaWoWAddonCenter'
local function read(path)
    local file=assert(io.open(root..'/'..path,'rb'),'missing '..path)
    local text=file:read('*a');file:close();return text
end
local files={}
for line in read('KikitaWoWAddonCenter.toc'):gmatch('[^\r\n]+') do
    if not line:find('^#') and line:find('%.lua%s*$') then
        assert(not line:find('/'),'TOC paths use backslashes: '..line)
        files[#files+1]=(line:gsub('\\','/'):gsub('%s+$',''))
    end
end

-- Permissive frame model: any method exists, only what the addon reads back works.
local function object(name)
    local o={name=name,scripts={},shown=true}
    local special={
        SetScript=function(self,k,f) self.scripts[k]=f end,
        HookScript=function(self,k,f) local old=self.scripts[k];self.scripts[k]=old and function(...) old(...);f(...) end or f end,
        GetScript=function(self,k) return self.scripts[k] end,
        SetText=function(self,v) self.text=v end,GetText=function(self) return self.text or '' end,
        Show=function(self) self.shown=true end,Hide=function(self) self.shown=false end,
        IsShown=function(self) return self.shown end,
        GetName=function(self) return self.name end,GetChildren=function() end,
        GetFontString=function(self) self.font=self.font or object();return self.font end,
        GetParent=function(self) self.parent=self.parent or object();return self.parent end,
    }
    return setmetatable(o,{__index=function(_,key)
        if type(key)~='string' or not key:find('^%u') then return nil end
        if special[key] then return special[key] end
        if key:find('^Create') or key:find('Texture$') and key:find('^Get') then return function() return object() end end
        if key:find('^Get') then return function() return 0 end end
        return function() end
    end})
end

local function environment(locale)
    local env={}
    setmetatable(env,{__index=_G});env._G=env
    local events={}
    env.CreateFrame=function(_,name,_,template)
        local frame=object(name);events[#events+1]=frame
        if name then
            env[name]=frame
            for _,suffix in ipairs({'Low','High','Text','ScrollBar','Button','Left','Middle','Right'}) do env[name..suffix]=object(name..suffix) end
        end
        return frame
    end
    env.GetLocale=function() return locale end
    env.UIParent=object('UIParent');env.UISpecialFrames={};env.SlashCmdList={};env.GameTooltip=object('GameTooltip')
    for _,name in ipairs({'UIDropDownMenu_Initialize','UIDropDownMenu_SetWidth','UIDropDownMenu_SetText','CloseDropDownMenus','PlaySound','InterfaceOptions_AddCategory'}) do env[name]=function() end end
    env.InCombatLockdown=function() return false end
    env.IsAddOnLoaded=function() return false end
    env.GetAddOnMetadata=function() return '1' end
    env.KikitaWoWVoice={OpenSettings=function() end}
    local ns={}
    for _,file in ipairs(files) do
        local chunk=assert(loadfile(root..'/'..file));setfenv(chunk,env);chunk('KikitaWoWAddonCenter',ns)
    end
    for _,frame in ipairs(events) do
        if frame.scripts.OnEvent then frame.scripts.OnEvent(frame,'PLAYER_LOGIN') end
    end
    env.KikitaWoWSettings.Open();env.KikitaSettingsIO.OpenTransfer(false)
    return env,ns
end

local ru,ruNs=environment('ruRU')
local en,enNs=environment('enUS')
local de,deNs=environment('deDE')
local function voice(env) return env.KikitaAddonsRegistry['voice-input'].description end
assert(voice(ru)~=voice(en) and voice(de)==voice(en),'Voice adapter follows the client language')
assert(ruNs.L('window.title')=='Аддоны Kikita' and deNs.L('window.title')=='Kikita Addons')
local function holders(value)
    local result={}
    for item in value:gmatch('%%[%d%.]*%a') do result[#result+1]=item end
    return table.concat(result,' ')
end
local function compare(set,label)
    local english,russian=set.languages.enUS.strings,set.languages.ruRU.strings
    for key in pairs(russian) do assert(english[key]~=nil,label..' no English: '..key) end
    for key,value in pairs(english) do
        local other=russian[key]
        assert(other~=nil,label..' no Russian: '..key)
        assert(type(value)==type(other),label..' plural mismatch: '..key)
        local expected=holders(type(value)=='table' and value[1] or value)
        for _,forms in ipairs({value,other}) do
            for _,form in ipairs(type(forms)=='table' and forms or {forms}) do
                assert(holders(form)==expected,label..' placeholders: '..key)
            end
        end
    end
end
local fresh=select(2,environment('enUS'))
compare(en.KikitaLocale.Shared,'shared');compare(fresh.L,'KikitaWoWAddonCenter')
for _,file in ipairs(files) do
    local code=read(file):gsub('%-%-[^\n]*','')
    if not file:find('ruRU') then assert(not code:find('[\208-\211][\128-\191]'),'Cyrillic outside language files: '..file) end
    for prefix,key in code:gmatch('%f[%w]([LT])%("([%w%.]+)"%s*[,%)]') do
        local set=prefix=='L' and fresh.L or en.KikitaLocale.Shared
        -- Keys ending with a dot are prefixes completed at run time.
        if not key:find('%.$') then assert(set.languages.enUS.strings[key]~=nil,file..': unknown key '..key) end
    end
end
print('PASS: localisation (ruRU, enUS, deDE)')
