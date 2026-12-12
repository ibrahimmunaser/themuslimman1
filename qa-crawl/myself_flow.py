import re
import subprocess
import sys
import time

D = ['adb', '-s', 'R5CX433F8BE']
OUT = r'c:\Users\abe\Documents\Websites\Seerah\qa-crawl'
XML = OUT + r'\myself-ui.xml'


def sh(*args):
    return subprocess.run(D + ['shell', *args], capture_output=True, text=True).stdout


def top_ok():
    out = sh('dumpsys', 'activity', 'activities')
    # The phone's dumpsys is huge. Look for our package in the resumed line.
    return 'com.themuslimman.seerah' in out and 'ResumedActivity' in out


def shot(name):
    png = subprocess.run(D + ['exec-out', 'screencap', '-p'], capture_output=True).stdout
    open(OUT + '\\' + name, 'wb').write(png)


def dump():
    sh('uiautomator', 'dump', '/sdcard/ui.xml')
    subprocess.run(D + ['pull', '/sdcard/ui.xml', XML], capture_output=True)
    return open(XML, encoding='utf-8', errors='replace').read()


def nodes(xml):
    found = []
    for m in re.finditer(r'<node[^>]*>', xml):
        tag = m.group(0)
        text = re.search(r'text="([^"]*)"', tag)
        desc = re.search(r'content-desc="([^"]*)"', tag)
        bounds = re.search(r'bounds="\[(\d+),(\d+)\]\[(\d+),(\d+)\]"', tag)
        if not bounds:
            continue
        raw = text.group(1) if text and text.group(1) else (desc.group(1) if desc else '')
        label = raw.replace('&#10;', '\n').replace('&amp;', '&')
        if not label:
            continue
        x1, y1, x2, y2 = (int(bounds.group(i)) for i in range(1, 5))
        found.append((label, x1, y1, x2, y2))
    return found


def tap_label(xml, label):
    if not top_ok():
        print('NOT ON TOP')
        sys.exit(1)
    for text, x1, y1, x2, y2 in nodes(xml):
        if text.split('\n')[0] == label:
            x, y = (x1 + x2) // 2, (y1 + y2) // 2
            print('tap', label, x, y)
            sh('input', 'tap', str(x), str(y))
            return True
    print('MISSING', label)
    for text, x1, y1, x2, y2 in nodes(xml):
        print(f'{x1},{y1}-{x2},{y2}  {text}')
    return False


sh('am', 'force-stop', 'com.themuslimman.seerah')
sh('am', 'start', '-n', 'com.themuslimman.seerah/.MainActivity')
time.sleep(7)
if not top_ok():
    print('app not on top after launch')
    sys.exit(1)
sh('input', 'tap', '540', '2115')
time.sleep(2)
xml = dump()
if not tap_label(xml, 'Dua for Myself'):
    sys.exit(1)
time.sleep(1.5)
shot('myself-list.png')
xml = dump()
if not tap_label(xml, "How I'm Feeling"):
    sys.exit(1)
time.sleep(1.5)
shot('myself-opening.png')
xml = dump()
if not tap_label(xml, "Skip to the du'a"):
    sys.exit(1)
time.sleep(1.2)
shot('myself-feeling.png')
xml = dump()
if not tap_label(xml, 'Choose a feeling'):
    # The field may expose the label instead of the hint.
    if not tap_label(xml, "How are you feeling?"):
        sys.exit(1)
time.sleep(1)
shot('myself-menu.png')
xml = dump()
if not tap_label(xml, 'Worried'):
    sys.exit(1)
time.sleep(1.2)
shot('myself-worried.png')
sh('input', 'keyevent', '4')
time.sleep(0.6)
sh('input', 'keyevent', '4')
time.sleep(0.6)
print('done', top_ok())
