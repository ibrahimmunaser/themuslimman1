"""Temporary display-size sweep for Salah home and settings. Always resets."""
import os, re, subprocess, time
from PIL import Image

DEV = "R5CX433F8BE"
OUT = r"C:\Users\abe\Documents\Websites\Seerah\qa-crawl\screens\sizes"
os.makedirs(OUT, exist_ok=True)

# Logical points. density 160 makes physical pixels match them.
SIZES = [
    ("iphone_se", "375x667"),
    ("iphone_mini", "375x812"),
    ("iphone_14", "390x844"),
    ("iphone_plus", "428x926"),
    ("iphone_max", "430x932"),
    ("android_small", "360x640"),
    ("android_common", "360x800"),
    ("pixel", "412x915"),
    ("tablet", "800x1280"),
]


def sh(*args):
    return subprocess.run(
        ["adb", "-s", DEV, "shell", *args],
        capture_output=True, encoding="utf-8", errors="ignore",
    ).stdout or ""


def reset():
    sh("wm", "size", "reset")
    sh("wm", "density", "reset")
    sh("settings", "put", "system", "accelerometer_rotation", "1")
    sh("settings", "put", "system", "user_rotation", "0")
    print("RESET size, density, rotation")


def screen_wh():
    raw = sh("wm", "size")
    part = raw.strip().split()[-1]
    w, h = part.split("x")
    return int(w), int(h)


def shot(name):
    remote = "/sdcard/qa_size.png"
    sh("screencap", "-p", remote)
    path = os.path.join(OUT, name + ".png")
    subprocess.run(["adb", "-s", DEV, "pull", remote, path], capture_output=True)
    return path


def yellow_score(path):
    im = Image.open(path).convert("RGB")
    score = 0
    step = 4
    for y in range(0, im.height, step):
        for x in range(0, im.width, step):
            r, g, b = im.getpixel((x, y))
            if r > 230 and 180 < g < 250 and b < 50:
                score += 1
    return score, im.size


def dump():
    sh("uiautomator", "dump", "/sdcard/qa_ui.xml")
    local = os.path.join(OUT, "_ui.xml")
    subprocess.run(
        ["adb", "-s", DEV, "pull", "/sdcard/qa_ui.xml", local],
        capture_output=True,
    )
    return open(local, encoding="utf-8", errors="ignore").read()


def find(xml, label):
    for node in xml.split("<node ")[1:]:
        desc = re.search(r'content-desc="([^"]*)"', node)
        text = re.search(r'text="([^"]*)"', node)
        bounds = re.search(r'bounds="\[(\d+),(\d+)\]\[(\d+),(\d+)\]"', node)
        if not bounds:
            continue
        blob = ((desc.group(1) if desc else "") + " " + (text.group(1) if text else ""))
        if label not in blob:
            continue
        x1, y1, x2, y2 = map(int, bounds.groups())
        if x2 <= x1 or y2 <= y1:
            continue
        return (x1 + x2) // 2, (y1 + y2) // 2
    return None


def tap_label(label):
    xml = dump()
    hit = find(xml, label)
    if not hit:
        print("  miss", label)
        return False
    sh("input", "tap", str(hit[0]), str(hit[1]))
    time.sleep(0.7)
    return True


def key_back():
    sh("input", "keyevent", "KEYCODE_BACK")
    time.sleep(0.5)


def swipe_up():
    w, h = screen_wh()
    sh("input", "swipe", str(w // 2), str(int(h * 0.75)), str(w // 2), str(int(h * 0.30)), "350")
    time.sleep(0.5)


def ours():
    top = sh("dumpsys", "activity", "activities")
    for line in top.splitlines():
        if "topResumedActivity" in line:
            return "com.themuslimman.seerah" in line
    return False


def ensure_app():
    if ours():
        return
    sh("monkey", "-p", "com.themuslimman.seerah", "-c", "android.intent.category.LAUNCHER", "1")
    time.sleep(2.5)


def apply(size):
    sh("wm", "density", "160")
    sh("wm", "size", size)
    time.sleep(1.3)
    ensure_app()


def overflows():
    log = sh("logcat", "-d", "-t", "80", "-s", "flutter")
    return [ln for ln in log.splitlines() if "OVERFLOW" in ln or "overflowed" in ln]


def main():
    report = []
    sh("logcat", "-c")
    try:
        ensure_app()
        # Native phone, upright.
        path = shot("native_home")
        score, size = yellow_score(path)
        report.append(f"native_home yellow={score} px={size}")
        print(report[-1])

        for name, spec in SIZES:
            print("SIZE", name, spec)
            apply(spec)
            path = shot(f"{name}_home")
            score, px = yellow_score(path)
            extra = " OVERFLOW" if overflows() else ""
            report.append(f"{name}_home yellow={score} px={px}{extra}")
            print(" ", report[-1])

            w, h = spec.split("x")
            land = f"{h}x{w}"
            sh("settings", "put", "system", "accelerometer_rotation", "0")
            sh("settings", "put", "system", "user_rotation", "1")
            apply(land)
            path = shot(f"{name}_land")
            score, px = yellow_score(path)
            extra = " OVERFLOW" if overflows() else ""
            report.append(f"{name}_land yellow={score} px={px}{extra}")
            print(" ", report[-1])
            sh("settings", "put", "system", "user_rotation", "0")

        # Settings on the sizes most likely to clip.
        for name, spec in [
            ("android_small", "360x640"),
            ("iphone_se", "375x667"),
            ("iphone_max", "430x932"),
            ("tablet", "800x1280"),
        ]:
            print("SETTINGS", name)
            apply(spec)
            sh("settings", "put", "system", "user_rotation", "0")
            if not tap_label("Settings"):
                report.append(f"{name}_settings MISSING")
                continue
            path = shot(f"{name}_settings")
            score, px = yellow_score(path)
            report.append(f"{name}_settings yellow={score} px={px}")
            print(" ", report[-1])
            swipe_up()
            swipe_up()
            swipe_up()
            path = shot(f"{name}_settings_bottom")
            score, px = yellow_score(path)
            extra = " OVERFLOW" if overflows() else ""
            report.append(f"{name}_settings_bottom yellow={score} px={px}{extra}")
            print(" ", report[-1])
            key_back()

            w, h = spec.split("x")
            sh("settings", "put", "system", "user_rotation", "1")
            apply(f"{h}x{w}")
            if tap_label("Settings"):
                path = shot(f"{name}_settings_land")
                score, px = yellow_score(path)
                swipe_up()
                swipe_up()
                path2 = shot(f"{name}_settings_land_bottom")
                score2, px2 = yellow_score(path2)
                extra = " OVERFLOW" if overflows() else ""
                report.append(f"{name}_settings_land yellow={score} px={px}{extra}")
                report.append(f"{name}_settings_land_bottom yellow={score2} px={px2}")
                print(" ", report[-2])
                print(" ", report[-1])
                key_back()
            else:
                report.append(f"{name}_settings_land MISSING")
            sh("settings", "put", "system", "user_rotation", "0")
    finally:
        reset()
        ensure_app()
        time.sleep(1)
        shot("restored_home")

    text = "\n".join(report)
    open(os.path.join(OUT, "report.txt"), "w", encoding="utf-8").write(text)
    print(text)
    print("DONE")


if __name__ == "__main__":
    main()
