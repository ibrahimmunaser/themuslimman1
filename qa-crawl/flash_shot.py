# Tap Next, then save a shot at each delay so the half-second prayer reel is caught.
import subprocess, time, io, sys
from PIL import Image

dev = 'R5CX433F8BE'
out = r'C:\Users\abe\Documents\Websites\Seerah\qa-crawl\screens\manual'

def sh(*a):
    return subprocess.run(['adb', '-s', dev, 'shell', *a], capture_output=True, encoding='utf-8', errors='ignore').stdout or ''

top = [l for l in sh('dumpsys', 'activity', 'activities').splitlines() if 'topResumedActivity' in l]
if not top or 'com.themuslimman.seerah' not in top[0]:
    print('ABORT not in front')
    sys.exit(1)

# Next on the first tour card, in real pixels (1080-wide).
sh('input', 'tap', '870', '1890')
t0 = time.perf_counter()
for name, at in [('reel_a', 0.22), ('reel_b', 0.72), ('reel_c', 1.22), ('reel_d', 1.72), ('reel_e', 2.25), ('reel_after', 3.4)]:
    wait = at - (time.perf_counter() - t0)
    if wait > 0:
        time.sleep(wait)
    raw = subprocess.run(['adb', '-s', dev, 'exec-out', 'screencap', '-p'], capture_output=True).stdout
    im = Image.open(io.BytesIO(raw)).convert('RGB')
    p = out + '\\' + name + '.png'
    im.resize((432, int(im.height * 432 / im.width)), Image.LANCZOS).save(p)
    print(name, im.size)
