import re, subprocess, sys

dev = "R5CX433F8BE"
subprocess.run(
    ["adb", "-s", dev, "shell", "uiautomator", "dump", "/sdcard/qa_ui.xml"],
    capture_output=True,
)
local = r"C:\Users\abe\Documents\Websites\Seerah\qa-crawl\screens\manual\land.xml"
subprocess.run(["adb", "-s", dev, "pull", "/sdcard/qa_ui.xml", local], capture_output=True)
xml = open(local, encoding="utf-8", errors="ignore").read()
seen = set()
for node in xml.split("<node ")[1:]:
    desc = re.search(r'content-desc="([^"]*)"', node)
    text = re.search(r'text="([^"]*)"', node)
    bounds = re.search(r'bounds="\[(\d+),(\d+)\]\[(\d+),(\d+)\]"', node)
    label = (desc.group(1) if desc else "") or (text.group(1) if text else "")
    if not label or not bounds or label in seen:
        continue
    seen.add(label)
    x1, y1, x2, y2 = map(int, bounds.groups())
    print(f"{(x1 + x2) // 2:5},{(y1 + y2) // 2:5}  {label[:100]}")
