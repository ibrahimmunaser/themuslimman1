import re, sys
t = open(sys.argv[1], encoding="utf-8").read()
for m in re.finditer(
    r'content-desc="(.*?)"[^>]*?bounds="\[(\d+),(\d+)\]\[(\d+),(\d+)\]"',
    t,
):
    d, a, b, c, e = m.groups()
    label = d.replace("&#10;", " | ")[:100]
    if not label:
        continue
    x1, y1, x2, y2 = map(int, (a, b, c, e))
    print(f"{(x1+x2)//2/2.5:.0f},{(y1+y2)//2/2.5:.0f}  {x2-x1}x{y2-y1}  {label}")
