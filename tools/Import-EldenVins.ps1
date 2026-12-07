[CmdletBinding()]
param(
    [Parameter(Mandatory)][string]$Vins,
    [Parameter(Mandatory)][string]$Seamless,
    [string]$Source,
    [string]$Install
)
$ErrorActionPreference = 'Stop'
if (!$Source) { $Source = Join-Path ([Environment]::GetFolderPath('ApplicationData')) 'CelestiX Launcher/sources/elden-vins' }
$Vins = (Resolve-Path -LiteralPath $Vins).Path
$Seamless = (Resolve-Path -LiteralPath $Seamless).Path
if (!(Test-Path "$Vins/mod/regulation.bin") -and (Test-Path "$Vins/ELDEN VINS NIGHTREIGN/mod/regulation.bin")) {
    $Vins = Join-Path $Vins 'ELDEN VINS NIGHTREIGN'
}
if (!(Test-Path "$Seamless/nrsc.dll") -and (Test-Path "$Seamless/SeamlessCoop/nrsc.dll")) {
    $Seamless = Join-Path $Seamless 'SeamlessCoop'
}
foreach ($file in @("$Vins/mod/regulation.bin","$Vins/mod/msg/rusru/item_dlc01.msgbnd.dcx",
                   "$Vins/mod/msg/rusru/menu_dlc01.msgbnd.dcx","$Seamless/nrsc.dll","$Seamless/nrsc_settings.ini")) {
    if (!(Test-Path -LiteralPath $file -PathType Leaf)) { throw "Missing input: $file" }
}
$Source = [IO.Path]::GetFullPath($Source)
if (Test-Path -LiteralPath $Source) { throw 'Choose a new source folder.' }
if ($Install) {
    $Install = [IO.Path]::GetFullPath($Install)
    if ($Install -eq $Source -or (Test-Path -LiteralPath $Install)) { throw 'Choose a new, separate install folder.' }
}
$folder = New-Item -ItemType Directory -Path "$Source/files/dll/SeamlessCoop" -Force
$assets = Join-Path $Source 'files'
robocopy.exe "$Vins/mod" "$assets/mod" /E /XJ /R:1 /W:1 /NFL /NDL /NJH /NJS /NP /XD "$Vins/mod/dll" /XF '*.exe' '*.dll' '*.bat' '*.cmd' '*.ps1' '*.ini' '*.log' '*.bak' '*.co2' '*.sl2'
if ($LASTEXITCODE -ge 8) { throw "Elden Vins copy failed ($LASTEXITCODE)." }
Copy-Item -LiteralPath "$Seamless/nrsc.dll" -Destination $folder.FullName
if (Test-Path "$Seamless/locale") { Copy-Item -LiteralPath "$Seamless/locale" -Destination $folder.FullName -Recurse }
$ini = [IO.File]::ReadAllText("$Seamless/nrsc_settings.ini")
if ([regex]::Matches($ini,'(?im)^\s*save_file_extension\s*=[^\r\n]*').Count -ne 1) { throw 'Unknown Seamless save configuration.' }
$ini = [regex]::Replace($ini,'(?im)^\s*save_file_extension\s*=[^\r\n]*','save_file_extension = vin')
$ini = [regex]::Replace($ini,'(?im)^(\s*[a-z_]*password\s*=)[^\r\n]*','$1')
[IO.File]::WriteAllText("$($folder.FullName)/nrsc_settings.ini",$ini,[Text.UTF8Encoding]::new($false))
function Get-Sha256([string]$path) {
    $sha = [Security.Cryptography.SHA256]::Create()
    $file = [IO.File]::OpenRead($path)
    try { [BitConverter]::ToString($sha.ComputeHash($file)).Replace('-','').ToLowerInvariant() }
    finally { $file.Dispose(); $sha.Dispose() }
}
$records = @(Get-ChildItem -LiteralPath $assets -Recurse -File | Sort-Object FullName | ForEach-Object {
    @{path=$_.FullName.Substring($assets.Length+1).Replace('\','/'); size=$_.Length; sha256=(Get-Sha256 $_.FullName)}
})
$manifest = @{
    name='Elden Vins Nightreign 1.5.2 (RU + Seamless Co-op)'
    game='ELDEN RING NIGHTREIGN'; version='1.5.2.1'; savefile='NR0000.vin'
    notes=@('Local import. Elden Vins 1.5.2 targets regulation 1.03.4. Use a Seamless Co-op release matching the Nightreign executable.')
    packages=@(@{id='elden-vins';path='mod'})
    natives=@(@{path='dll/SeamlessCoop/nrsc.dll';early=$true})
    optional=@(); files=$records
} | ConvertTo-Json -Depth 7
$utf8 = [Text.UTF8Encoding]::new($false)
[IO.File]::WriteAllText("$Source/manifest.json",$manifest,$utf8)
if ($Install) {
    robocopy.exe $assets $Install /E /XJ /R:1 /W:1 /NFL /NDL /NJH /NJS /NP
    if ($LASTEXITCODE -ge 8) { throw "Install copy failed ($LASTEXITCODE)." }
    $state = [ordered]@{}
    foreach ($entry in $records) {
        $path = Join-Path $Install $entry.path
        if ((Get-Sha256 $path) -ne $entry.sha256) { throw "Installed hash mismatch: $($entry.path)" }
        $state[$entry.path] = @($entry.size,$entry.sha256)
    }
    New-Item -ItemType Directory -Path "$Install/.celestix" -Force | Out-Null
    [IO.File]::WriteAllText("$Install/.celestix/manifest.json",$manifest,$utf8)
    [IO.File]::WriteAllText("$Install/.celestix/state.json",(@{version='1.5.2.1';files=$state}|ConvertTo-Json -Depth 4 -Compress),$utf8)
    "Installed: $Install"
}
"Source: $Source ($($records.Count) files)"
