import subprocess, time, os, re
D = "R5CX433F8BE"
OUT = r"c:\Users\abe\Documents\Websites\Seerah\qa-crawl\screens\manual"
def sh(c):
    return subprocess.run(["adb", "-s", D, "shell", c], capture_output=True, text=True, encoding="utf-8", errors="ignore").stdout
def ours():
    return "com.themuslimman.seerah" in sh("dumpsys activity activities | grep -E 'topResumedActivity|mResumedActivity'")
sh("uiautomator dump /sdcard/u.xml")
x = sh("cat /sdcard/u.xml")
for m in re.finditer(r'<node [^>]*>', x):
    n = m.group(0)
    d = re.search(r'content-desc="([^"]*)"', n).group(1)
    t = re.search(r'text="([^"]*)"', n).group(1)
    label = t or d
    if label in ("Tonton", "Watch") and 'clickable="true"' in n:
        a,b,c,e = map(int, re.search(r'bounds="\[(\d+),(\d+)\]\[(\d+),(\d+)\]"', n).groups())
        print("tap", (a+c)//2, (b+e)//2, label)
        if not ours():
            raise SystemExit("not front")
        sh("input tap %d %d" % ((a+c)//2, (b+e)//2))
        break
else:
    raise SystemExit("button missing")
time.sleep(2.5)
data = subprocess.run(["adb","-s",D,"exec-out","screencap","-p"], capture_output=True).stdout
open(os.path.join(OUT, "tourbtn_play.png"), "wb").write(data)
print("bytes", len(data))
