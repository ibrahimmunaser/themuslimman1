import subprocess, re
D = "R5CX433F8BE"
def sh(c):
    return subprocess.run(["adb","-s",D,"shell",c], capture_output=True, text=True, encoding="utf-8", errors="ignore").stdout
sh("uiautomator dump /sdcard/u.xml")
x = sh("cat /sdcard/u.xml")
for m in re.finditer(r'content-desc="([^"]*)"', x):
    t = m.group(1)
    if t.strip():
        print(t.replace("&#10;", " | ")[:120])
