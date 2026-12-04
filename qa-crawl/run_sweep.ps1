param([string]$Mode='layout',[string]$Tag='default',[string]$Extra='',[string]$Device='R5CX433F8BE')
$app='C:\Users\abe\Documents\Websites\Seerah\seerah-mobile\seerah_app'
$out="C:\Users\abe\Documents\Websites\Seerah\qa-crawl\sweep\${Mode}_$Tag"
$log="C:\Users\abe\Documents\Websites\Seerah\qa-crawl\logs\sweep_${Mode}_$Tag.log"
Set-Location $app
adb -s $Device logcat -c
$defs=@("--dart-define=QA_MODE=$Mode","--dart-define=QA_TAG=$Tag","--dart-define=QA_LOCATION=keep")
if ($Extra) { $Extra.Split(' ') | ForEach-Object { $defs += "--dart-define=$_" } }
$p = Start-Process -FilePath 'D:\Flutter\flutter_windows_3.27.1-stable\flutter\bin\flutter.bat' -ArgumentList (@('run','-d',$Device,'--debug','-t','qa_harness/sweep_main.dart') + $defs) -RedirectStandardOutput $log -RedirectStandardError "$log.err" -PassThru -WindowStyle Hidden
$last=''
while ($true) {
  Start-Sleep 20
  $lines = adb -s $Device logcat -d -s flutter:I 2>$null | Select-String 'QA_SWEEP'
  if ($lines) { $cur = ($lines | Select-Object -Last 1).Line; if ($cur -ne $last) { $last=$cur; Write-Output $cur } }
  if ($last -match 'QA_SWEEP_DONE') { break }
  if ($p.HasExited) { Write-Output "flutter exited early: $($p.ExitCode)"; break }
}
New-Item -ItemType Directory -Force $out | Out-Null
adb -s $Device pull "/sdcard/Android/data/com.themuslimman.seerah/files/qa/${Mode}_$Tag/." $out 2>&1 | Select-Object -Last 1
taskkill /F /T /PID $p.Id 2>&1 | Out-Null
Write-Output "SWEEP_SCRIPT_END $out"
