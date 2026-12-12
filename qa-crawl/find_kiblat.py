import subprocess

serial = "R5CX433F8BE"
subprocess.run(
    ["adb", "-s", serial, "shell", "uiautomator", "dump", "/sdcard/uidump.xml"],
    check=False,
)
xml = subprocess.run(
    ["adb", "-s", serial, "exec-out", "cat", "/sdcard/uidump.xml"],
    capture_output=True,
).stdout.decode("utf-8", "replace")
open(r"c:\Users\abe\Documents\Websites\Seerah\qa-crawl\uidump.xml", "w", encoding="utf-8").write(xml)
# Print nodes that mention Kiblat or Hari ini, with bounds.
import re
for m in re.finditer(r"<node[^>]*>", xml):
    tag = m.group(0)
    if "Kiblat" in tag or "Hari ini" in tag or "Qibla" in tag:
        text = re.search(r'text="([^"]*)"', tag)
        desc = re.search(r'content-desc="([^"]*)"', tag)
        bounds = re.search(r'bounds="([^"]*)"', tag)
        label = (text.group(1) if text else "")[:80]
        d = (desc.group(1) if desc else "")[:80]
        print(bounds.group(1) if bounds else "?", "|", label or d)
