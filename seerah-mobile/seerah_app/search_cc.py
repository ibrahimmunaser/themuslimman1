import subprocess, json, sys

queries = [
    'ytsearch50:adhan',
    'ytsearch50:athan',
    'ytsearch50:azan call to prayer',
    'ytsearch50:beautiful adhan',
    'ytsearch30:mecca azan',
    'ytsearch30:masjid al haram adhan',
    'ytsearch30:fajr adhan',
    'ytsearch30:call to prayer islam',
]

seen = {}
cc_hits = []

for q in queries:
    print('--- query:', q, file=sys.stderr)
    proc = subprocess.run(
        ['python', '-m', 'yt_dlp', q, '--dump-json', '--no-warnings', '--skip-download', '--ignore-errors'],
        capture_output=True, text=True
    )
    for line in proc.stdout.splitlines():
        line = line.strip()
        if not line:
            continue
        try:
            d = json.loads(line)
        except Exception:
            continue
        vid = d.get('id')
        if not vid or vid in seen:
            continue
        seen[vid] = d
        lic = (d.get('license') or '')
        if 'creative' in lic.lower() or lic.lower().startswith('cc'):
            cc_hits.append(d)

print('Total unique videos scanned:', len(seen), file=sys.stderr)
print('CC-licensed hits:', len(cc_hits), file=sys.stderr)

with open('cc_athan_results.json', 'w', encoding='utf-8') as f:
    json.dump([{
        'id': d.get('id'),
        'title': d.get('title'),
        'channel': d.get('channel'),
        'license': d.get('license'),
        'duration': d.get('duration'),
        'url': d.get('webpage_url'),
    } for d in cc_hits], f, ensure_ascii=False, indent=2)

print('Wrote cc_athan_results.json')
