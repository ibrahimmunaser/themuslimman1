import json, glob, sys, re
sys.stdout.reconfigure(encoding='utf8')
R = r'C:\Users\abe\Documents\Websites\Seerah'
tot = 0
for f in sorted(glob.glob(R + r'\data\i18n\*.json')):
    d = json.load(open(f, encoding='utf8'))['parts']
    lang = f[-7:-5]
    for pn, p in d.items():
        for k in ['briefingText', 'statementOfFactsText', 'studyGuideText']:
            for i, l in enumerate((p.get(k) or '').split('\n')):
                if re.match(r'^#{1,3} ', l):
                    glued = bool(re.search(r'[a-zа-яäöüçğışñéáíóú][A-ZА-ЯÄÖÜÇĞİŞÑÉÁÍÓÚ]', l)) or len(l) > 140
                    if glued:
                        tot += 1
                        print(lang, pn, k[:3], i, l[:150])
print('total', tot)
