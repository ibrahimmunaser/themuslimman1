from PIL import Image

p = r"c:\Users\abe\Documents\Websites\Seerah\seerah-mobile\seerah_app\ios\Runner\Assets.xcassets\AppIcon.appiconset\Icon-App-1024x1024@1x.png"
im = Image.open(p)
print("mode", im.mode, "size", im.size)
rgba = im.convert("RGBA")
print("extrema", rgba.getextrema())

# Find bbox of "logo" content: pixels that are not near-black (background)
import numpy as np
arr = np.array(rgba)
r, g, b, a = arr[...,0].astype(int), arr[...,1].astype(int), arr[...,2].astype(int), arr[...,3].astype(int)
# background is black; logo is gold (high r/g, low b) - threshold on brightness
brightness = (r + g + b)
mask = brightness > 30  # not pure black
ys, xs = np.where(mask)
print("bbox of non-black content: x", xs.min(), xs.max(), "y", ys.min(), ys.max())
print("image size", im.size)
