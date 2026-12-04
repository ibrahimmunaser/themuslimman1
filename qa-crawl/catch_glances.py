import re, subprocess, time, io
from PIL import Image

dev = 'R5CX433F8BE'
out = r'C:\Users\abe\Documents\Websites\Seerah\qa-crawl\screens\manual'

def sh(*a):
    return subprocess.run(['adb', '-s', dev, 'shell', *a], capture_output=True, encoding='utf-8', errors='ignore').stdout or ''

def dump():
    sh('uiautomator', 'dump', '/sdcard/uidump.xml')
    time.sleep(0.25)
    subprocess.run(['adb', '-s', dev, 'pull', '/sdcard/uidump.xml', 'uidump.xml'], capture_output=True)
    return open('uidump.xml', encoding='utf-8', errors='ignore').read()

def center(xml, label):
    for node in xml.split('<node '):
        if f'text="{label}"' not in node and f'content-desc="{label}"' not in node:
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
    print('shot', name, flush=True)

def tap_back():
    xml = dump()
    pos = center(xml, 'Kembali') or center(xml, 'Back')
    print('back', pos, flush=True)
    if not pos:
        return False
    sh('input', 'tap', *pos)
    return True

# Lessons -> facts glance
tap_back()
time.sleep(0.9)
shot('facts_live')
time.sleep(2.2)
# Facts card is up. Six backs land on the reading glance:
# resources? wait we are ON facts after the glance ends.
# After glance, current step is facts. Back: seerah, duas, loved(demo), search, dua, reading(demo)
for i in range(6):
    time.sleep(0.4)
    if not tap_back():
        time.sleep(0.8)
        tap_back()
    time.sleep(0.7)
time.sleep(0.6)
shot('quran_stack')
time.sleep(1.5)
shot('quran_side')
time.sleep(1.5)
shot('quran_confetti')
