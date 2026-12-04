import subprocess, os
D = "R5CX433F8BE"
OUT = r"c:\Users\abe\Documents\Websites\Seerah\qa-crawl\screens\manual"
def sh(c):
    return subprocess.run(["adb","-s",D,"shell",c], capture_output=True, text=True, encoding="utf-8", errors="ignore").stdout
front = "com.themuslimman.seerah" in sh("dumpsys activity activities | grep -E 'topResumedActivity|mResumedActivity'")
print("front", front)
sh("uiautomator dump /sdcard/u.xml")
x = sh("cat /sdcard/u.xml")
print("skip", x.count("Skip"), "len", len(x))
i = x.find("Skip")
print(x[max(0,i-180):i+80] if i>=0 else x[:400])
data = subprocess.run(["adb","-s",D,"exec-out","screencap","-p"], capture_output=True).stdout
open(os.path.join(OUT, "clock_now.png"), "wb").write(data)
