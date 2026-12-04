import subprocess, re
D = "R5CX433F8BE"
def sh(c):
    return subprocess.run(["adb","-s",D,"shell",c], capture_output=True, text=True, encoding="utf-8", errors="ignore").stdout
sh("uiautomator dump /sdcard/u.xml")
x = sh("cat /sdcard/u.xml")
print("skip count", x.lower().count("skip"))
print("len", len(x))
# clickable nodes with top < 500
for m in re.finditer(r'<node [^>]*>', x):
    n = m.group(0)
    if 'clickable="true"' not in n: continue
    b = re.search(r'bounds="\[(\d+),(\d+)\]\[(\d+),(\d+)\]"', n)
    if not b: continue
    a,c,e,f = map(int, b.groups())
    if c < 500:
        d = re.search(r'content-desc="([^"]*)"', n).group(1)[:60]
        t = re.search(r'text="([^"]*)"', n).group(1)[:40]
        print(c, f, t or d)
