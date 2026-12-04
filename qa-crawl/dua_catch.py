import subprocess, time, io
from PIL import Image
dev = 'R5CX433F8BE'
out = r'C:\Users\abe\Documents\Websites\Seerah\qa-crawl\screens\manual'
def sh(*a):
    return subprocess.run(['adb','-s',dev,'shell',*a],capture_output=True)
top = subprocess.run(['adb','-s',dev,'shell','dumpsys','activity','activities'],capture_output=True,encoding='utf-8',errors='ignore').stdout
if 'com.themuslimman.seerah' not in top:
    raise SystemExit('ABORT')
sh('input','tap','870','920')
time.sleep(1.55)
raw = subprocess.run(['adb','-s',dev,'exec-out','screencap','-p'],capture_output=True).stdout
im = Image.open(io.BytesIO(raw)).convert('RGB')
im.resize((432, int(im.height*432/im.width)), Image.LANCZOS).save(out + r'\dua_suggested2.png')
print('ok', im.size)
