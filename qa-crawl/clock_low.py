import subprocess, time, os, re, sys
D = "R5CX433F8BE"
OUT = r"c:\Users\abe\Documents\Websites\Seerah\qa-crawl\screens\manual"
def sh(c):
    return subprocess.run(["adb","-s",D,"shell",c], capture_output=True, text=True, encoding="utf-8", errors="ignore").stdout
def ours():
    return "com.themuslimman.seerah" in sh("dumpsys activity activities | grep -E 'topResumedActivity|mResumedActivity'")
def shot(name):
    data = subprocess.run(["adb","-s",D,"exec-out","screencap","-p"], capture_output=True).stdout
    open(os.path.join(OUT, name), "wb").write(data)
def find(pred):
    sh("uiautomator dump /sdcard/u.xml")
    x = sh("cat /sdcard/u.xml")
    for m in re.finditer(r'<node [^>]*>', x):
        n = m.group(0)
        if "com.themuslimman.seerah" not in n: continue
        d = re.search(r'content-desc="([^"]*)"', n).group(1).replace("&#10;", "\n")
        t = re.search(r'text="([^"]*)"', n).group(1)
        label = t or d
        if pred(label):
            a,b,c,e = map(int, re.search(r'bounds="\[(\d+),(\d+)\]\[(\d+),(\d+)\]"', n).groups())
            return (a+c)//2, (b+e)//2
    return None
if not ours():
    sh("am start -n com.themuslimman.seerah/.MainActivity")
    time.sleep(5)
tab = find(lambda s: s.startswith("Account"))
print("tab", tab)
if not tab or not ours():
    sys.exit(1)
sh("input tap %d %d" % tab)
time.sleep(0.8)
tile = find(lambda s: "App tour" in s)
print("tile", tile)
if not tile or not ours():
    sys.exit(1)
sh("input tap %d %d" % tile)
time.sleep(6.4)
shot("clock_low.png")
hit = None
for _ in range(4):
    hit = find(lambda s: "Skip" in s)
    if hit: break
    time.sleep(0.4)
print("skip", hit)
if hit and ours():
    sh("input tap %d %d" % hit)
    time.sleep(1.2)
    shot("clock_low_skip.png")
