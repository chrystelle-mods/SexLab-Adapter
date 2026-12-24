# Run after compiling into the mod folder: copies every .psc to the mod folder and data/, and every .pex to data/.
$ErrorActionPreference = "Stop"
$repo = Split-Path $PSScriptRoot
$mod = "C:\Steam\steamapps\common\Skyrim Special Edition\ModOrganizer Data\mods\SexLab Adapter"
$sources = Get-ChildItem "$repo\build\facade\*.psc", "$repo\scripts\*.psc"

$missing = $sources | Where-Object { -not (Test-Path "$mod\Scripts\$($_.BaseName).pex") }
if ($missing) { throw "Not compiled: $($missing.BaseName -join ', ')" }

foreach ($dir in "$repo\data\Scripts", "$repo\data\Source\Scripts", "$mod\Source\Scripts") {
    New-Item -ItemType Directory -Force $dir | Out-Null
}
foreach ($source in $sources) {
    Copy-Item $source.FullName "$mod\Source\Scripts"
    Copy-Item $source.FullName "$repo\data\Source\Scripts"
    Copy-Item "$mod\Scripts\$($source.BaseName).pex" "$repo\data\Scripts"
}
Write-Host "$($sources.Count) scripts copied"
