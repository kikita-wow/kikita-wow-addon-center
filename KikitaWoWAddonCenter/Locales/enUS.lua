local _,ns=...
ns.L=ns.L or KikitaLocale.New()
ns.L.Add("enUS",{
    ["window.title"]="Kikita Addons",
    ["list.empty"]="No other Kikita addons are loaded.",
    ["list.choose"]="Choose an addon to open its settings.",
    ["open.failed"]="couldn't open settings: %s",
    ["button.export"]="Export",
    ["button.import"]="Import",
    ["command.help"]="/kikita: all settings; /kikita voice-input, inventory, who-filter: one addon.",
    ["panel.note"]="Settings hub: /kikita addons",
    ["panel.open"]="Open settings",
},function(n) return n==1 and 1 or 2 end)
