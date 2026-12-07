# Elden Vins Nightreign с Seamless Co-op

Launcher 0.4.5 добавляет пункт **Elden Vins 1.5.2 (локальный импорт)**
в списке профилей Nightreign. У него отдельные настройки источника, установки
и пути к игре. Импорт использует отдельное сохранение NR0000.vin и включает
Seamless Co-op через ME3. Исходный профиль Elden Vins использует отдельный
сервер. Для Seamless не загружаются его серверный редиректор и другие DLL.

Скачайте архивы у авторов. После распаковки запустите PowerShell:

    powershell -NoProfile -ExecutionPolicy Bypass -File .\tools\Import-EldenVins.ps1 -Vins "C:\Mods\EldenVins" -Seamless "C:\Mods\SeamlessCoop"

Папка Elden Vins должна уже содержать русский перевод в mod/msg/rusru.
Импорт создаёт локальный источник, который подхватывает лаунчер. Выберите
Elden Vins в Nightreign и нажмите «Установить». В существующие профили
импорт не пишет. Версия 1.03.4 в описании Elden Vins относится к регуляции
игры. Версия исполняемого файла проверяется отдельно. Для совместной игры
на всех ПК используйте одинаковые версии Elden Vins, Seamless Co-op и игры.

- [Elden Vins и авторский профиль Seamless](https://www.nexusmods.com/eldenringnightreign/mods/287?tab=files)
- [Русский перевод](https://www.nexusmods.com/eldenringnightreign/mods/949)
- [Seamless Co-op](https://www.nexusmods.com/eldenringnightreign/mods/3)
