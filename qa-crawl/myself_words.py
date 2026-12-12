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


def tap(xml, label):
    if not top_ok():
        print('NOT ON TOP')
        sys.exit(1)
    for m in re.finditer(r'content-desc="([^"]*)"[^>]*bounds="\[(\d+),(\d+)\]\[(\d+),(\d+)\]"', xml):
        text = m.group(1).replace('&#10;', '\n').split('\n')[0]
        if text == label:
            x = (int(m.group(2)) + int(m.group(4))) // 2
            y = (int(m.group(3)) + int(m.group(5))) // 2
            print('tap', label, x, y)
            sh('input', 'tap', str(x), str(y))
            return True
    print('MISSING', label)
    return False


xml = dump()
if not tap(xml, 'Debt and Financial Hardship'):
    sys.exit(1)
time.sleep(1.2)
xml = dump()
if not tap(xml, "Skip to the du'a"):
    sys.exit(1)
time.sleep(1)
sh('input', 'swipe', '540', '1400', '540', '500', '300')
time.sleep(0.6)
shot('myself-debt.png')
xml = dump()
has_words = 'Your own words' in xml
has_source = 'Bukhari' in xml
print('own words', has_words, 'source', has_source)
sh('input', 'keyevent', '4')
time.sleep(0.3)
sh('input', 'keyevent', '4')
print('done', top_ok())
