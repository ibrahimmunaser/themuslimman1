# Reads a sweep's results.jsonl and writes machine findings:
#   issues.csv    one row per finding
#   summary.md    counts per check, per screen and per language
#   sheets/       contact sheets (one per screen, every language or theme)
# Usage: python analyze_sweep.py <run folder name under sweep/> [--sheets]
import csv, io, json, os, re, sys, collections

ROOT = os.path.dirname(os.path.abspath(__file__))
run = sys.argv[1]
want_sheets = '--sheets' in sys.argv
folder = os.path.join(ROOT, 'sweep', run)

entries = []
meta = None
for line in io.open(os.path.join(folder, 'results.jsonl'), encoding='utf-8'):
    line = line.strip()
    if not line:
        continue
    try:
        e = json.loads(line)
    except Exception:
        continue
    if e.get('meta'):
        meta = e
    else:
        entries.append(e)

W = meta['logicalWidth']
H = meta['logicalHeight']
LATIN_WORD = re.compile(r'[A-Za-z]{3,}')
NON_LATIN_LANGS = {'ar', 'ur', 'fa', 'hi', 'bn', 'ru', 'zh'}
RAW_KEY = re.compile(r'^[a-z]+(?:[A-Z][a-z0-9]+)+$|^[a-z]+(?:_[a-z0-9]+)+$')
PLACEHOLDER = re.compile(r'\{[a-zA-Z_]+\}|%[sd]|\$\{?[a-zA-Z_]+\}?|\bnull\b|Instance of ')
# Wording that is the same in every language on purpose.
ALLOW_SAME = re.compile(
    r'^(The Muslim Man|Black & Gold|English|Français|Deutsch|Español|Türkçe|Bahasa.*|Kiswahili|'
    r'Version .*|v?\d[\d.,:()\s%/+\-–]*|[\W\d_]+|AM|PM|OK|Email|E-mail|FAQ|PDF|Quran|Qibla|'
    r'support@.*|.*@.*\..*|https?://.*|.*themuslimman\.com.*)$', re.I)

en_texts = collections.defaultdict(set)
for e in entries:
    if e['lang'] == 'en':
        for t in e.get('texts', []):
            en_texts[(e['screen'], e['theme'])].add(t['t'])
        # A second pass on the same screen in another theme shares wording.
        for t in e.get('texts', []):
            en_texts[(e['screen'], None)].add(t['t'])

issues = []


def add(e, check, severity, detail, text=''):
    issues.append({
        'run': run, 'check': check, 'severity': severity, 'screen': e['screen'],
        'lang': e['lang'], 'theme': e['theme'], 'detail': detail, 'text': text,
        'png': e.get('png', ''),
    })


for e in entries:
    scr = e['screen']
    if e.get('captureError'):
        add(e, 'capture_error', 'info', e['captureError'])
    if e.get('openError'):
        add(e, 'open_error', 'high', e['openError'])
    for err in e.get('errors', []):
        flat = ' '.join(err.split())
        m = re.search(r'overflowed by ([\d.]+) pixels on the (\w+)', flat)
        loc = re.search(r'(\w+):file:///[^ ]*?/seerah_app/(lib/[^ :]+:\d+)', flat)
        where = loc.group(2) if loc else ''
        if m:
            add(e, 'overflow_error', 'high',
                f'{m.group(1)}px on the {m.group(2)} at {where}')
        elif 'Duplicate GlobalKey' in flat:
            add(e, 'duplicate_global_key', 'medium', flat[:300])
        elif 'HTTP request failed' in flat or 'SocketException' in flat or 'NetworkImage' in flat:
            add(e, 'image_load_error', 'medium', flat[:300])
        else:
            add(e, 'flutter_error', 'high', flat[:400])
    for o in e.get('overflows', []):
        loc = re.search(r'/seerah_app/(lib/[^ :]+:\d+)', o.get('where', ''))
        add(e, 'overflowing_box', 'high',
            f"{o.get('box','')} at {loc.group(1) if loc else o.get('where','')[:120]} "
            f"rect=({o.get('x')},{o.get('y')},{o.get('w')}x{o.get('h')})")
    is_tour = scr.startswith('tour_step')
    for t in e.get('texts', []):
        txt = t['t']
        if t.get('cut'):
            add(e, 'text_truncated', 'medium',
                f"maxLines={t.get('ml')} box={t['w']}x{t['h']} at ({t['x']},{t['y']})", txt)
        if t.get('offX'):
            add(e, 'text_off_screen', 'high',
                f"x={t['x']} w={t['w']} screen={W:.0f}", txt)
        cr = t.get('cr')
        if cr is not None and not is_tour and t.get('bgShare', 0) < 0.985:
            fs = t.get('fs') or 14
            if cr < 3.0:
                add(e, 'low_contrast', 'high',
                    f"ratio {cr} (ink #{t['fg']} on #{t['bg']}, {fs:.0f}px)", txt)
            elif cr < 4.5 and fs < 18:
                add(e, 'weak_contrast', 'low',
                    f"ratio {cr} (ink #{t['fg']} on #{t['bg']}, {fs:.0f}px)", txt)
        if RAW_KEY.match(txt.strip()):
            add(e, 'raw_key_shown', 'critical', 'looks like an untranslated key', txt)
        if PLACEHOLDER.search(txt):
            add(e, 'placeholder_shown', 'critical', 'unfilled placeholder or null on screen', txt)
        if e['lang'] != 'en' and LATIN_WORD.search(txt) and not ALLOW_SAME.match(txt.strip()):
            same = txt in en_texts.get((scr, e['theme']), ()) or txt in en_texts.get((scr, None), ())
            if same:
                add(e, 'english_on_screen', 'medium', 'identical to the English screen', txt)
            elif e['lang'] in NON_LATIN_LANGS:
                letters = sum(c.isalpha() for c in txt)
                latin = sum(c.isascii() and c.isalpha() for c in txt)
                if letters and latin / letters > 0.6 and len(LATIN_WORD.findall(txt)) >= 2:
                    add(e, 'latin_text_in_other_script', 'medium', 'mostly Latin text', txt)
    seen = set()
    for t in e.get('taps', []):
        if t['w'] <= 0 or t['h'] <= 0:
            continue
        # Only what is on screen.
        if t['x'] + t['w'] <= 0 or t['x'] >= W or t['y'] + t['h'] <= 0 or t['y'] >= H:
            continue
        small = min(t['w'], t['h'])
        key = (t.get('l'), t['w'], t['h'])
        if small < 40 and key not in seen:
            seen.add(key)
            add(e, 'small_tap_target', 'medium' if small < 32 else 'low',
                f"{t['w']}x{t['h']} at ({t['x']},{t['y']})", (t.get('l') or '').replace('\n', ' / ')[:80])

with io.open(os.path.join(folder, 'issues.csv'), 'w', encoding='utf-8-sig', newline='') as f:
    w = csv.DictWriter(f, fieldnames=['run', 'check', 'severity', 'screen', 'lang', 'theme', 'detail', 'text', 'png'])
    w.writeheader()
    w.writerows(issues)

by_check = collections.Counter(i['check'] for i in issues)
out = [f'# Sweep `{run}`', '',
       f"- Screen: {W:.0f} x {H:.0f} dp, text scale {meta['textScale']}",
       f"- States captured: {len(entries)} ({len(meta['targets'])} screens x {len(meta['langs'])} languages x {len(meta['themes'])} themes)",
       f"- States with at least one finding: {len({(i['screen'], i['lang'], i['theme']) for i in issues})}", '',
       '## Findings per check', '', '| Check | Findings | States | Screens |', '|---|---|---|---|']
for c, n in by_check.most_common():
    st = {(i['screen'], i['lang'], i['theme']) for i in issues if i['check'] == c}
    sc = {i['screen'] for i in issues if i['check'] == c}
    out.append(f'| {c} | {n} | {len(st)} | {len(sc)} |')
out += ['', '## Grouped findings', '']
grp = collections.defaultdict(lambda: {'langs': set(), 'themes': set(), 'n': 0, 'png': '', 'sev': ''})
for i in issues:
    detail = i['detail']
    if i['check'] in ('text_truncated', 'small_tap_target', 'text_off_screen', 'overflowing_box'):
        detail = re.sub(r'at \(\-?\d+,\-?\d+\)|rect=\([^)]*\)|box=\d+x\d+', '', detail).strip()
    if i['check'] in ('low_contrast', 'weak_contrast'):
        detail = re.sub(r'ratio [\d.]+', 'ratio', detail)
    text = i['text'] if i['check'] not in ('text_truncated',) or i['lang'] == 'en' else i['text']
    k = (i['check'], i['screen'], detail if i['check'] not in ('english_on_screen',) else '', text[:90])
    g = grp[k]
    g['langs'].add(i['lang']); g['themes'].add(i['theme']); g['n'] += 1
    g['png'] = g['png'] or i['png']; g['sev'] = i['severity']
rows = sorted(grp.items(), key=lambda kv: (kv[0][0], kv[0][1], -kv[1]['n']))
out += ['| Check | Screen | Detail | Text | Languages | Themes | Example |', '|---|---|---|---|---|---|---|']
for (check, screen, detail, text), g in rows:
    langs = ','.join(sorted(g['langs'])) if len(g['langs']) < 15 else 'all 15'
    themes = ','.join(sorted(g['themes'])) if len(g['themes']) < 4 else f"{len(g['themes'])} themes"
    out.append(f"| {check} | {screen} | {detail.replace('|','/')[:150]} | {text.replace('|','/').replace(chr(10),' ')[:90]} | {langs} | {themes} | {g['png']} |")
io.open(os.path.join(folder, 'summary.md'), 'w', encoding='utf-8').write('\n'.join(out) + '\n')
print(run, 'states', len(entries), 'issues', len(issues))
for c, n in by_check.most_common():
    print('  ', c, n)

if want_sheets:
    from PIL import Image, ImageDraw
    sheets = os.path.join(folder, 'sheets')
    os.makedirs(sheets, exist_ok=True)
    by_screen = collections.defaultdict(list)
    for e in entries:
        if e.get('png'):
            by_screen[e['screen']].append(e)
    for screen, es in by_screen.items():
        ims = []
        for e in es:
            p = os.path.join(folder, e['png'])
            if os.path.exists(p):
                ims.append((f"{e['lang']} {e['theme']}", Image.open(p).convert('RGB')))
        if not ims:
            continue
        tw = 216
        th = int(ims[0][1].height * tw / ims[0][1].width)
        cols = 8 if len(ims) > 10 else len(ims)
        rows_n = (len(ims) + cols - 1) // cols
        sheet = Image.new('RGB', (cols * (tw + 4), rows_n * (th + 18)), (40, 40, 40))
        d = ImageDraw.Draw(sheet)
        for n, (label, im) in enumerate(ims):
            x = (n % cols) * (tw + 4)
            y = (n // cols) * (th + 18)
            sheet.paste(im.resize((tw, th), Image.LANCZOS), (x, y + 16))
            d.text((x + 3, y + 2), label, fill=(255, 255, 255))
        sheet.save(os.path.join(sheets, f'{screen}.jpg'), quality=82)
    print('sheets written', len(by_screen))
