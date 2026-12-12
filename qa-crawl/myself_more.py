import re, subprocess, time, sys

D = ['adb', '-s', 'R5CX433F8BE']
OUT = r'c:\Users\abe\Documents\Websites\Seerah\qa-crawl'


def sh(*a):
    return subprocess.run(D + ['shell', *a], capture_output=True, text=True).stdout


def top_ok():
    return 'com.themuslimman.seerah' in sh('dumpsys', 'activity', 'activities')


def shot(name):
    png = subprocess.run(D + ['exec-out', 'screencap', '-p'], capture_output=True).stdout
    open(OUT + '\\' + name, 'wb').write(png)


def dump():
    sh('uiautomator', 'dump', '/sdcard/ui.xml')
    path = OUT + r'\myself-ui.xml'
    subprocess.run(D + ['pull', '/sdcard/ui.xml', path], capture_output=True)
    return open(path, encoding='utf-8', errors='replace').read()


def nodes(xml):
    found = []
    for m in re.finditer(r'<node[^>]*>', xml):
        tag = m.group(0)
        text = re.search(r'text="([^"]*)"', tag)
        bounds = re.search(r'bounds="\[(\d+),(\d+)\]\[(\d+),(\d+)\]"', tag)
        if not text or not bounds or not text.group(1):
            continue
        label = text.group(1).replace('&#10;', '\n').replace('&amp;', '&')
        x1, y1, x2, y2 = (int(bounds.group(i)) for i in range(1, 5))
        found.append((label, x1, y1, x2, y2))
    return found


def tap(xml, label):
    if not top_ok():
        print('NOT ON TOP')
        sys.exit(1)
    for text, x1, y1, x2, y2 in nodes(xml):
        if text.split('\n')[0] == label:
            x, y = (x1 + x2) // 2, (y1 + y2) // 2
            print('tap', label, x, y, 'bottom', y2)
            sh('input', 'tap', str(x), str(y))
            return True
    print('MISSING', label)
    for text, x1, y1, x2, y2 in nodes(xml):
        print(f'{y2} {text.split(chr(10))[0]}')
    return False


xml = dump()
sh('input', 'swipe', '540', '1600', '540', '500', '400')
time.sleep(0.8)
xml = dump()
shot('myself-list-end.png')
for text, x1, y1, x2, y2 in nodes(xml):
    if 'Hereafter' in text or 'Gratitude' in text or 'Protection' in text:
        print('card', text.split('\n')[0], 'bottom', y2)
sh('input', 'swipe', '540', '500', '540', '1700', '400')
time.sleep(0.8)
xml = dump()
if not tap(xml, 'Sayyid al-Istighfar'):
    sys.exit(1)
time.sleep(1.2)
xml = dump()
if not tap(xml, 'Begin'):
    sys.exit(1)
time.sleep(1.2)
shot('myself-short.png')
xml = dump()
if not tap(xml, 'Continue'):
    sys.exit(1)
time.sleep(1.2)
shot('myself-salawat.png')
xml = dump()
if not tap(xml, 'Skip'):
    sys.exit(1)
time.sleep(1.2)
shot('myself-sayyid.png')
sh('input', 'keyevent', '4')
time.sleep(0.4)
sh('input', 'keyevent', '4')
time.sleep(0.4)
print('done', top_ok())
