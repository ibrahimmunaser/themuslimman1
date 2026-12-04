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
    if "com.themuslimman.seerah" not in n: continue
    t = re.search(r'text="([^"]*)"', n).group(1)
    if t in ("Tonton", "Watch", "Lewati", "Skip"):
        b = re.search(r'bounds="\[(\d+),(\d+)\]\[(\d+),(\d+)\]"', n)
        print(repr(t), b.group(0) if b else None)
if not ours():
    raise SystemExit("not front")
# tap the gold Watch button. bounds printed above; fall back to the lower Tonton.
