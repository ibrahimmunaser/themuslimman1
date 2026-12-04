import os, re
root = r"C:\Users\abe\Documents\Websites\Seerah\seerah-mobile\seerah_app"
l10n = os.path.join(root, "lib", "l10n")
blob = ""
for fn in os.listdir(l10n):
    if fn.endswith(".dart"):
        blob += open(os.path.join(l10n, fn), encoding="utf-8").read()
salah = os.path.join(root, "lib", "features", "salah")
lits = set()
for dirpath, _, files in os.walk(salah):
    for fn in files:
        if not fn.endswith(".dart"):
            continue
        src = open(os.path.join(dirpath, fn), encoding="utf-8").read()
        for m in re.finditer(r"""(?:Text|translateSalah\(salahLang,)\s*\(?\s*'((?:\\'|[^'])*)'""", src):
            lits.add(m.group(1).replace("\\'", "'"))
        for m in re.finditer(r'''(?:Text|translateSalah\(salahLang,)\s*\(?\s*"((?:\\"|[^"])*)"''', src):
            lits.add(m.group(1))
missing = []
for s in sorted(lits):
    if len(s) < 2:
        continue
    # key present as a map key
    if f"'{s}'" not in blob and f'"{s}"' not in blob:
        missing.append(s)
print("literals", len(lits), "not in l10n", len(missing))
for s in missing:
    if len(s) > 80:
        s = s[:80] + "..."
    print(" -", s)
