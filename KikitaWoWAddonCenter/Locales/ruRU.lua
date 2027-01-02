local _,ns=...
ns.L=ns.L or KikitaLocale.New()
ns.L.Add("ruRU",{
    ["window.title"]="Аддоны Kikita",
    ["list.empty"]="Другие аддоны Kikita не загружены.",
    ["list.choose"]="Выберите аддон, чтобы открыть его настройки.",
    ["open.failed"]="не удалось открыть настройки: %s",
    ["button.export"]="Экспорт",
    ["button.import"]="Импорт",
    ["command.help"]="/kikita — все настройки; /kikita voice-input, inventory, who-filter — отдельный аддон.",
    ["panel.note"]="Общий центр настроек: /kikita addons",
    ["panel.open"]="Открыть настройки",
},function(n)
    if n%10==1 and n%100~=11 then return 1 end
    if n%10>=2 and n%10<=4 and (n%100<12 or n%100>14) then return 2 end
    return 3
end)
