"""Show Jakarta switching to Kemenag, then restore Dearborn."""
import re, subprocess, sys, time

dev = 'R5CX433F8BE'


def sh(*a):
    return subprocess.run(
        ['adb', '-s', dev, 'shell', *a],
        capture_output=True, encoding='utf-8', errors='ignore',
    ).stdout or ''


def ours():
    top = [l for l in sh('dumpsys', 'activity', 'activities').splitlines() if 'topResumedActivity' in l]
    ok = bool(top) and 'com.themuslimman.seerah' in top[0]
    if not ok:
        print('STOPPED, another app is in front')
        print(top[:2])
        sys.exit(1)
    return True


def dump():
    ours()
    sh('uiautomator', 'dump', '/sdcard/uidump.xml')
    time.sleep(0.25)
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
            out.append((label, (x1 + x2) // 2, (y1 + y2) // 2, y1, y2))
    return out


def tap(xml, pred, what):
    for text, x, y, y1, y2 in nodes(xml):
        if pred(text):
            sh('input', 'tap', str(x), str(y))
            print('tap', text.replace('&#10;', ' | '), x, y, flush=True)
            return True
    print('missing', what, flush=True)
    for text, x, y, y1, y2 in nodes(xml):
        print(' ', y, text.replace('&#10;', ' | '), flush=True)
    sys.exit(1)


def main():
    step = sys.argv[1] if len(sys.argv) > 1 else 'jakarta'
    xml = dump()
    if step == 'jakarta':
        tap(xml, lambda t: t == 'Set manually', 'Set manually')
        time.sleep(1.5)
        xml = dump()
        tap(xml, lambda t: 'Search your city' in t or 'Search City' in t, 'search')
        time.sleep(0.4)
        sh('input', 'text', 'Jakarta')
        time.sleep(1.2)
        xml = dump()
        tap(
            xml,
            lambda t: t.startswith('Jakarta') and 'Indonesia' in t,
            'Jakarta, Indonesia',
        )
        time.sleep(1.5)
        xml = dump()
        print('--- after Jakarta ---')
        for text, x, y, y1, y2 in nodes(xml):
            if y < 1900:
                print(' ', y, text.replace('&#10;', ' | '), flush=True)
    elif step == 'times':
        tap(xml, lambda t: t.startswith('Salah'), 'Salah tab')
        time.sleep(1.2)
        xml = dump()
        print('--- salah ---')
        for text, x, y, y1, y2 in nodes(xml):
            print(' ', y, text.replace('&#10;', ' | '), flush=True)
    elif step == 'restore':
        if not any(t.startswith('Settings') or t == 'Set manually' for t, *_ in [(n[0],) for n in nodes(xml)]):
            pass
        if not any('Set manually' == n[0] for n in nodes(xml)):
            tap(xml, lambda t: 'Settings' in t, 'Settings')
            time.sleep(1.2)
            xml = dump()
        tap(xml, lambda t: t == 'Set manually', 'Set manually')
        time.sleep(1.2)
        xml = dump()
        tap(xml, lambda t: 'Search your city' in t or 'Search City' in t, 'search')
        time.sleep(0.4)
        sh('input', 'text', 'Dearborn')
        time.sleep(1.2)
        xml = dump()
        tap(
            xml,
            lambda t: t.startswith('Dearborn') and 'Michigan' in t and 'United States' in t,
            'Dearborn, Michigan',
        )
        time.sleep(1.5)
        xml = dump()
        print('--- restored ---')
        for text, x, y, y1, y2 in nodes(xml):
            if y < 1900:
                print(' ', y, text.replace('&#10;', ' | '), flush=True)


if __name__ == '__main__':
    main()
