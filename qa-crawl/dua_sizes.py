"""Portrait size sweep of whatever screen is open. Always resets."""
import os, subprocess, time
from PIL import Image

DEV = "R5CX433F8BE"
OUT = r"C:\Users\abe\Documents\Websites\Seerah\qa-crawl\screens\sizes"
os.makedirs(OUT, exist_ok=True)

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
        capture_output=True,
        encoding="utf-8",
        errors="ignore",
    ).stdout or ""


def reset():
    sh("wm", "size", "reset")
    sh("wm", "density", "reset")
    sh("settings", "put", "system", "user_rotation", "0")
    sh("settings", "put", "system", "accelerometer_rotation", "1")
    print("RESET")


def shot(name):
    remote = "/sdcard/qa_size.png"
    sh("screencap", "-p", remote)
    path = os.path.join(OUT, name + ".png")
    subprocess.run(["adb", "-s", DEV, "pull", remote, path], capture_output=True)
    im = Image.open(path).convert("RGB")
    score = 0
    for y in range(0, im.height, 3):
        for x in range(0, im.width, 3):
            r, g, b = im.getpixel((x, y))
            if r > 230 and 180 < g < 250 and b < 50:
                score += 1
    print(f"{name} {im.size} yellow={score}")
    return score


def main():
    try:
        sh("settings", "put", "system", "accelerometer_rotation", "0")
        sh("settings", "put", "system", "user_rotation", "0")
        time.sleep(0.6)
        for name, size in SIZES:
            sh("wm", "size", size)
            sh("wm", "density", "160")
            time.sleep(1.1)
            shot("dua_" + name)
    finally:
        reset()


if __name__ == "__main__":
    main()
