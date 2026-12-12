import json, sys, re
sys.stdout.reconfigure(encoding='utf8')
lang, part = sys.argv[1], sys.argv[2]
d = json.load(open(rf'C:\Users\abe\Documents\Websites\Seerah\data\i18n\{lang}.json', encoding='utf8'))['parts'][part]
for k in ['briefingText', 'statementOfFactsText', 'studyGuideText']:
    for i, l in enumerate((d.get(k) or '').split('\n')):
        letters = re.findall(r'[A-Za-z]', l)
        cjk = re.findall(r'[\u4e00-\u9fff]', l)
        if lang == 'zh' and len(letters) > 25 and len(cjk) < 3:
            print(k[:3], i, l[:240])
        if lang != 'zh' and len(letters) > 60 and re.search(r'\b(the|and|of|was|were|his|their)\b', l):
            print(k[:3], i, l[:240])
