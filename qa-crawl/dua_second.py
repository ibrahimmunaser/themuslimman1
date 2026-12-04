# Back one step, Next again, and catch the suggested-du'a second.
import re, subprocess, time, io, sys
from PIL import Image

dev = 'R5CX433F8BE'
out = r'C:\Users\abe\Documents\Websites\Seerah\qa-crawl\screens\manual'

def sh(*a):
    return subprocess.run(['adb', '-s', dev, 'shell', *a], capture_output=True, encoding='utf-8', errors='ignore').stdout or ''

def ours():
    top = [l for l in sh('dumpsys', 'activity', 'activities').splitlines() if 'topResumedActivity' in l]
    return bool(top) and 'com.themuslimman.seerah' in top[0]

def dump():
    sh('uiautomator', 'dump', '/sdcard/uidump.xml')
    time.sleep(0.3)
    return subprocess.run(['adb', '-s', dev, 'exec-out', 'cat', '/sdcard/uidump.xml'], capture_output=True).stdout.decode('utf-8', 'ignore')

def center(xml, label):
    for node in xml.split('<node '):
        if f'text="{label}"' not in node:
            continue
        m = re.search(r'bounds="\[(\d+),(\d+)\]\[(\d+),(\d+)\]"', node)
        if not m:
            continue
        x1, y1, x2, y2 = map(int, m.groups())
        return str((x1 + x2) // 2), str((y1 + y2) // 2)
    return None

def shot(name):
    raw = subprocess.run(['adb', '-s', dev, 'exec-out', 'screencap', '-p'], capture_output=True).stdout
    im = Image.open(io.BytesIO(raw)).convert('RGB')
    im.resize((432, int(im.height * 432 / im.width)), Image.LANCZOS).save(out + '\\' + name + '.png')
    print('shot', name)

if not ours():
    print('ABORT')
    sys.exit(1)

sh('input', 'tap', '658', '1350')
time.sleep(1.3)
xml = dump()
nxt = center(xml, 'Next')
print('next', nxt)
if not nxt:
    sys.exit(1)
sh('input', 'tap', *nxt)
time.sleep(1.55)
shot('dua_suggested2')
