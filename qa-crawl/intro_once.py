import subprocess, time, os
D = "R5CX433F8BE"
OUT = r"c:\Users\abe\Documents\Websites\Seerah\qa-crawl\screens\manual"
time.sleep(5)
front = subprocess.run(["adb","-s",D,"shell","dumpsys activity activities | grep -E 'topResumedActivity|mResumedActivity'"], capture_output=True, text=True, encoding="utf-8", errors="ignore").stdout
print("front", "com.themuslimman.seerah" in front)
data = subprocess.run(["adb","-s",D,"exec-out","screencap","-p"], capture_output=True).stdout
open(os.path.join(OUT, "intro_once.png"), "wb").write(data)
print("bytes", len(data))
