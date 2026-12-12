import glob, os
root = r"C:\Users\abe\Documents\Websites\Seerah\seerah-mobile\seerah_app"
p = root + r"\assets\i18n\id.json"
t = open(p, encoding="utf-8", newline="").read()
n = t.count("yang diperpanjang secara otomatis yang diperpanjang kecuali")
t = t.replace("yang diperpanjang secara otomatis yang diperpanjang kecuali", "yang diperpanjang secara otomatis kecuali")
open(p, "w", encoding="utf-8", newline="").write(t)
print("subscription dup fixed", n)

# where does the stray "##IV." live?
for base in (root + r"\assets", r"C:\Users\abe\Documents\Websites\Seerah\data"):
    for f in glob.glob(base + r"\**\*", recursive=True):
        if os.path.isfile(f) and f.endswith((".json", ".dart", ".txt")) and "id" in os.path.basename(f).lower():
            try:
                s = open(f, encoding="utf-8").read()
            except Exception:
                continue
            c = s.count("##IV") + s.count("## IV")
            if c:
                print(f, c)
