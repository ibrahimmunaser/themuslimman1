from PIL import Image, ImageDraw
import os
d = r'C:\Users\abe\Documents\Websites\Seerah\qa-crawl\screens\manual'
import glob
total = len(glob.glob(os.path.join(d, 'film_[0-9]*.png')))
frames = list(range(0, total, max(1, total // 60)))[:60]
W, H = 300, 650
for s in range(0, len(frames), 12):
    chunk = frames[s:s + 12]
    sheet = Image.new('RGB', (W * 6, H * 2), 'white')
    for j, n in enumerate(chunk):
        im = Image.open(os.path.join(d, 'film_%02d.png' % n)).resize((W, H))
        ImageDraw.Draw(im).text((4, 4), str(n), fill='red')
        sheet.paste(im, ((j % 6) * W, (j // 6) * H))
    sheet.save(os.path.join(d, 'sheet_%d.png' % (s // 12)))
