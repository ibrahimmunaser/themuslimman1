"""Add one of the app's widgets from the Samsung widget picker.

Usage: python hw_add.py "Next prayer"
Start with the picker open on The Muslim Man's widget list.
"""
import re, subprocess, sys, time

DEV = "R5CX433F8BE"


def adb(*a):
    return subprocess.run(["adb", "-s", DEV, *a], capture_output=True, text=True, encoding="utf-8", errors="ignore").stdout


def dump():
    adb("shell", "uiautomator", "dump", "/sdcard/hw_ui.xml")
    return adb("shell", "cat", "/sdcard/hw_ui.xml")


def find(label):
    xml = dump()
    for node in xml.split("<node ")[1:]:
        text = re.search(r'text="([^"]*)"', node)
        b = re.search(r'bounds="\[(\d+),(\d+)\]\[(\d+),(\d+)\]"', node)
        if text and b and text.group(1) == label:
            return tuple(map(int, b.groups()))
    return None


label = sys.argv[1]
for _ in range(8):
    b = find(label)
    if b and b[1] > 300 and b[3] < 2000:
        break
    adb("shell", "input", "swipe", "540", "1700", "540", "900", "300")
    time.sleep(0.8)
else:
    print("not found", label)
    sys.exit(1)

x = (b[0] + b[2]) // 2
y = b[1] - 250
adb("shell", "input", "tap", str(x), str(y))
time.sleep(1.2)
adb("shell", "input", "tap", str(x), str(y + 80))
time.sleep(3)
print("added", label, b)

