import re, subprocess, time
DEV = "R5CX433F8BE"
xml = open(r"screens\sizes\_ui.xml", encoding="utf-8", errors="ignore").read()
for node in xml.split("<node ")[1:]:
    desc = re.search(r'content-desc="([^"]*)"', node)
    bounds = re.search(r'bounds="\[(\d+),(\d+)\]\[(\d+),(\d+)\]"', node)
    if not desc or not bounds:
        continue
    if "Settings" in desc.group(1):
        x1, y1, x2, y2 = map(int, bounds.groups())
        x, y = (x1 + x2) // 2, (y1 + y2) // 2
        print("tap", x, y, desc.group(1)[:40])
        subprocess.run(["adb", "-s", DEV, "shell", "input", "tap", str(x), str(y)])
        break
else:
    print("no settings")
time.sleep(0.8)
subprocess.run(["adb", "-s", DEV, "shell", "screencap", "-p", "/sdcard/qa_size.png"])
subprocess.run(["adb", "-s", DEV, "pull", "/sdcard/qa_size.png", r"screens\sizes\land_settings.png"])
