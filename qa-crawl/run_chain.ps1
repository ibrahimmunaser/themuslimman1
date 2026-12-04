$r='C:\Users\abe\Documents\Websites\Seerah\qa-crawl\run_sweep.ps1'
$ErrorActionPreference='Continue'
Write-Output "CHAIN start $(Get-Date -Format T)"
powershell -ExecutionPolicy Bypass -File $r -Mode layout -Tag default 2>$null | Select-Object -Last 2
Write-Output "CHAIN layout_default done $(Get-Date -Format T)"
powershell -ExecutionPolicy Bypass -File $r -Mode themes -Tag default 2>$null | Select-Object -Last 2
Write-Output "CHAIN themes_default done $(Get-Date -Format T)"
adb -s emulator-5554 shell wm size 640x1136
adb -s emulator-5554 shell wm density 320
powershell -ExecutionPolicy Bypass -File $r -Mode layout -Tag small 2>$null | Select-Object -Last 2
adb -s emulator-5554 shell wm size reset
adb -s emulator-5554 shell wm density reset
Write-Output "CHAIN layout_small done $(Get-Date -Format T)"
adb -s emulator-5554 shell settings put system font_scale 1.3
powershell -ExecutionPolicy Bypass -File $r -Mode layout -Tag largetext 2>$null | Select-Object -Last 2
adb -s emulator-5554 shell settings put system font_scale 1.0
Write-Output "CHAIN layout_largetext done $(Get-Date -Format T)"
powershell -ExecutionPolicy Bypass -File $r -Mode full -Tag default 2>$null | Select-Object -Last 2
Write-Output "CHAIN full_default done $(Get-Date -Format T)"
Write-Output "CHAIN_ALL_DONE"
