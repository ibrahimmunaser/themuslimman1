$d = 'R5CX433F8BE'
$r = 'C:\Users\abe\Documents\Websites\Seerah\qa-crawl\run_sweep.ps1'
$apk = 'C:\Users\abe\Documents\Websites\Seerah\qa-crawl\restore\themuslimman-1.0.109.apk'
$ErrorActionPreference = 'Continue'

function Reset-Phone {
  adb -s $d shell wm size reset
  adb -s $d shell wm density reset
  adb -s $d shell settings put system font_scale 1.0
  adb -s $d shell svc wifi enable
  adb -s $d shell svc data enable
}

Write-Output "PHONE_CHAIN start $(Get-Date -Format T) size=$(adb -s $d shell wm size) density=$(adb -s $d shell wm density) font=$(adb -s $d shell settings get system font_scale)"
try {
  powershell -ExecutionPolicy Bypass -File $r -Mode layout -Tag phone_native 2>$null | Select-Object -Last 3
  Write-Output "PHONE layout_native done $(Get-Date -Format T)"

  powershell -ExecutionPolicy Bypass -File $r -Mode themes -Tag phone_native 2>$null | Select-Object -Last 3
  Write-Output "PHONE themes done $(Get-Date -Format T)"

  # Remaining language x theme cells: every language on a light theme and on the phone's theme.
  powershell -ExecutionPolicy Bypass -File $r -Mode layout -Tag phone_petal -Extra 'QA_THEMES=petalPink' 2>$null | Select-Object -Last 3
  Write-Output "PHONE petal done $(Get-Date -Format T)"
  powershell -ExecutionPolicy Bypass -File $r -Mode layout -Tag phone_ivory -Extra 'QA_THEMES=ivoryForest' 2>$null | Select-Object -Last 3
  Write-Output "PHONE ivory done $(Get-Date -Format T)"

  # Compact Android, 360dp wide.
  adb -s $d shell wm density 480
  powershell -ExecutionPolicy Bypass -File $r -Mode layout -Tag android360 -Extra 'QA_LANGS=en,ar,de,ur' 2>$null | Select-Object -Last 3
  Write-Output "PHONE android360 done $(Get-Date -Format T)"

  # iPhone SE logical size, about 375 x 667.
  adb -s $d shell wm size 1080x1920
  adb -s $d shell wm density 461
  powershell -ExecutionPolicy Bypass -File $r -Mode layout -Tag iphone_se -Extra 'QA_LANGS=en,ar,de,ur' 2>$null | Select-Object -Last 3
  Write-Output "PHONE iphone_se done $(Get-Date -Format T)"

  # iPhone 16 logical width, about 393dp, on this panel's height.
  adb -s $d shell wm size reset
  adb -s $d shell wm density 440
  powershell -ExecutionPolicy Bypass -File $r -Mode layout -Tag iphone_16 -Extra 'QA_LANGS=en,ar,de,ur' 2>$null | Select-Object -Last 3
  Write-Output "PHONE iphone_16 done $(Get-Date -Format T)"

  # iPhone Pro Max logical width, about 440dp.
  adb -s $d shell wm density 393
  powershell -ExecutionPolicy Bypass -File $r -Mode layout -Tag iphone_promax -Extra 'QA_LANGS=en,ar,de,ur' 2>$null | Select-Object -Last 3
  Write-Output "PHONE iphone_promax done $(Get-Date -Format T)"

  adb -s $d shell wm size reset
  adb -s $d shell wm density reset
  adb -s $d shell settings put system font_scale 1.3
  powershell -ExecutionPolicy Bypass -File $r -Mode layout -Tag largetext -Extra 'QA_LANGS=en,ar,de,ur' 2>$null | Select-Object -Last 3
  Write-Output "PHONE largetext done $(Get-Date -Format T)"

  adb -s $d shell settings put system font_scale 1.0
  powershell -ExecutionPolicy Bypass -File $r -Mode layout -Tag restore_prefs -Extra 'QA_LANGS=en QA_THEMES=petalPink QA_ONLY=salah_home' 2>$null | Select-Object -Last 3
  Write-Output "PHONE prefs restored $(Get-Date -Format T)"
}
finally {
  Reset-Phone
  adb -s $d install -r $apk 2>&1 | Select-Object -Last 2
  Write-Output "PHONE display reset: size=$(adb -s $d shell wm size) density=$(adb -s $d shell wm density) font=$(adb -s $d shell settings get system font_scale)"
  Write-Output "PHONE_CHAIN_ALL_DONE $(Get-Date -Format T)"
}
