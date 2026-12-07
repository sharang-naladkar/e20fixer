param([switch]$Firmware)
$ErrorActionPreference='Stop'
Set-Location $PSScriptRoot
if (-not (Get-Command python -ErrorAction SilentlyContinue)) { throw 'Install Python 3.11+ and add it to PATH.' }
if (-not (Get-Command npm.cmd -ErrorAction SilentlyContinue)) { throw 'Install Node.js 20+ and add it to PATH.' }
if (-not (Test-Path '.venv\Scripts\python.exe')) { python -m venv .venv }
& '.\.venv\Scripts\python.exe' -m pip install -r requirements.lock.txt
if ($LASTEXITCODE -ne 0) { throw 'Python dependency installation failed.' }
npm.cmd ci --no-audit --no-fund
if ($LASTEXITCODE -ne 0) { throw 'Frontend dependency installation failed.' }
npm.cmd run build
if ($LASTEXITCODE -ne 0) { throw 'Workstation build failed.' }
& '.\.venv\Scripts\python.exe' -c 'from e20.model import CONFIG, Vehicle; Vehicle().step(); print("Configuration valid")'
if ($LASTEXITCODE -ne 0) { throw 'Invalid bench configuration.' }
if ($Firmware) {
    & '.\.venv\Scripts\python.exe' -m pip install platformio==6.2.0
    $env:PLATFORMIO_CORE_DIR=Join-Path $PSScriptRoot '.tools\platformio'
    & '.\.venv\Scripts\python.exe' -m platformio run -d firmware
    if ($LASTEXITCODE -ne 0) { throw 'Firmware compilation failed.' }
}
$godot=Get-ChildItem -LiteralPath '.tools\godot' -Filter '*console.exe' -ErrorAction SilentlyContinue | Select-Object -First 1
if (-not $godot -and -not (Get-Command godot -ErrorAction SilentlyContinue)) { Write-Warning 'Godot not found. Install Godot 4 or use the integrated browser 3D view. See docs/INSTALLATION.md.' }
Write-Output 'Setup complete. Run .\start-virtual.ps1'
