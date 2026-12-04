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
    time.sleep(0.25)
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

if not ours():
    print('not our app on top'); sys.exit(1)
sh('input', 'tap', '972', '2110')  # Account tab
time.sleep(1.2)
pos = None
for _ in range(6):
    xml = dump()
    pos = center(xml, 'App tour')
    if pos:
        break
    if not ours():
        sys.exit(1)
    sh('input', 'swipe', '540', '1600', '540', '900', '300')
    time.sleep(0.8)
print('App tour', pos, flush=True)
if not pos or not ours():
    shot('film_stuck'); sys.exit(1)
sh('input', 'tap', *pos)
t0 = time.time()
i = 0
while time.time() - t0 < 142:
    shot('film_%02d' % i)
    print('film_%02d' % i, round(time.time() - t0, 1), flush=True)
    i += 1
