import re
import sys
s = open('qa-crawl/uidump.xml', encoding='utf-8').read()
needle = sys.argv[1]
for m in re.finditer(r'content-desc="([^"]*)"[^>]*bounds="\[(\d+),(\d+)\]\[(\d+),(\d+)\]"', s):
    desc, x1, y1, x2, y2 = m.group(1), *map(int, m.group(2, 3, 4, 5))
    if needle.lower() in desc.lower():
        print((x1 + x2) // 2, (y1 + y2) // 2, desc[:80])
