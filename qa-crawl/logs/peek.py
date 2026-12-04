import json,io
for line in io.open('sweep/layout_smoke/results.jsonl',encoding='utf-8'):
    e=json.loads(line)
    if e.get('meta'): print(e); continue
    t=e.get('texts',[])
    print(e['screen'],e['lang'],e['location'],'texts',len(t),'taps',len(e.get('taps',[])),'err',len(e['errors']),'cut',sum(1 for x in t if x.get('cut')),'lowcr',[ (x['t'][:20],x['cr']) for x in t if x.get('cr',99)<3][:4], e.get('captureError'))
    for er in e['errors'][:2]: print('   ERR',er[:300].replace('\n',' | '))
