import re, subprocess, sys, time
DEV = "R5CX433F8BE"
label = sys.argv[1]
subprocess.run(["adb","-s",DEV,"shell","uiautomator","dump","/sdcard/qa_ui.xml"], capture_output=True)
subprocess.run(["adb","-s",DEV,"pull","/sdcard/qa_ui.xml","screens/manual/_ui.xml"], capture_output=True)
xml = open("screens/manual/_ui.xml", encoding="utf-8", errors="ignore").read()
for node in xml.split("<node ")[1:]:
    desc = re.search(r'content-desc="([^"]*)"', node)
    text = re.search(r'text="([^"]*)"', node)
    bounds = re.search(r'bounds="\[(\d+),(\d+)\]\[(\d+),(\d+)\]"', node)
    blob = ((desc.group(1) if desc else "") + " " + (text.group(1) if text else ""))
    if bounds and label in blob:
        x1,y1,x2,y2 = map(int, bounds.groups())
        if y1 < 2050 and x2 - x1 > 20:
            x, y = (x1+x2)//2, (y1+y2)//2
            print("tap", x, y)
            subprocess.run(["adb","-s",DEV,"shell","input","tap",str(x),str(y)])
            time.sleep(1.2)
            break
else:
    print("miss")
subprocess.run(["adb","-s",DEV,"shell","screencap","-p","/sdcard/qa_size.png"])
subprocess.run(["adb","-s",DEV,"pull","/sdcard/qa_size.png","screens/manual/q_open.png"])
