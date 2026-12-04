import subprocess, time, os, re
D = "R5CX433F8BE"
def sh(c):
    return subprocess.run(["adb","-s",D,"shell",c], capture_output=True, text=True, encoding="utf-8", errors="ignore").stdout
def ours():
    return "com.themuslimman.seerah" in sh("dumpsys activity activities | grep -E 'topResumedActivity|mResumedActivity'")
if not ours():
    raise SystemExit("not front")
sh("uiautomator dump /sdcard/u.xml")
x = sh("cat /sdcard/u.xml")
for m in re.finditer(r'<node [^>]*>', x):
    n = m.group(0)
    if "Skip" not in n: continue
    a,b,c,e = map(int, re.search(r'bounds="\[(\d+),(\d+)\]\[(\d+),(\d+)\]"', n).groups())
    print("tap", (a+c)//2, (b+e)//2)
    sh("input tap %d %d" % ((a+c)//2, (b+e)//2))
    break
else:
    print("no skip")
