import re, subprocess, time, io
from PIL import Image
dev = 'R5CX433F8BE'
out = r'C:\Users\abe\Documents\Websites\Seerah\qa-crawl\screens\manual'

def sh(*a):
    return subprocess.run(['adb','-s',dev,'shell',*a], capture_output=True, encoding='utf-8', errors='ignore').stdout or ''

def dump():
    sh('uiautomator','dump','/sdcard/uidump.xml')
    time.sleep(0.2)
    subprocess.run(['adb','-s',dev,'pull','/sdcard/uidump.xml','uidump.xml'], capture_output=True)
    return open('uidump.xml', encoding='utf-8', errors='ignore').read()

def center(xml, label):
    for node in xml.split('<node '):
        if f'text="{label}"' not in node and f'content-desc="{label}"' not in node:
            continue
        m = re.search(r'bounds="\[(\d+),(\d+)\]\[(\d+),(\d+)\]"', node)
        if not m:
            continue
        x1,y1,x2,y2 = map(int, m.groups())
        return str((x1+x2)//2), str((y1+y2)//2)
    return None

xml = dump()
back = center(xml, 'Kembali') or center(xml, 'Back')
print('back', back)
sh('input','tap',*back)
time.sleep(1.0)
xml = dump()
nxt = center(xml, 'Lanjut') or center(xml, 'Next')
print('next', nxt)
sh('input','tap',*nxt)
time.sleep(3.5)
raw = subprocess.run(['adb','-s',dev,'exec-out','screencap','-p'], capture_output=True).stdout
im = Image.open(io.BytesIO(raw)).convert('RGB')
im.resize((432, int(im.height*432/im.width)), Image.LANCZOS).save(out + r'\quran_confetti.png')
print('shot', im.size)
