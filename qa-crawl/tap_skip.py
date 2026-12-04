import subprocess, time, os, re, sys
D = "R5CX433F8BE"
OUT = r"c:\Users\abe\Documents\Websites\Seerah\qa-crawl\screens\manual"
def sh(c):
    return subprocess.run(["adb","-s",D,"shell",c], capture_output=True, text=True, encoding="utf-8", errors="ignore").stdout
def ours():
    return "com.themuslimman.seerah" in sh("dumpsys activity activities | grep -E 'topResumedActivity|mResumedActivity'")
sh("uiautomator dump /sdcard/u.xml")
x = sh("cat /sdcard/u.xml")
hit = None
for m in re.finditer(r'<node [^>]*>', x):
    n = m.group(0)
    if "Skip" not in n: continue
    b = re.search(r'bounds="\[(\d+),(\d+)\]\[(\d+),(\d+)\]"', n)
    if not b: continue
    a,c,e,f = map(int, b.groups())
    print("node", a, c, e, f, 'click', 'clickable="true"' in n)
    if hit is None:
        hit = ((a+e)//2, (c+f)//2)
if hit is None or not ours():
    sys.exit("no")
print("tap", hit)
sh("input tap %d %d" % hit)
time.sleep(1.4)
data = subprocess.run(["adb","-s",D,"exec-out","screencap","-p"], capture_output=True).stdout
open(os.path.join(OUT, "clock_skip.png"), "wb").write(data)
print("bytes", len(data))
