param([Parameter(Mandatory = $true)][string]$LuauDirectory)
$ErrorActionPreference = 'Stop'
$runtime = Join-Path $LuauDirectory 'luau.exe'
$compiler = Join-Path $LuauDirectory 'luau-compile.exe'
foreach ($file in @('Cello.lua', 'Example.client.lua', 'Example.lua', 'CustomMenu.lua', 'Demo.lua', 'Loader.lua')) {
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
