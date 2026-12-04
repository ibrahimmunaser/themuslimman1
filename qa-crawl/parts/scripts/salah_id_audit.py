"""Indonesian coverage for Salah phrase tables. id is index 6."""
import re, os
ROOT = r"C:\Users\abe\Documents\Websites\Seerah\seerah-mobile\seerah_app\lib\l10n"
files = ["salah_phrases.dart", "salah_phrases_extra.dart", "salah_phrases_more.dart"]
ID = 6

def strings_in(src):
    """Yield (key, list of translation strings) from 'key': [ ... ],"""
    # very small dart string lexer
    i = 0
    n = len(src)
    def skip_ws(j):
        while j < n and src[j] in " \t\r\n":
            j += 1
        return j
    def read_sq(j):
        assert src[j] == "'"
        j += 1
        out = []
        while j < n:
            c = src[j]
            if c == "\\":
                out.append(src[j:j+2])
                j += 2
                continue
            if c == "'":
                return "".join(out), j+1
            out.append(c)
            j += 1
        raise RuntimeError("unterminated")
    while True:
        m = re.search(r"\n  '([^'\\]*(?:\\.[^'\\]*)*)': \[", src[i:])
        if not m:
            break
        key = m.group(1).encode().decode("unicode_escape") if "\\" in m.group(1) else m.group(1)
        j = i + m.end()
        vals = []
        while True:
            j = skip_ws(j)
            if j >= n:
                break
            if src[j] == "]":
                break
            if src[j] == "'":
                s, j = read_sq(j)
                vals.append(s)
                j = skip_ws(j)
                if j < n and src[j] == ",":
                    j += 1
                continue
            break
        yield key, vals
        i = j

allp = {}
for fn in files:
    src = open(os.path.join(ROOT, fn), encoding="utf-8").read()
    for k, vals in strings_in(src):
        allp[k] = vals

print("phrases", len(allp))
same = []
short = []
for k, vals in allp.items():
    if len(vals) <= ID:
        short.append((k, len(vals)))
        continue
    idv = vals[ID]
    if idv.strip() == k.strip():
        same.append(k)

print("identical to English", len(same))
for k in same:
    print(" SAME:", k[:140])
print("short lists", len(short))
for k, n in short[:20]:
    print(" SHORT", n, k[:80])

# notification strings
keys = [
    "Allah Is Calling",
    "Pray Now",
    "Decline",
    "Your Salah Reminder",
    "You have not answered yet",
    "Salah",
    "Settings",
    "Next Prayer",
    "remaining",
    "Qibla",
    "Today",
    "Full-screen takeover",
    "Prayer time",
]
print("\n-- samples --")
for k in keys:
    vals = allp.get(k)
    print(f"{k!r} -> {None if not vals or len(vals)<=ID else vals[ID]!r}")
