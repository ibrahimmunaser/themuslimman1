import re, sys
sys.stdout.reconfigure(encoding='utf8')
APP = r'C:\Users\abe\Documents\Websites\Seerah\seerah-mobile\seerah_app\lib\l10n'

WORDS = [
    (r'Dzikir', 'Zikir'), (r'dzikir', 'zikir'),
    (r'Adzan', 'Azan'), (r'adzan', 'azan'),
    (r'Bertaubat', 'Bertobat'), (r'bertaubat', 'bertobat'),
    (r'Taubat', 'Tobat'), (r'taubat', 'tobat'),
    (r'Hutang', 'Utang'), (r'hutang', 'utang'),
    (r'Aamiin', 'Amin'),
]

def conv(s):
    for a, b in WORDS:
        s = s.replace(a, b)
    return s

def edit(fname, lines_1based=None, id_segment=False):
    p = f'{APP}\\{fname}'
    raw = open(p, 'rb').read().decode('utf8')
    parts = raw.split('\n')
    n = 0
    for i, line in enumerate(parts):
        if lines_1based is not None and (i + 1) not in lines_1based:
            continue
        if id_segment:
            new = re.sub(r"('id': ')((?:[^'\\]|\\.)*)(')", lambda m: m.group(1) + conv(m.group(2)) + m.group(3), line)
        else:
            new = conv(line)
        if new != line:
            parts[i] = new
            n += 1
            print(fname, i + 1, '|', new.strip()[:110])
    open(p, 'wb').write('\n'.join(parts).encode('utf8'))
    return n

edit('app_strings.dart', {5138, 5155, 5258, 5727})
edit('dua_composed_phrases.dart', {189, 191})
edit('dua_taxonomy_strings.dart', id_segment=True)
edit('salah_phrases_extra.dart', {62, 593, 2634, 2992, 3008, 3024, 4341, 4421, 4437})
