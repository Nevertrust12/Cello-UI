# Run from this directory to regenerate the standalone Demo.lua bundle.
$ErrorActionPreference = 'Stop'
$library = Get-Content -LiteralPath (Join-Path $PSScriptRoot 'Cello.lua') -Raw
$example = Get-Content -LiteralPath (Join-Path $PSScriptRoot 'Example.client.lua') -Raw
$requireLine = 'local Cello = require(game:GetService("ReplicatedStorage"):WaitForChild("Cello"))'
if (-not $example.Contains($requireLine)) { throw 'Expected library require line not found.' }
$bundled = $example.Replace($requireLine, "local Cello = (function()`n" + $library + "`nend)()")
$bundled = '-- Cello UI: standalone library and showcase bundle.' + "`n" + (($bundled -split "`r?`n" | Select-Object -Skip 2) -join "`n")
Set-Content -LiteralPath (Join-Path $PSScriptRoot 'Demo.lua') -Value $bundled -Encoding utf8
$remote = $example.Replace($requireLine, 'local Cello = loadstring(game:HttpGet("https://raw.githubusercontent.com/Nevertrust12/Cello-UI/main/Cello.lua"))()')
$remote = '-- Cello UI: remote library example.' + "`n" + (($remote -split "`r?`n" | Select-Object -Skip 2) -join "`n")
Set-Content -LiteralPath (Join-Path $PSScriptRoot 'Example.lua') -Value $remote -Encoding utf8
Write-Output 'Built Demo.lua and Example.lua.'
$previewPath = Join-Path $PSScriptRoot 'UIOnly.client.lua'
if (Test-Path -LiteralPath $previewPath) {
    $preview = Get-Content -LiteralPath $previewPath -Raw
    if (-not $preview.Contains($requireLine)) { throw 'Expected preview library require line not found.' }
    $standalone = $preview.Replace($requireLine, "local Cello = (function()`n" + $library + "`nend)()")
    $standalone = '-- Cello UI-only showcase: standalone bundle.' + "`n" + (($standalone -split "`r?`n" | Select-Object -Skip 2) -join "`n")
    Set-Content -LiteralPath (Join-Path $PSScriptRoot 'UIOnly.lua') -Value $standalone -Encoding utf8
    $remotePreview = $preview.Replace($requireLine, 'local Cello = loadstring(game:HttpGet("https://raw.githubusercontent.com/Nevertrust12/Cello-UI/main/Cello.lua"))()')
    $remotePreview = '-- Cello UI-only showcase: remote library example.' + "`n" + (($remotePreview -split "`r?`n" | Select-Object -Skip 2) -join "`n")
    Set-Content -LiteralPath (Join-Path $PSScriptRoot 'UIOnlyExample.lua') -Value $remotePreview -Encoding utf8
    Write-Output 'Built UIOnly.lua and UIOnlyExample.lua.'
}
