import json, glob, sys
sys.stdout.reconfigure(encoding='utf8')
R = r'C:\Users\abe\Documents\Websites\Seerah'
PRE = {'bn': 'নির্বাহী সারাংশ', 'de': 'Zusammenfassung', 'es': 'Resumen ejecutivo', 'fa': 'خلاصه اجرایی',
       'hi': 'कार्यकारी सारांश', 'id': 'Ringkasan Eksekutif', 'ms': 'Ringkasan Eksekutif', 'ru': 'Управляющее резюме',
       'sw': 'Muhtasari Mtendaji', 'tr': 'Yönetici Özeti', 'ur': 'ایگزیکٹو خلاصہ', 'zh': '执行摘要'}
apply = '--apply' in sys.argv
n = 0
for f in sorted(glob.glob(R + r'\data\i18n\*.json')):
    lang = f[-7:-5]
    d = json.load(open(f, encoding='utf8'))
    pre = '## ' + PRE[lang]
    ch = False
    for pn, p in d['parts'].items():
        for k in ['briefingText', 'statementOfFactsText', 'studyGuideText']:
            t = p.get(k)
            if not t:
                continue
            L = t.split('\n')
            out = []
            c = False
            for l in L:
                if l.startswith(pre) and len(l) > len(pre) + 3 and not l[len(pre)].isspace():
                    rest = l[len(pre):]
                    # only treat as glued if the remainder is a paragraph (starts directly, no separator)
                    out += [pre, '', rest]
                    c = True
                    n += 1
                    print(lang, pn, k[:3], repr(rest[:50]))
                else:
                    out.append(l)
            if c and apply:
                p[k] = '\n'.join(out)
                ch = True
    if ch and apply:
        json.dump(d, open(f, 'w', encoding='utf8', newline=''), ensure_ascii=False, separators=(',', ':'))
print('total', n)
