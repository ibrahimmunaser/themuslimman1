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
def find(labels):
    sh("uiautomator dump /sdcard/u.xml")
    x = sh("cat /sdcard/u.xml")
    for m in re.finditer(r'<node [^>]*>', x):
        n = m.group(0)
        t = re.search(r'text="([^"]*)"', n).group(1) + "|" + re.search(r'content-desc="([^"]*)"', n).group(1)
        if any(l in t for l in labels) and "com.themuslimman.seerah" in n:
            a, b, c, d = map(int, re.search(r'bounds="\[(\d+),(\d+)\]\[(\d+),(\d+)\]"', n).groups())
            return (a + c) // 2, (b + d) // 2
    return None
sh("am force-stop com.themuslimman.seerah")
sh("am start -n com.themuslimman.seerah/.MainActivity")
time.sleep(7)
if not ours(): print("not in front"); sys.exit(1)
pt = find(["Berikutnya", "Next"])
print("next at", pt)
if not pt: shot("upd_none.png"); sys.exit(1)
if not ours(): sys.exit(1)
sh("input tap %d %d" % pt)
for i, d in enumerate([0.4, 0.5, 0.8, 1.6]):
    time.sleep(d); shot("upd_%d.png" % i)
