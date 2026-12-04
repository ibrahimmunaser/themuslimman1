import re, sys
xml = open(sys.argv[1], encoding="utf-8").read()
for m in re.finditer(r'<node [^>]*bounds="\[(\d+),(\d+)\]\[(\d+),(\d+)\]"[^>]*>', xml):
    pass
# attributes can be in any order; split nodes
for node in xml.split("<node ")[1:]:
    desc = re.search(r'content-desc="([^"]*)"', node)
    text = re.search(r'text="([^"]*)"', node)
    bounds = re.search(r'bounds="\[(\d+),(\d+)\]\[(\d+),(\d+)\]"', node)
    click = 'clickable="true"' in node[:400]
    label = (desc.group(1) if desc else "") or (text.group(1) if text else "")
    if not label:
        continue
    if True:
        x1, y1, x2, y2 = map(int, bounds.groups())
        cx, cy = (x1 + x2) // 2, (y1 + y2) // 2
        print(f"{cx * 432 // 1080:4},{cy * 432 // 1080:4}  {x2-x1}x{y2-y1}  click={click}  {label[:80]}")
