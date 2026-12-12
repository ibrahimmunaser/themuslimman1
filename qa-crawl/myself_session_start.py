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
        if not desc:
            continue
        text = desc.replace('&#10;', '\n')
        found.append((text, (int(x1) + int(x2)) // 2, (int(y1) + int(y2)) // 2))
    return found


def tap(xml, label):
    if not top_ok():
        print('NOT ON TOP')
        sys.exit(1)
    for text, x, y in labels(xml):
        if text.split('\n')[0] == label:
            print('tap', label, x, y)
            sh('input', 'tap', str(x), str(y))
            return True
    print('MISSING', label)
    for text, x, y in labels(xml):
        print(text.split('\n')[0])
    return False


sh('am', 'force-stop', 'com.themuslimman.seerah')
sh('am', 'start', '-n', 'com.themuslimman.seerah/.MainActivity')
time.sleep(7)
if not top_ok():
    print('not on top')
    sys.exit(1)
sh('input', 'tap', '540', '2115')
time.sleep(2)
xml = dump()
if not tap(xml, 'Dua for Myself'):
    sys.exit(1)
time.sleep(1.2)
xml = dump()
if not tap(xml, 'Make Dua for Everything'):
    sys.exit(1)
time.sleep(1.2)
xml = dump()
if not tap(xml, "Skip to the du'a"):
    sys.exit(1)
time.sleep(1.2)
shot('session-first.png')
xml = dump()
titles = [text.split('\n')[0] for text, _, _ in labels(xml)]
print('SCREEN', ' | '.join(titles[:8]))
if 'How I\'m Feeling' in titles or 'How are you feeling?' in ' '.join(titles):
    print('FEELING STILL SHOWING')
    sys.exit(1)
if not tap(xml, 'Next'):
    sys.exit(1)
time.sleep(1)
shot('session-second.png')
xml = dump()
titles = [text.split('\n')[0] for text, _, _ in labels(xml)]
print('NEXT', ' | '.join(titles[:6]))
sh('input', 'keyevent', '4')
time.sleep(0.3)
sh('input', 'keyevent', '4')
print('done', top_ok())
