import re, subprocess, time
DEV = "R5CX433F8BE"
OUT = r"screens\sizes"

def sh(*a):
    return subprocess.run(["adb","-s",DEV,"shell",*a], capture_output=True, encoding="utf-8", errors="ignore").stdout or ""

def shot(name):
    sh("screencap","-p","/sdcard/qa_size.png")
    subprocess.run(["adb","-s",DEV,"pull","/sdcard/qa_size.png", f"{OUT}\\{name}.png"], capture_output=True)
    print("shot", name, flush=True)

def dump():
    sh("uiautomator","dump","/sdcard/qa_ui.xml")
    subprocess.run(["adb","-s",DEV,"pull","/sdcard/qa_ui.xml", f"{OUT}\\_ui.xml"], capture_output=True)
    return open(f"{OUT}\\_ui.xml", encoding="utf-8", errors="ignore").read()

def tap(label):
    xml = dump()
    for node in xml.split("<node ")[1:]:
        desc = re.search(r'content-desc="([^"]*)"', node)
        text = re.search(r'text="([^"]*)"', node)
        bounds = re.search(r'bounds="\[(\d+),(\d+)\]\[(\d+),(\d+)\]"', node)
        blob = ((desc.group(1) if desc else "") + " " + (text.group(1) if text else ""))
        if bounds and label in blob:
            x1,y1,x2,y2 = map(int, bounds.groups())
            if x2-x1 < 8: continue
            sh("input","tap", str((x1+x2)//2), str((y1+y2)//2))
            time.sleep(0.8)
            return True
    print("miss", label, flush=True)
    return False

try:
    time.sleep(1)
    shot("fix_native_home")
    sh("wm","density","160")
    sh("wm","size","360x640")
    time.sleep(1.2)
    shot("fix_small_home")
    if tap("Settings"):
        shot("fix_small_settings")
        sh("input","keyevent","KEYCODE_BACK")
        time.sleep(0.5)
    sh("wm","size","800x1280")
    time.sleep(1.2)
    shot("fix_tablet_home")
finally:
    sh("wm","size","reset")
    sh("wm","density","reset")
    print("RESET", sh("wm","size").strip(), sh("wm","density").strip(), flush=True)
