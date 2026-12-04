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
            return (a+c)//2, (b+e)//2, label.split("\n")[0]
    return None
if not ours():
    sys.exit("not front")
tab = find(lambda s: s.startswith("Account"))
print("tab", tab)
sh("input tap %d %d" % (tab[0], tab[1]))
time.sleep(1.0)
tile = find(lambda s: "App tour" in s)
print("tile", tile)
if not tile or not ours():
    sys.exit("no tile")
sh("input tap %d %d" % (tile[0], tile[1]))
time.sleep(9)
shot("clock_mid.png")
skip = find(lambda s: "Skip" in s)
print("skip", skip)
if not skip or not ours():
    sys.exit("no skip")
sh("input tap %d %d" % (skip[0], skip[1]))
time.sleep(1.4)
shot("clock_mid_skip.png")
print("done")
