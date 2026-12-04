import json,io
for line in io.open('sweep/layout_smoke/results.jsonl',encoding='utf-8'):
    e=json.loads(line)
    if e.get('meta'): continue
    if e['screen']=='account' and e['lang']=='en':
        for t in e['texts'][:8]: print(t)
        for t in e['taps'][:6]: print(t)
