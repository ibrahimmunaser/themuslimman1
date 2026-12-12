"""Walk to the Du'a-for-Myself opening on the phone in one language and
photograph it. English run records tap points; other languages replay them.
usage: python myself_opening_check.py en|id|ur ..."""
import json, os, re, subprocess, sys, time

D = ['adb', '-s', 'R5CX433F8BE']
OUT = r'C:\Users\abe\Documents\Websites\Seerah\qa-crawl\screens\manual'
PTS = r'C:\Users\abe\Documents\Websites\Seerah\qa-crawl\myself_pts.json'
PKG = 'com.themuslimman.seerah'


def sh(*a):
    return subprocess.run(D + ['shell', *a], capture_output=True, text=True, encoding='utf-8', errors='ignore').stdout


def dump():
    sh('uiautomator', 'dump', '/sdcard/ui.xml')
    return subprocess.run(D + ['exec-out', 'cat', '/sdcard/ui.xml'], capture_output=True).stdout.decode('utf-8', 'ignore')


def labels(xml):
    out = []
    for node in xml.split('<node ')[1:]:
        b = re.search(r'bounds="\[(\d+),(\d+)\]\[(\d+),(\d+)\]"', node)
        if not b:
            continue
        tx = re.search(r' text="([^"]*)"', node)
        cd = re.search(r'content-desc="([^"]*)"', node)
        t = ((tx.group(1) if tx else '') or (cd.group(1) if cd else '')).replace('&#10;', '\n')
        if t:
            x1, y1, x2, y2 = map(int, b.groups())
            out.append((t, (x1 + x2) // 2, (y1 + y2) // 2))
    return out


def shot(name):
    os.makedirs(OUT, exist_ok=True)
    open(OUT + '\\' + name, 'wb').write(subprocess.run(D + ['exec-out', 'screencap', '-p'], capture_output=True).stdout)


def tap(x, y):
    sh('input', 'tap', str(x), str(y))


def run(lang):
    subprocess.run([sys.executable, r'C:\Users\abe\Documents\Websites\Seerah\qa-crawl\setlang.py', lang], capture_output=True)
    sh('am', 'force-stop', PKG)
    sh('am', 'start', '-n', PKG + '/.MainActivity')
    time.sleep(8)
    rtl = lang in ('ur', 'fa', 'ar')
    steps = []
    if lang == 'en':
        tap(540, 2115)  # bottom tab (Dua area)
        time.sleep(2)
        for label in ['Dua for Myself', 'Make Dua for Everything', "Skip to the du'a"]:
            hit = []
            for _ in range(5):
                xml = dump()
                hit = [l for l in labels(xml) if l[0].split('\n')[0] == label]
                if hit:
                    break
                time.sleep(1.5)
            if not hit:
                print('MISSING', label, [l[0].split('\n')[0] for l in labels(xml)][:12])
                return
            _, x, y = hit[0]
            steps.append((x, y))
            tap(x, y)
            time.sleep(1.4)
        json.dump(steps, open(PTS, 'w'))
    else:
        steps = json.load(open(PTS))
        tap(540 if not rtl else 540, 2115)
        time.sleep(2)
        for x, y in steps:
            tap(x, y)
            time.sleep(1.6)
    time.sleep(1)
    shot(f'myself-open-{lang}.png')
    xml = dump()
    texts = [l[0].replace('\n', ' / ') for l in labels(xml)]
    print(lang, 'SCREEN:', ' | '.join(texts)[:900])
    sh('input', 'keyevent', '4'); time.sleep(0.4); sh('input', 'keyevent', '4'); time.sleep(0.4); sh('input', 'keyevent', '4')


for lg in sys.argv[1:]:
    run(lg)
