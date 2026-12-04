"""Replays the app tour from Account and saves a frame about every 0.9s.

usage: python tour_walk.py [seconds]
Frames: screens/manual/walk_NNN.png (432 wide). Sheets: walk_sheet_N.png.
"""
import glob, io, os, re, subprocess, sys, time
from PIL import Image, ImageDraw

dev = 'R5CX433F8BE'
out = r'C:\Users\abe\Documents\Websites\Seerah\qa-crawl\screens\manual'
total = float(sys.argv[1]) if len(sys.argv) > 1 else 150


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


def grab():
    raw = subprocess.run(['adb', '-s', dev, 'exec-out', 'screencap', '-p'], capture_output=True).stdout
    im = Image.open(io.BytesIO(raw)).convert('RGB')
    return im.resize((432, int(im.height * 432 / im.width)), Image.LANCZOS)


for f in glob.glob(os.path.join(out, 'walk_*.png')):
    os.remove(f)
if not ours():
    print('not our app in front'); sys.exit(1)
sh('input', 'tap', '972', '2110')
time.sleep(1.1)
pos = None
for _ in range(5):
    if not ours():
        sys.exit(1)
    pos = center(dump(), 'App tour')
    if pos:
        break
    sh('input', 'swipe', '540', '1700', '540', '700', '280')
    time.sleep(0.6)
print('tour', pos, flush=True)
if not pos:
    sys.exit(1)
sh('input', 'tap', *pos)
t0 = time.time()
frames = []
i = 0
while time.time() - t0 < total:
    im = grab()
    t = time.time() - t0
    im.save(os.path.join(out, 'walk_%03d.png' % i))
    frames.append((i, t, im))
    i += 1
    if i % 15 == 0 and not ours():
        print('left app at', round(t, 1)); break
print('frames', len(frames), flush=True)
W, H = 216, 468
for s in range(0, len(frames), 16):
    chunk = frames[s:s + 16]
    sheet = Image.new('RGB', (W * 8, H * 2), 'white')
    for j, (n, t, im) in enumerate(chunk):
        small = im.resize((W, H), Image.LANCZOS)
        d = ImageDraw.Draw(small)
        d.rectangle((0, 0, 70, 12), fill='black')
        d.text((2, 0), '%d  %.0fs' % (n, t), fill='red')
        sheet.paste(small, ((j % 8) * W, (j // 8) * H))
    sheet.save(os.path.join(out, 'walk_sheet_%d.png' % (s // 16)))
print('sheets', (len(frames) + 15) // 16)
