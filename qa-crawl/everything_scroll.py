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


def labels(xml):
    found = []
    for desc, x1, y1, x2, y2 in re.findall(
        r'content-desc="([^"]*)"[^>]*bounds="\[(\d+),(\d+)\]\[(\d+),(\d+)\]"',
        xml,
    ):
        if desc:
            found.append((desc.replace('&#10;', ' | '), int(y1), int(y2)))
    return found


def tap(xml, label):
    if not top_ok():
        print('NOT ON TOP')
        sys.exit(1)
    for desc, x1, y1, x2, y2 in re.findall(
        r'content-desc="([^"]*)"[^>]*bounds="\[(\d+),(\d+)\]\[(\d+),(\d+)\]"',
        xml,
    ):
        text = desc.replace('&#10;', '\n').split('\n')[0]
        if text == label:
            x = (int(x1) + int(x2)) // 2
            y = (int(y1) + int(y2)) // 2
            print('tap', label, x, y)
            sh('input', 'tap', str(x), str(y))
            return True
    print('MISSING', label)
    return False


sh('am', 'force-stop', 'com.themuslimman.seerah')
sh('am', 'start', '-n', 'com.themuslimman.seerah/.MainActivity')
time.sleep(7)
sh('input', 'tap', '540', '2115')
time.sleep(2)
xml = dump()
if not tap(xml, 'Dua for Myself'):
    sys.exit(1)
time.sleep(1)
xml = dump()
if not tap(xml, 'Make Dua for Everything'):
    sys.exit(1)
time.sleep(1)
shot('everything-top.png')
xml = dump()
print('TOP')
for text, y1, y2 in labels(xml)[:6]:
    print(y1, text[:90])
print('HAS NEXT', 'Next' in xml)
time.sleep(3)
shot('everything-later.png')
xml = dump()
print('AFTER 3s')
for text, y1, y2 in labels(xml)[:4]:
    print(y1, text[:90])
sh('input', 'keyevent', '4')
print('done', top_ok())
