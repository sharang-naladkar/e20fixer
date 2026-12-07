param([switch]$NoBrowser,[switch]$NoGodot)
& "$PSScriptRoot\scripts\start-bench.ps1" -Physical -NoBrowser:$NoBrowser -NoGodot:$NoGodot
