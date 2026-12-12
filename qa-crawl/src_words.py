import re, glob, collections
root = r"C:\Users\abe\Documents\Websites\Seerah\seerah-mobile\seerah_app\lib"
c = collections.Counter()
ex = {}
for f in glob.glob(root + r"\features\dua_library\**\*.dart", recursive=True):
    t = open(f, encoding="utf-8").read()
    for m in re.finditer(r"source:\s*(?:'((?:\\'|[^'])*)'|\"([^\"]*)\")", t):
        s = m.group(1) or m.group(2)
        s = re.sub(r"Sahih al-Bukhari|Sahih Muslim|Jami' at-Tirmidhi|Sunan Abi Dawud|Sunan an-Nasa'i|Sunan Ibn Majah|Al-Adab al-Mufrad|Hisn al-Muslim|Qur.an", "", s)
        s = re.sub(r"\(narrated by [^)]*\)", "", s)
        for w in re.findall(r"[A-Za-z]{3,}", s):
            c[w.lower()] += 1
            ex.setdefault(w.lower(), m.group(1) or m.group(2))
for w, n in c.most_common(60):
    print(n, w, "|", ex[w][:90])
