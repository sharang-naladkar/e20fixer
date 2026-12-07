param([switch]$Lan,[switch]$NoBrowser,[switch]$NoGodot,[switch]$NoTunerStudio)
& "$PSScriptRoot\scripts\start-bench.ps1" -RusEFI -Lan:$Lan -NoBrowser:$NoBrowser -NoGodot:$NoGodot -TunerStudio:(!$NoTunerStudio)
