"""python preview_run.py LANG MODE PART[,PART]   (MODE new|old)
Sets the course language, opens Read tab for each part, scrolls to the end,
saves screenshots + text lines to preview/ and prints raw-markup suspects."""
import re, subprocess, sys, time
from pathlib import Path
sys.path.insert(0, r'C:\Users\abe\Documents\Websites\Seerah\qa-crawl')
import walk
from walk import adb, tap_xy, snapshot, swipe

OUT = Path(r'C:\Users\abe\Documents\Websites\Seerah\qa-crawl\preview'); OUT.mkdir(exist_ok=True)
PKG = walk.PKG

SUS = [
    ('table-pipe', re.compile(r'\|')),
    ('heading-hash', re.compile(r'(^|\s)[#＃]{1,4}(\s|\S)')),
    ('bold-star', re.compile(r'\*\*|(?<!\w)\*(?!\s)\w')),
    ('bullet-dash', re.compile(r'(^|[.:;!?。)”])\s*-\s+\S')),
    ('quote-gt', re.compile(r'^>')),
]

def set_lang(lang):
    import setlang
    return setlang.set_lang(lang)

def open_read(first=True):
    tap_xy(285, 1147, wait=4)

def scroll_collect(tag, maxpages=80):
    seen, pages = [], 0
    stall = 0
    for k in range(maxpages):
        r = adb('exec-out', 'screencap', '-p')
        (OUT / f'{tag}_{k:02d}.png').write_bytes(r.stdout)
        lines, _ = snapshot()
        new = [l for l in lines if l not in seen]
        seen.extend(new)
        if not new:
            stall += 1
            if stall >= 2: break
        else:
            stall = 0
        swipe(up=True)
        pages = k
    return seen, pages

def main():
    lang, mode, parts = sys.argv[1], sys.argv[2], [int(x) for x in sys.argv[3].split(',')]
    Path(r'C:\Users\abe\Documents\Websites\Seerah\qa-crawl\mock_mode.txt').write_text(mode)
    set_lang(lang)
    adb('shell', 'am', 'start', '-n', f'{PKG}/.MainActivity'); time.sleep(9)
    walk.ensure_app()
    tabx = 324 if lang in ('ur', 'fa') else 756   # tab bar is mirrored in RTL
    for _ in range(2): tap_xy(tabx, 2115, wait=2)
    time.sleep(2)
    _, nodes = snapshot()
    big = [n for n in nodes if n['clickable'] and n['box'][2]-n['box'][0] >= 900 and 1200 < n['box'][1] < 1900]
    big.sort(key=lambda n: n['box'][1])
    b = big[0]['box']
    tap_xy((b[0]+b[2])//2, (b[1]+b[3])//2, wait=5)            # free part 15
    cur = 15
    def hub_nodes():
        for _ in range(6):
            _, nodes = snapshot()
            cl = [n for n in nodes if n['clickable'] and n['box'][3] < 2060]
            tiles = sorted([n for n in cl if n['box'][1] < 1750 and n['box'][2]-n['box'][0] > 400], key=lambda n: (n['box'][1], n['box'][0]))
            nav = sorted([n for n in cl if n['box'][1] > 1800], key=lambda n: n['box'][0])
            if len(tiles) >= 4 and len(nav) >= 2: return tiles, nav
            time.sleep(1.5)
        (OUT / f'FAIL_{lang}.png').write_bytes(adb('exec-out', 'screencap', '-p').stdout)
        print('nodes:', [(n['label'][:20], n['box']) for n in nodes if n['clickable']])
        raise SystemExit('hub not found')
    def center(n): b = n['box']; return (b[0]+b[2])//2, (b[1]+b[3])//2
    for p in parts:
        while cur != p:
            tiles, nav = hub_nodes()
            n = nav[-1] if p > cur else nav[0]
            tap_xy(*center(n), wait=4); cur += 1 if p > cur else -1
        tiles, nav = hub_nodes()
        read = [t for t in tiles if center(t)[0] < 540 and 900 <= t['box'][1] <= 1100][0]
        tap_xy(*center(read), wait=4)
        tag = f'{lang}_{mode}_{p}'
        lines, pages = scroll_collect(tag)
        (OUT / f'{tag}.txt').write_text('\n'.join(lines), encoding='utf8')
        flags = []
        for l in lines:
            if 'Tab ' in l and ' dari 5' in l: continue
            for name, rx in SUS:
                if rx.search(l): flags.append((name, l[:140]))
        print(f'== {tag}: {len(lines)} lines, {pages+1} pages, {len(flags)} suspects')
        for n, l in flags[:12]: print(f'   [{n}] {l}')
        adb('shell', 'input', 'keyevent', '4'); time.sleep(1.5)

if __name__ == '__main__':
    sys.stdout.reconfigure(encoding='utf-8')
    main()



