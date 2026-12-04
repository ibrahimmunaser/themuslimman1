# -*- coding: utf-8 -*-
import re
import sys
s = open('qa-crawl/uidump.xml', encoding='utf-8').read()
descs = re.findall(
    r'content-desc="([^"]+)"[^>]*bounds="\[(\d+),(\d+)\]\[(\d+),(\d+)\]"',
    s,
)
needle = sys.argv[1].lower() if len(sys.argv) > 1 else ''
for d, x1, y1, x2, y2 in descs:
    t = d.replace('&#10;', ' | ')
    if not needle or needle in t.lower():
        print('%s,%s %s' % (x1, y1, t[:140]))
