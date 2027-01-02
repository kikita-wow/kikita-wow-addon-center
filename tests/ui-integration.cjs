const fs=require('fs'),path=require('path');
const {lua,lauxlib,lualib,to_luastring}=require('fengari');
const ui=path.resolve(process.argv[2] || path.join(__dirname,'../../kikita-wow-ui/KikitaWoWUI'));
const root=path.resolve(__dirname,'../KikitaWoWAddonCenter');
let L;
function run(source) {
    if(lauxlib.luaL_dostring(L,to_luastring(source))!==lua.LUA_OK) throw Error(lua.lua_tojsstring(L,-1));
}
for(const theme of ['blizzard','dark','light']) {
L=lauxlib.luaL_newstate();lualib.luaL_openlibs(L);
run(fs.readFileSync(path.join(ui,'../../kikita-wow-ui/tests/mock.lua'),'utf8'));
run("function InterfaceOptions_AddCategory() end; InterfaceOptionsFrame=CreateFrame('Frame'); function IsAddOnLoaded(name) return name=='Example' end; function GetLocale() return 'ruRU' end");
const toc=fs.readFileSync(path.join(ui,'KikitaWoWUI.toc'),'utf8').split(/\r?\n/);
for(const file of toc.filter(x=>x.endsWith('.lua') && !['Gallery.lua','Transfer.lua','Settings.lua'].includes(x))) run(fs.readFileSync(path.join(ui,file),'utf8'));
run("KikitaAddonsRegistry={example={addon='Example',title='Example',description='Test',open=function() end},missing={addon='Missing',open=function() end}}");
run("local ns={}; for _,source in ipairs({"+['Locales/enUS.lua','Locales/ruRU.lua','Core.lua'].map(f=>JSON.stringify(fs.readFileSync(path.join(root,f),'utf8'))).join(',')+"}) do assert(load(source))('KikitaWoWAddonCenter',ns) end");

run("KikitaUI.State.theme='"+theme+"'; local list=KikitaWoWSettings.List();assert(#list==1 and list[1].id=='example');KikitaWoWSettings.Open();assert(KikitaWoWSettingsWindow:IsShown());local before=frameCount;KikitaWoWSettings.Open();assert(frameCount==before);KikitaWoWSettingsWindow:Hide()");

}
console.log('PASS: Center registry filtering and window reuse in three themes');