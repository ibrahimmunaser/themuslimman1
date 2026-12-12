from PIL import Image

im = Image.open(r"c:\Users\abe\Documents\Websites\Seerah\qa-crawl\overflow-now.png").convert("RGB")
w, h = im.size
px = im.load()

# Flutter overflow stripes are bright yellow next to black.
yellow_rows = []
for y in range(1400, 2200):
    yellow = 0
    black = 0
    redish = 0
    for x in range(0, w, 2):
        r, g, b = px[x, y]
        if r > 220 and g > 180 and b < 80:
            yellow += 1
        if r < 30 and g < 30 and b < 30:
            black += 1
        if r > 180 and g < 80 and b < 80:
            redish += 1
    if yellow > 8:
        yellow_rows.append((y, yellow, black, redish))

print("yellow rows", len(yellow_rows))
for row in yellow_rows[:40]:
    print(row)

# Crop the last prayer row area so it can be inspected.
im.crop((20, 1750, 1060, 2140)).save(
    r"c:\Users\abe\Documents\Websites\Seerah\qa-crawl\overflow-bottom.png"
)
print("saved crop")
