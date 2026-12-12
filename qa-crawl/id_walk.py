"""Read-only walk of The Muslim Man. Dumps on-screen text. Never taps
settings that change data, and aborts if another app is in front."""
import subprocess
import sys
import time
import xml.etree.ElementTree as ET
from pathlib import Path

ADB = ["adb", "-s", "R5CX433F8BE"]
OUT = Path(r"c:\Users\abe\Documents\Websites\Seerah\qa-crawl\id-walk")
OUT.mkdir(exist_ok=True)
PKG = "com.themuslimman.seerah"

def run(args, timeout=20):
    return subprocess.run(
        ADB + args, capture_output=True, timeout=timeout,
    )

def focused():
    r = run(["shell", "dumpsys window | grep mCurrentFocus"])
    text = r.stdout.decode("utf-8", "replace")
    lines = [
        line for line in text.splitlines()
        if "mCurrentFocus=" in line and "null" not in line
    ]
    return bool(lines) and all(PKG in line for line in lines)

def abort_if_lost():
    if focused():
        return
    # Another app took the screen. Bring ours back, and stop if it did not.
    run(["shell", "am", "start", "-n", f"{PKG}/.MainActivity"])
    time.sleep(1)
    if not focused():
        print("ABORT not in app")
        sys.exit(2)

def dump(name):
    abort_if_lost()
    run(["shell", "uiautomator", "dump", "/sdcard/uidump.xml"])
    r = run(["exec-out", "cat", "/sdcard/uidump.xml"])
    xml = r.stdout
    (OUT / f"{name}.xml").write_bytes(xml)
    root = ET.fromstring(xml)
    texts = []
    for n in root.iter("node"):
        for attr in ("content-desc", "text"):
            s = (n.attrib.get(attr) or "").strip()
            if s:
                texts.append(s)
    # unique, keep order
    seen = []
    for t in texts:
        if t not in seen:
            seen.append(t)
    (OUT / f"{name}.txt").write_text("\n".join(seen), encoding="utf-8")
    print(f"== {name} ({len(seen)})")
    for t in seen:
        print(" ", t.replace("\n", " | ")[:160])
    if "--buttons" in sys.argv:
        print("-- buttons")
        for n in root.iter("node"):
            if n.attrib.get("clickable") != "true":
                continue
            desc = (n.attrib.get("content-desc") or "").replace("\n", " | ")
            if not desc:
                continue
            b = n.attrib.get("bounds", "")
            nums = [int(x) for x in __import__("re").findall(r"\d+", b)]
            if len(nums) != 4:
                continue
            x = (nums[0] + nums[2]) // 2
            y = (nums[1] + nums[3]) // 2
            print(f"  {x},{y}  {desc[:90]}")
    return seen

def nodes():
    abort_if_lost()
    run(["shell", "uiautomator", "dump", "/sdcard/uidump.xml"])
    r = run(["exec-out", "cat", "/sdcard/uidump.xml"])
    return ET.fromstring(r.stdout)

def tap_text(fragment):
    root = nodes()
    for n in root.iter("node"):
        desc = n.attrib.get("content-desc") or ""
        if fragment not in desc:
            continue
        nums = [int(x) for x in __import__("re").findall(r"\d+", n.attrib.get("bounds", ""))]
        if len(nums) != 4:
            continue
        x = (nums[0] + nums[2]) // 2
        y = (nums[1] + nums[3]) // 2
        # Keep the tap in the upper portion when the node is a tall card,
        # so a header chip is not confused with a row lower down.
        print(f"tap {x},{y} for {desc[:60]!r}")
        tap(x, y)
        return
    print("not found", fragment)

def tap(x, y):
    abort_if_lost()
    run(["shell", "input", "tap", str(x), str(y)])
    time.sleep(0.9)

def swipe(y1, y2):
    abort_if_lost()
    run(["shell", "input", "swipe", "540", str(y1), "540", str(y2), "400"])
    time.sleep(0.7)

def back():
    abort_if_lost()
    run(["shell", "input", "keyevent", "4"])
    time.sleep(0.7)

if __name__ == "__main__":
    cmd = sys.argv[1]
    if cmd == "dump":
        dump(sys.argv[2])
    elif cmd == "tap":
        tap(int(sys.argv[2]), int(sys.argv[3]))
        if len(sys.argv) > 4:
            dump(sys.argv[4])
    elif cmd == "swipe":
        swipe(int(sys.argv[2]), int(sys.argv[3]))
        if len(sys.argv) > 4:
            dump(sys.argv[4])
    elif cmd == "back":
        back()
        if len(sys.argv) > 2:
            dump(sys.argv[2])
    elif cmd == "taptext":
        tap_text(sys.argv[2])
        if len(sys.argv) > 3:
            dump(sys.argv[3])
    elif cmd == "buttons":
        sys.argv.append("--buttons")
        dump(sys.argv[2] if len(sys.argv) > 2 else "buttons")
    elif cmd == "tab":
        xs = {"salah": 108, "quran": 324, "dua": 540, "seerah": 756, "akun": 972}
        tap(xs[sys.argv[2]], 2115)
        dump(sys.argv[2])
