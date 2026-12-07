param([switch]$Firmware)
$ErrorActionPreference='Stop'
Set-Location $PSScriptRoot
& '.\.venv\Scripts\python.exe' -m pytest -q --junitxml=reports/tests.xml
if ($LASTEXITCODE -ne 0) { throw 'Python test suite failed.' }
npm.cmd run build
if ($LASTEXITCODE -ne 0) { throw 'Frontend build failed.' }
npm.cmd test
if ($LASTEXITCODE -ne 0) { throw 'Controller tests failed.' }
if ($Firmware) {
    $env:PLATFORMIO_CORE_DIR=Join-Path $PSScriptRoot '.tools\platformio'
    & '.\.venv\Scripts\python.exe' -m platformio run -d firmware
    if ($LASTEXITCODE -ne 0) { throw 'Firmware compilation failed.' }
}
$godot=Get-ChildItem -LiteralPath '.tools\godot' -Filter '*console.exe' -ErrorAction SilentlyContinue | Select-Object -First 1
if ($godot) {
    & $godot.FullName --headless --path godot-visualization --editor --quit
    if ($LASTEXITCODE -ne 0) { throw 'Godot validation failed.' }
    & $godot.FullName --headless --path godot-visualization --quit-after 120
    if ($LASTEXITCODE -ne 0) { throw 'Godot runtime smoke test failed.' }
}
Write-Output 'Available software checks passed. Physical hardware checks are separate.'
