"""Open Salah settings and show the country calculation method.

Sets Jakarta so Kemenag appears, then restores the phone's current GPS
location. Aborts if The Muslim Man is not the top app.
"""
import re, subprocess, sys, time

dev = 'R5CX433F8BE'


def sh(*a):
    return subprocess.run(
        ['adb', '-s', dev, 'shell', *a],
        capture_output=True, encoding='utf-8', errors='ignore',
    ).stdout or ''


def ours():
    top = [l for l in sh('dumpsys', 'activity', 'activities').splitlines() if 'topResumedActivity' in l]
    return bool(top) and 'com.themuslimman.seerah' in top[0]


def dump():
    sh('uiautomator', 'dump', '/sdcard/uidump.xml')
    time.sleep(0.3)
    subprocess.run(['adb', '-s', dev, 'pull', '/sdcard/uidump.xml', 'uidump.xml'], capture_output=True)
    return open('uidump.xml', encoding='utf-8', errors='ignore').read()


def nodes(xml):
    out = []
    for node in xml.split('<node '):
        text = re.search(r'text="([^"]*)"', node)
        desc = re.search(r'content-desc="([^"]*)"', node)
        bounds = re.search(r'bounds="\[(\d+),(\d+)\]\[(\d+),(\d+)\]"', node)
        if not bounds:
            continue
        x1, y1, x2, y2 = map(int, bounds.groups())
        label = (text.group(1) if text else '') or (desc.group(1) if desc else '')
        if label:
            out.append((label, (x1 + x2) // 2, (y1 + y2) // 2))
    return out


def tap_label(xml, label, contains=False):
    for text, x, y in nodes(xml):
        hit = label in text if contains else text == label
        if hit:
            sh('input', 'tap', str(x), str(y))
            print('tap', text, x, y, flush=True)
            return True
    print('missing', label, flush=True)
    return False


def show(xml, limit=40):
    for text, x, y in nodes(xml)[:limit]:
        print(f'  {y:4} {text}', flush=True)


def main():
    if not ours():
        sh('am', 'start', '-n', 'com.themuslimman.seerah/.MainActivity')
        time.sleep(2)
    if not ours():
        print('not our app')
        sys.exit(1)
    xml = dump()
    if not tap_label(xml, 'Settings', contains=True):
        show(xml)
        sys.exit(1)
    time.sleep(1.2)
    xml = dump()
    print('--- settings ---')
    show(xml, 60)


if __name__ == '__main__':
    main()
