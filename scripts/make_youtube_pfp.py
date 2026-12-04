"""
Build an HD YouTube profile picture from the existing "The Muslim Man" logo icon.

YouTube displays channel icons as a CIRCLE. The current master icon
(Icon-App-1024x1024@1x.png) is drawn nearly edge-to-edge (designed for a
square/rounded-square app icon mask), so uploading it as-is to YouTube would
clip the book's side spines and the dome peak.

This script:
  1. Loads the master 1024x1024 icon (gold logo on black).
  2. Finds the tight bounding box of the actual artwork.
  3. Re-centers it on a larger black square canvas, scaled down just enough
     that the whole mark sits safely inside YouTube's circular crop.
  4. Upscales with high-quality resampling to a crisp HD resolution.
"""

import numpy as np
from PIL import Image

SRC = r"c:\Users\abe\Documents\Websites\Seerah\seerah-mobile\seerah_app\ios\Runner\Assets.xcassets\AppIcon.appiconset\Icon-App-1024x1024@1x.png"
OUT = r"c:\Users\abe\Documents\Websites\Seerah\seerah-mobile\seerah_app\play-store-assets\youtube_profile_picture.png"

CANVAS = 2048          # final HD square size
SAFE_RADIUS_FRAC = 0.40  # fraction of canvas size used as circumscribing radius for the artwork (0.5 = touches crop edge)

im = Image.open(SRC).convert("RGB")
arr = np.array(im)
brightness = arr[..., 0].astype(int) + arr[..., 1].astype(int) + arr[..., 2].astype(int)
mask = brightness > 30
ys, xs = np.where(mask)
x0, x1, y0, y1 = xs.min(), xs.max(), ys.min(), ys.max()

# Crop tight to the artwork with a hair of breathing room
pad = 4
x0, y0 = max(x0 - pad, 0), max(y0 - pad, 0)
x1, y1 = min(x1 + pad, im.width - 1), min(y1 + pad, im.height - 1)
cropped = im.crop((x0, y0, x1 + 1, y1 + 1))
cw, ch = cropped.size

# Compute the circumscribing radius of the artwork around ITS OWN center,
# using actual foreground pixels (not just the bbox) for accuracy.
sub_mask = mask[y0:y1 + 1, x0:x1 + 1]
cys, cxs = np.where(sub_mask)
cx_center, cy_center = cw / 2.0, ch / 2.0
dists = np.sqrt((cxs - cx_center) ** 2 + (cys - cy_center) ** 2)
artwork_radius_px = dists.max()

# Scale so that artwork_radius_px -> SAFE_RADIUS_FRAC * CANVAS
scale = (SAFE_RADIUS_FRAC * CANVAS) / artwork_radius_px
new_w, new_h = max(1, round(cw * scale)), max(1, round(ch * scale))

# Upscale with LANCZOS for crisp HD result (source is already decent res, this
# keeps edges clean rather than introducing blur).
resized = cropped.resize((new_w, new_h), Image.LANCZOS)

canvas = Image.new("RGB", (CANVAS, CANVAS), (0, 0, 0))
paste_x = (CANVAS - new_w) // 2
paste_y = (CANVAS - new_h) // 2
canvas.paste(resized, (paste_x, paste_y))

canvas.save(OUT, format="PNG")
print("Saved:", OUT)
print("Artwork original bbox:", (x0, y0, x1, y1), "size", (cw, ch))
print("Scale applied:", round(scale, 4), "-> new size", (new_w, new_h))
print("Final canvas:", (CANVAS, CANVAS))
