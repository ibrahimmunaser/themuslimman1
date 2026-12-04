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
    print(name, len(data))
def find(pred):
    sh("uiautomator dump /sdcard/u.xml")
    x = sh("cat /sdcard/u.xml")
    for m in re.finditer(r'<node [^>]*>', x):
        n = m.group(0)
        if "com.themuslimman.seerah" not in n: continue
        d = re.search(r'content-desc="([^"]*)"', n).group(1).replace("&#10;", "\n")
        t = re.search(r'text="([^"]*)"', n).group(1)
        label = t or d
        if pred(label) and 'clickable="true"' in n:
            a,b,c,e = map(int, re.search(r'bounds="\[(\d+),(\d+)\]\[(\d+),(\d+)\]"', n).groups())
            return label.split("\n")[0], (a+c)//2, (b+e)//2
    return None
if not ours():
    sys.exit("not front")
hit = find(lambda s: s.startswith("Account"))
print("tab", hit)
if not hit: sys.exit(1)
sh("input tap %d %d" % (hit[1], hit[2]))
time.sleep(1.2)
hit = find(lambda s: s.startswith("App tour"))
print("tile", hit)
if not hit or not ours():
    shot("clock_notile.png"); sys.exit(1)
sh("input tap %d %d" % (hit[1], hit[2]))
time.sleep(2.2)
shot("clock_tour.png")
