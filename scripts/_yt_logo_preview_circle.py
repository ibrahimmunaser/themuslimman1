from PIL import Image, ImageDraw

SRC = r"c:\Users\abe\Documents\Websites\Seerah\seerah-mobile\seerah_app\play-store-assets\youtube_profile_picture.png"
OUT = r"c:\Users\abe\Documents\Websites\Seerah\seerah-mobile\seerah_app\play-store-assets\youtube_profile_picture_circle_preview.png"

im = Image.open(SRC).convert("RGBA")
w, h = im.size
mask = Image.new("L", (w, h), 0)
draw = ImageDraw.Draw(mask)
draw.ellipse((0, 0, w, h), fill=255)

out = Image.new("RGBA", (w, h), (255, 255, 255, 255))
out.paste(im, (0, 0), mask)
out.save(OUT)
print("Saved", OUT)
