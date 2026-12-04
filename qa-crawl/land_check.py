"""Unlock rotation, then check Salah home and settings sideways."""
import os, re, subprocess, time, sys
from PIL import Image

DEV = "R5CX433F8BE"
OUT = r"C:\Users\abe\Documents\Websites\Seerah\qa-crawl\screens\sizes"


def sh(*args):
    return subprocess.run(
        ["adb", "-s", DEV, "shell", *args],
        capture_output=True, encoding="utf-8", errors="ignore",
    ).stdout or ""


def log(msg):
    print(msg, flush=True)


def reset():
    sh("wm", "size", "reset")
    sh("wm", "density", "reset")
    sh("settings", "put", "system", "accelerometer_rotation", "1")
    sh("settings", "put", "system", "user_rotation", "0")
    log("RESET")


def shot(name):
    remote = "/sdcard/qa_size.png"
    sh("screencap", "-p", remote)
    path = os.path.join(OUT, name + ".png")
    subprocess.run(["adb", "-s", DEV, "pull", remote, path], capture_output=True)
    im = Image.open(path)
    log(f"  shot {name} {im.size}")
    return path


def dump():
    sh("uiautomator", "dump", "/sdcard/qa_ui.xml")
    local = os.path.join(OUT, "_ui.xml")
    subprocess.run(["adb", "-s", DEV, "pull", "/sdcard/qa_ui.xml", local], capture_output=True)
    return open(local, encoding="utf-8", errors="ignore").read()


def find(xml, label):
    for node in xml.split("<node ")[1:]:
        desc = re.search(r'content-desc="([^"]*)"', node)
        text = re.search(r'text="([^"]*)"', node)
        bounds = re.search(r'bounds="\[(\d+),(\d+)\]\[(\d+),(\d+)\]"', node)
        if not bounds:
            continue
        blob = ((desc.group(1) if desc else "") + "\n" + (text.group(1) if text else ""))
        if label not in blob:
            continue
        x1, y1, x2, y2 = map(int, bounds.groups())
        if x2 - x1 < 8 or y2 - y1 < 8:
            continue
        return (x1 + x2) // 2, (y1 + y2) // 2
    return None


def tap(label):
    hit = find(dump(), label)
    if not hit:
        log(f"  miss {label}")
        return False
    sh("input", "tap", str(hit[0]), str(hit[1]))
    time.sleep(0.8)
    return True


def back():
    sh("input", "keyevent", "KEYCODE_BACK")
    time.sleep(0.45)


def swipe():
    path = shot("_swipe_probe")
    im = Image.open(path)
    w, h = im.size
    sh(
        "input", "swipe",
        str(w // 2), str(int(h * 0.75)),
        str(w // 2), str(int(h * 0.22)),
        "320",
    )
    time.sleep(0.4)


def ensure():
    top = sh("dumpsys", "activity", "activities")
    if "com.themuslimman.seerah" not in top:
        sh("monkey", "-p", "com.themuslimman.seerah", "-c", "android.intent.category.LAUNCHER", "1")
        time.sleep(2.2)


def unlock():
    """Pop a page over Settings so the app allows sideways again."""
    if not tap("Settings"):
        return False
    opened = False
    for _ in range(8):
        if tap("Privacy Policy"):
            opened = True
            break
        swipe()
    if not opened:
        back()
        return False
    back()  # returns to Settings and clears the portrait lock
    time.sleep(0.3)
    back()
    return True


def rotate_on():
    sh("settings", "put", "system", "accelerometer_rotation", "0")
    sh("settings", "put", "system", "user_rotation", "1")
    time.sleep(0.8)


def main():
    try:
        ensure()
        log("unlock native")
        ok = unlock()
        log(f"  unlock {ok}")
        rotate_on()
        shot("real_native_land")
        if tap("Settings"):
            shot("real_native_settings")
            for _ in range(6):
                swipe()
            shot("real_native_settings_end")
            back()
        sh("settings", "put", "system", "user_rotation", "0")
        time.sleep(0.4)

        for name, spec in [
            ("real_se", "667x375"),
            ("real_14", "844x390"),
            ("real_max", "932x430"),
            ("real_small", "640x360"),
        ]:
            log("SIZE", )
            log(name)
            sh("wm", "density", "160")
            sh("wm", "size", spec)
            time.sleep(1.2)
            ensure()
            # Size change can lock portrait again.
            if not unlock():
                log("  unlock failed")
            rotate_on()
            shot(name + "_home")
            if tap("Settings"):
                for _ in range(7):
                    swipe()
                shot(name + "_settings_end")
                back()
            sh("settings", "put", "system", "user_rotation", "0")
    finally:
        reset()
        time.sleep(0.8)
        shot("real_restored")
    log("DONE")


if __name__ == "__main__":
    main()
