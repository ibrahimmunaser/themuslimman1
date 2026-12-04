import sys,subprocess,io
from PIL import Image
dev,name=sys.argv[1],sys.argv[2]
raw=subprocess.run(['adb','-s',dev,'exec-out','screencap','-p'],capture_output=True).stdout
im=Image.open(io.BytesIO(raw)).convert('RGB')
p=r'C:\Users\abe\Documents\Websites\Seerah\qa-crawl\screens\manual\%s.png'%name
w=int(sys.argv[3]) if len(sys.argv)>3 else 432
im.resize((w,int(im.height*w/im.width)),Image.LANCZOS).save(p)
print(p, im.size)
