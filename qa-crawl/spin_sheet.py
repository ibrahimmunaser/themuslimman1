from pathlib import Path
from PIL import Image

test = Path(r"c:\Users\abe\Documents\Websites\Seerah\seerah-mobile\seerah_app\test")
names = [700, 850, 1000, 1150, 1300, 2600]
sheet = Image.new("RGB", (360 * 3, 440 * 2))
for i, n in enumerate(names):
    img = Image.open(test / f"tmp_spin_{n}.png").convert("RGB")
    sheet.paste(img.crop((0, 130, 360, 570)), ((i % 3) * 360, (i // 3) * 440))
sheet.save(r"c:\Users\abe\Documents\Websites\Seerah\qa-crawl\spin-sheet.png")
print("saved")
