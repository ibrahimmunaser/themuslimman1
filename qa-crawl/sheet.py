import sys
from PIL import Image
d=r'C:\Users\abe\Documents\Websites\Seerah\qa-crawl\screens\manual\\'
ims=[Image.open(d+n+'.png') for n in sys.argv[2:]]
w=324; hs=[int(i.height*w/i.width) for i in ims]
s=Image.new('RGB',(w*len(ims)+4*(len(ims)-1),max(hs)),(90,90,90))
for k,i in enumerate(ims): s.paste(i.resize((w,hs[k]),Image.LANCZOS),(k*(w+4),0))
s.save(d+sys.argv[1]+'.jpg',quality=85); print(s.size)
