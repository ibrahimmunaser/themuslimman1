import re
import sys

path = sys.argv[1]
text = open(path, encoding="utf-8").read()
for desc, x1, y1, x2, y2 in re.findall(
    r'content-desc="([^"]*)"[^>]*bounds="\[(\d+),(\d+)\]\[(\d+),(\d+)\]"',
    text,
):
    if desc:
        print(f"{x1},{y1}-{x2},{y2}  {desc.replace('&#10;', ' | ')}")
