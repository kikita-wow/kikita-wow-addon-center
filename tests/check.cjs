const fs=require('fs'),path=require('path');
const {lua,lauxlib,lualib,to_luastring,to_jsstring}=require('fengari');
const parse=require('luaparse');
const repos=path.resolve(__dirname,'../..').replace(/\\/g,'/');
const L=lauxlib.luaL_newstate();lualib.luaL_openlibs(L);
lua.lua_pushstring(L,to_luastring(repos));lua.lua_setglobal(L,to_luastring('REPOS'));
lua.lua_pushjsfunction(L,function(state) {
    const file=to_jsstring(lua.lua_tostring(state,1));
    try {
        const bytes=fs.readFileSync(file);
        if(file.endsWith('.lua')) parse.parse(bytes.toString('utf8'),{luaVersion:'5.1'});
        const status=lauxlib.luaL_loadbuffer(state,bytes,bytes.length,to_luastring('@'+file));
        if(status===lua.LUA_OK) return 1;
        lua.lua_pushnil(state);lua.lua_insert(state,-2);return 2;
    } catch(error) {
        lua.lua_pushnil(state);lua.lua_pushstring(state,to_luastring(error.message));return 2;
    }
});
lua.lua_setglobal(L,to_luastring('loadfile'));
const source='unpack=table.unpack; '+fs.readFileSync(path.join(__dirname,'ecosystem.lua'),'utf8');
if(lauxlib.luaL_dostring(L,to_luastring(source))!==lua.LUA_OK) throw Error(lua.lua_tojsstring(L,-1));