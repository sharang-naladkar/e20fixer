param([switch]$Lan,[switch]$NoBrowser,[switch]$NoGodot)
& (Join-Path $PSScriptRoot 'scripts\start-bench.ps1') -RusEFI -Lan:$Lan -NoBrowser:$NoBrowser -NoGodot:$NoGodot
