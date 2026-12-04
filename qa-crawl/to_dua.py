# Advance the tour to the loved-one glance and photograph both seconds of it.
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
    raw = subprocess.run(['adb', '-s', dev, 'exec-out', 'cat', '/sdcard/uidump.xml'], capture_output=True).stdout.decode('utf-8', 'ignore')
    return raw

def center(xml, label):
    for node in xml.split('<node '):
        if f'text="{label}"' not in node and f'content-desc="{label}"' not in node:
            continue
        m = re.search(r'bounds="\[(\d+),(\d+)\]\[(\d+),(\d+)\]"', node)
        if not m:
            continue
        x1, y1, x2, y2 = map(int, m.groups())
        return (x1 + x2) // 2, (y1 + y2) // 2
    return None

def shot(name):
    raw = subprocess.run(['adb', '-s', dev, 'exec-out', 'screencap', '-p'], capture_output=True).stdout
    im = Image.open(io.BytesIO(raw)).convert('RGB')
    im.resize((432, int(im.height * 432 / im.width)), Image.LANCZOS).save(out + '\\' + name + '.png')
    print('shot', name, im.size)

if not ours():
    print('ABORT')
    sys.exit(1)

for i in range(8):
    xml = dump()
    pos = center(xml, 'Next')
    title = 'For loved ones' in xml
    print(i, 'next', pos, 'loved' , title)
    if pos is None:
        print('no Next')
        shot('no_next_%d' % i)
        sys.exit(1)
    if not ours():
        print('ABORT')
        sys.exit(1)
    sh('input', 'tap', str(pos[0]), str(pos[1]))
    if i == 7:
        time.sleep(0.35)
        shot('dua_own')
        time.sleep(1.0)
        shot('dua_suggested')
        time.sleep(1.2)
        shot('dua_after')
    else:
        time.sleep(1.1)
