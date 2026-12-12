"""Tiles audit screenshots into one labelled contact sheet.

Usage: python tool/contact_sheet.py OUT.png COLS file1.png file2.png ...
"""
import os
import sys

from PIL import Image, ImageDraw

out, cols, files = sys.argv[1], int(sys.argv[2]), sys.argv[3:]
imgs = [(os.path.basename(f), Image.open(f).convert('RGB')) for f in files]
w = max(i.width for _, i in imgs)
h = max(i.height for _, i in imgs)
label = 16
rows = (len(imgs) + cols - 1) // cols
sheet = Image.new('RGB', (cols * (w + 4), rows * (h + label + 4)), (60, 60, 60))
d = ImageDraw.Draw(sheet)
for n, (name, im) in enumerate(imgs):
    x = (n % cols) * (w + 4)
    y = (n // cols) * (h + label + 4)
    d.text((x + 2, y + 2), name[:60], fill=(255, 255, 0))
    sheet.paste(im, (x, y + label))
sheet.save(out)
print(out, sheet.size)
