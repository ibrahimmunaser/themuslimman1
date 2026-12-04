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
    time.sleep(0.2)
    subprocess.run(['adb', '-s', dev, 'pull', '/sdcard/uidump.xml', 'uidump.xml'], capture_output=True)
    return open('uidump.xml', encoding='utf-8', errors='ignore').read()

def center(xml, label):
    for node in xml.split('<node '):
        if f'text="{label}' not in node and f'content-desc="{label}' not in node:
            continue
        m = re.search(r'bounds="\[(\d+),(\d+)\]\[(\d+),(\d+)\]"', node)
        if m:
            x1, y1, x2, y2 = map(int, m.groups())
            return str((x1 + x2) // 2), str((y1 + y2) // 2)
    return None

def shot(name):
    raw = subprocess.run(['adb', '-s', dev, 'exec-out', 'screencap', '-p'], capture_output=True).stdout
    im = Image.open(io.BytesIO(raw)).convert('RGB')
    im.resize((432, int(im.height * 432 / im.width)), Image.LANCZOS).save(out + '\\' + name + '.png')
    print(name, flush=True)

if not ours():
    print('not our app'); sys.exit(1)
sh('input', 'tap', '972', '2110')
time.sleep(1.1)
pos = None
for _ in range(5):
    if not ours():
        sys.exit(1)
    xml = dump()
    pos = center(xml, 'App tour')
    if pos:
        break
    sh('input', 'swipe', '540', '1700', '540', '700', '280')
    time.sleep(0.6)
print('tour', pos, flush=True)
if not pos:
    shot('look_stuck'); sys.exit(1)
sh('input', 'tap', *pos)
# Sample the spotlight stops and a couple of full screens.
for i, wait in enumerate([3.2, 3.6, 4.2, 5.5, 4.0, 6.0, 8.0, 8.0, 8.0]):
    time.sleep(wait)
    if not ours():
        print('left', i); break
    shot('look_%02d' % i)
