"""Tap Set manually, search a city, and tap the matching result."""
import re, subprocess, sys, time

dev = 'R5CX433F8BE'


def sh(*a):
    return subprocess.run(
        ['adb', '-s', dev, 'shell', *a],
        capture_output=True, encoding='utf-8', errors='ignore',
    ).stdout or ''


def ours():
    top = [l for l in sh('dumpsys', 'activity', 'activities').splitlines() if 'topResumedActivity' in l]
    if not top or 'com.themuslimman.seerah' not in top[0]:
        print('stopped')
        sys.exit(1)


def xml():
    ours()
    sh('uiautomator', 'dump', '/sdcard/uidump.xml')
    time.sleep(0.3)
    subprocess.run(['adb', '-s', dev, 'pull', '/sdcard/uidump.xml', 'uidump.xml'], capture_output=True)
    text = open('uidump.xml', encoding='utf-8', errors='ignore').read()
    if 'com.themuslimman.seerah' not in text:
        print('stopped')
        sys.exit(1)
    return text


def fields(text):
    out = []
    for node in text.split('<node '):
        bounds = re.search(r'bounds="\[(\d+),(\d+)\]\[(\d+),(\d+)\]"', node)
        if not bounds:
            continue
        x1, y1, x2, y2 = map(int, bounds.groups())
        label = re.search(r'text="([^"]*)"', node)
        desc = re.search(r'content-desc="([^"]*)"', node)
        hint = re.search(r'hint="([^"]*)"', node)
        shown = (label.group(1) if label and label.group(1) else '') or (
            desc.group(1) if desc else ''
        )
        out.append((
            shown,
            hint.group(1) if hint else '',
            (x1 + x2) // 2,
            (y1 + y2) // 2,
        ))
    return out


def tap_text(text, exact):
    for label, hint, x, y in fields(text):
        if label == exact:
            sh('input', 'tap', str(x), str(y))
            print('tap', label)
            return
    print('missing', exact)
    sys.exit(1)


def main():
    query = sys.argv[1]
    must = sys.argv[2]
    page = xml()
    tap_text(page, 'Set manually')
    time.sleep(1.4)
    page = xml()
    field = [f for f in fields(page) if f[1] == 'Search your city']
    if not field:
        print('no search field')
        sys.exit(1)
    _, _, x, y = field[0]
    sh('input', 'tap', str(x), str(y))
    time.sleep(0.4)
    ours()
    sh('input', 'text', query)
    time.sleep(1.3)
    page = xml()
    rows = fields(page)
    picked = None
    for label, hint, x, y in rows:
        if label != query:
            continue
        nearby = [n for n in rows if abs(n[3] - y) < 90 and must in n[0]]
        if nearby:
            picked = (label, x, y, nearby[0][0])
            break
    if picked:
        label, x, y, detail = picked
        sh('input', 'tap', str(x), str(y))
        print('picked', label, detail.replace('&#10;', ' | '))
        time.sleep(1.6)
        page = xml()
        print('--- now ---')
        for label, hint, x, y in fields(page):
            if label and y < 1900:
                print(y, label.replace('&#10;', ' | ')[:110])
        return
    print('no match')
    for label, hint, x, y in fields(page):
        if label:
            print(y, label[:80])
    sys.exit(1)


if __name__ == '__main__':
    main()
