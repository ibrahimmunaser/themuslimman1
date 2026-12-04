import re, io, os
base = r"c:\Users\abe\Documents\Websites\Seerah\seerah-mobile\seerah_app\lib"
src = io.open(os.path.join(base, "features", "tour", "tour_film.dart"), encoding="utf-8").read()
src = re.sub(r"'\s*\n\s*'", "", src)
strings = set()
for m in re.finditer(r"'((?:[^'\\\n]|\\.)*)'", src):
    s = m.group(1).replace("\\'", "'")
    if " " in s or s[:1].isupper():
        strings.add(s)
phr = ""
for f in ("salah_phrases.dart", "salah_phrases_more.dart", "salah_phrases_extra.dart"):
    phr += io.open(os.path.join(base, "l10n", f), encoding="utf-8").read()
for s in sorted(strings):
    if s.startswith(("package:", "../", "dart:")) or s.startswith("/"):
        continue
    k1 = "'" + s.replace("'", "\\'") + "'"
    k2 = '"' + s + '"'
    found = (k1 + ":" in phr) or (k2 + ":" in phr) or (k1 + " :" in phr)
    print("OK  " if found else "MISS", s[:90])
