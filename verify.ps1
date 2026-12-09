param([Parameter(Mandatory = $true)][string]$LuauDirectory)
$ErrorActionPreference = 'Stop'
$runtime = Join-Path $LuauDirectory 'luau.exe'
$compiler = Join-Path $LuauDirectory 'luau-compile.exe'
foreach ($file in @('Cello.lua', 'Example.client.lua', 'Example.lua', 'CustomMenu.lua', 'Demo.lua', 'Loader.lua',
    'UIOnly.client.lua', 'UIOnly.lua', 'UIOnlyExample.lua')) {
    & $compiler (Join-Path $PSScriptRoot $file) --null
    if ($LASTEXITCODE -ne 0) { throw "Compilation failed: $file" }
}
$harness = Get-Content -LiteralPath (Join-Path $PSScriptRoot 'TestHarness.luau') -Raw
$library = Get-Content -LiteralPath (Join-Path $PSScriptRoot 'Cello.lua') -Raw
$testSource = $harness.Replace('-- CELLO_LIBRARY_INSERTION_POINT', $library)
$testPath = Join-Path ([System.IO.Path]::GetTempPath()) ('cello-tests-' + [guid]::NewGuid().ToString('N') + '.luau')
try {
    Set-Content -LiteralPath $testPath -Value $testSource -Encoding utf8
    & $runtime $testPath
    if ($LASTEXITCODE -ne 0) { throw 'Cello behavior checks failed.' }
} finally {
    Remove-Item -LiteralPath $testPath -ErrorAction SilentlyContinue
}
$marker = '-- CELLO_LIBRARY_INSERTION_POINT'
$prefix = $harness.Substring(0, $harness.IndexOf($marker)).Replace('local Cello = (function()', 'local PreviewWindow = (function()')
$preview = Get-Content -LiteralPath (Join-Path $PSScriptRoot 'UIOnly.lua') -Raw
$assertions = Get-Content -LiteralPath (Join-Path $PSScriptRoot 'PreviewAssertions.luau') -Raw
$previewTest = $prefix + "`n" + $preview + "`nend)()`n" + $assertions
$previewTestPath = Join-Path ([System.IO.Path]::GetTempPath()) ('cello-preview-' + [guid]::NewGuid().ToString('N') + '.luau')
try {
    Set-Content -LiteralPath $previewTestPath -Value $previewTest -Encoding utf8
    & $runtime $previewTestPath
    if ($LASTEXITCODE -ne 0) { throw 'Cello preview integration checks failed.' }
} finally {
    Remove-Item -LiteralPath $previewTestPath -ErrorAction SilentlyContinue
}
