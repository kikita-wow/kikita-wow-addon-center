# Kikita WoW Addon Center

## Обязательно прочитать

Перед анализом и изменениями получить и полностью прочитать актуальный [основной контракт](https://github.com/kikita-wow/.github/blob/main/AGENTS.md) и соблюдать его. Локальная копия — `../.github/AGENTS.md`. Если актуальный контракт недоступен, явно сообщить об этом и не продолжать зависимую разработку на предположениях.

Темы: [настройки и экспорт](../.github/docs/registration-and-export.md), [интерфейс и языки](../.github/docs/ui.md), [выпуск](../.github/docs/release.md).

## Что это

Лёгкий центр настроек аддонов Kikita WoW (`/kikita`), ID `addon-center`. Не место хранения настроек других аддонов.

## Где что лежит

- `KikitaWoWAddonCenter/Core.lua` — окно и список.
- `KikitaWoWAddonCenter/Lib` — копии из `.github/shared`, `Locales` — тексты.
- `tests/`, `tools/check.py`, `tools/package.py`.

## Особенности

- Собственных SavedVariables для чужих данных быть не должно. Свои — только вид окна (`KikitaWoWAddonCenterView`).
- Список строится по зарегистрированным загруженным модулям. Отсутствие любого другого аддона допустимо.
- Открытие, экспорт и подготовка импорта вызываются через контракт модулей. Не собирать UI чужих настроек из JSON.
- Импорт сначала проверяет весь набор, затем применяет с откатом при ошибке. Схемы версионируются. Перезагрузка не должна прерывать частично выполненный импорт.
- Совместимость с существующим Voice 0.2.1 реализуется адаптером, чтобы его программа могла обновлять свои Lua-файлы независимо от центра.
- Описания аддонов в списке переводит сам аддон.
- Языки: ruRU и enUS (запасной), строки в `Locales`, общие — в `Lib/Locale*.lua`, механизм и правила как в Who Filter. Вне файлов языков кириллицы в коде нет.

## Проверка

Из папки `repos` (рядом нужны `kikita-wow-inventory` и `kikita-wow-who-filter`):

```
uv run --no-project --with lupa python kikita-wow-addon-center/tools/check.py kikita-wow-addon-center/KikitaWoWAddonCenter --test kikita-wow-addon-center/tests/ecosystem.lua --test kikita-wow-addon-center/tests/locale.lua
cd kikita-wow-addon-center && python tools/package.py KikitaWoWAddonCenter KikitaWoWAddonCenter ../../dist/kikita-wow-addon-center.zip
```
