# Advance the tour until the Quran reading glance and the Prophet-card glance.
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

def next_pos(xml):
    return center(xml, 'Next') or center(xml, 'Lanjut')

def tap_next_until(markers, limit=16):
    for i in range(limit):
        xml = dump()
        if any(m in xml for m in markers) and next_pos(xml):
            print('reached', markers[0], flush=True)
            return xml
        pos = next_pos(xml)
        print(i, 'next', pos, flush=True)
        if pos is None:
            time.sleep(0.6)
            continue
        if not ours():
            print('ABORT')
            sys.exit(1)
        sh('input', 'tap', *pos)
        time.sleep(0.8)
    print('missed', markers)
    shot('missed')
    sys.exit(1)

if not ours():
    print('ABORT not in front')
    sys.exit(1)

tap_next_until(['How you read', 'Cara Anda membaca'])
xml = dump()
pos = next_pos(xml)
print('open reading', pos, flush=True)
sh('input', 'tap', *pos)
time.sleep(0.8)
shot('quran_stack')
time.sleep(1.5)
shot('quran_side')
time.sleep(1.6)
shot('quran_confetti')
time.sleep(2.4)
shot('quran_after')
tap_next_until(['From the Prophet', 'Dari Nabi'])
xml = dump()
pos = next_pos(xml)
print('open facts', pos, flush=True)
sh('input', 'tap', *pos)
time.sleep(1.2)
shot('facts_theme')
