import json, sys, subprocess, os
sys.stdout.reconfigure(encoding='utf8')
root = r'C:\Users\abe\Documents\Websites\Seerah'
lang, part, field, n = sys.argv[1], sys.argv[2], sys.argv[3], int(sys.argv[4])
js = f"import {{ PART_CONTENT }} from 'file:///{root.replace(os.sep,'/')}/lib/part-content-data.ts';process.stdout.write(PART_CONTENT[{part}]['{field}']);"
open(root + r'\qa-crawl\_en.mjs', 'w', encoding='utf8').write(js)
en = subprocess.run(['node', '--experimental-strip-types', root + r'\qa-crawl\_en.mjs'], capture_output=True, cwd=root).stdout.decode('utf8')
nu = json.load(open(rf'{root}\data\i18n\{lang}.json', encoding='utf8'))['parts'][part][field]
old = json.load(open(rf'{root}\seerah-mobile\seerah_app\build\old_i18n\{lang}.json', encoding='utf8'))['parts'][part][field]
for name, t in (('EN', en), ('NEW', nu), ('OLD', old)):
    print('=====', name)
    for l in t.split('\n')[:n]:
        print(repr(l[:260]))
