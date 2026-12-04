"""Tasbeeh phone check helper. Usage: python tb.py shot NAME | tap X Y | taps X Y N | back | start | swipe X1 Y1 X2 Y2"""
import subprocess
import sys
import time
from pathlib import Path

DEV = "R5CX433F8BE"
PKG = "com.themuslimman.seerah"
OUT = Path(__file__).parent / "tasbeeh"
OUT.mkdir(exist_ok=True)


def adb(*args, binary=False):
    r = subprocess.run(["adb", "-s", DEV, *args], capture_output=True)
    return r.stdout if binary else r.stdout.decode("utf-8", "replace")


def on_top():
    out = adb("shell", "dumpsys", "activity", "activities")
    for line in out.splitlines():
        if "topResumedActivity" in line:
            return PKG in line
    return False


def guard():
    if not on_top():
        print("ABORT: The Muslim Man is not on top")
        sys.exit(2)


cmd = sys.argv[1]
if cmd == "start":
    adb("shell", "am", "start", "-n", f"{PKG}/.MainActivity")
    time.sleep(2.5)
    print("top:", on_top())
elif cmd == "shot":
    guard()
    data = adb("exec-out", "screencap", "-p", binary=True)
    path = OUT / f"{sys.argv[2]}.png"
    path.write_bytes(data)
    print(path)
elif cmd == "tap":
    guard()
    adb("shell", "input", "tap", sys.argv[2], sys.argv[3])
    time.sleep(0.9)
elif cmd == "taps":
    guard()
    for _ in range(int(sys.argv[4])):
        adb("shell", "input", "tap", sys.argv[2], sys.argv[3])
        time.sleep(0.12)
    time.sleep(0.8)
elif cmd == "back":
    guard()
    adb("shell", "input", "keyevent", "4")
    time.sleep(0.9)
elif cmd == "swipe":
    guard()
    adb("shell", "input", "swipe", *sys.argv[2:6], "300")
    time.sleep(0.9)
