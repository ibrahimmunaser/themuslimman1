import subprocess, time, sys, os, re
D = "R5CX433F8BE"
OUT = r"c:\Users\abe\Documents\Websites\Seerah\qa-crawl\screens\manual"
def sh(c):
    return subprocess.run(["adb", "-s", D, "shell", c], capture_output=True, text=True, encoding="utf-8", errors="ignore").stdout
def ours():
    return "com.themuslimman.seerah" in sh("dumpsys activity activities | grep -E 'topResumedActivity|mResumedActivity'")
def shot(name):
    data = subprocess.run(["adb", "-s", D, "exec-out", "screencap", "-p"], capture_output=True).stdout
    open(os.path.join(OUT, name), "wb").write(data)
def nodes():
    sh("uiautomator dump /sdcard/u.xml")
    x = sh("cat /sdcard/u.xml")
    out = []
    for m in re.finditer(r'<node [^>]*>', x):
        n = m.group(0)
        if "com.themuslimman.seerah" not in n: continue
        t = re.search(r'text="([^"]*)"', n).group(1)
        d = re.search(r'content-desc="([^"]*)"', n).group(1)
        b = re.search(r'bounds="\[(\d+),(\d+)\]\[(\d+),(\d+)\]"', n)
        if not b: continue
        a,c,e,f = map(int, b.groups())
        if t or d:
            out.append((t or d, (a+e)//2, (b and (c+f)//2)))
    return out
def find(labels):
    for text, x, y in nodes():
        if any(l == text or l in text for l in labels):
            return x, y, text
    return None
time.sleep(2)
if not ours():
    sh("am start -n com.themuslimman.seerah/.MainActivity")
    time.sleep(6)
print("front", ours())
for step in range(2):
    hit = find(["Berikutnya", "Next"])
    print("next", hit)
    if not hit or not ours():
        shot("tourbtn_stuck.png"); sys.exit(1)
    sh("input tap %d %d" % (hit[0], hit[1]))
    time.sleep(0.8)
hit = find(["Tonton", "Watch"])
print("watch", hit)
if not hit or not ours():
    shot("tourbtn_nowatch.png"); sys.exit(1)
sh("input tap %d %d" % (hit[0], hit[1]))
time.sleep(2.2)
shot("tourbtn_play.png")
print("shot")
