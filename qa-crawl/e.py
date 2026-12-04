# usage: python e.py <device> <name> action...   actions: tap:x,y (in 432-wide shot coords) | sleep:ms | text:abc | key:KEYCODE | swipe:x1,y1,x2,y2,ms | raw:<adb shell args>
import sys,subprocess,time,io
from PIL import Image
dev,name=sys.argv[1],sys.argv[2]
def sh(*a): return subprocess.run(['adb','-s',dev,'shell',*a],capture_output=True,encoding='utf-8',errors='ignore').stdout or ''
size=sh('wm','size').strip().split()[-1]
W=int(size.split('x')[0]); F=W/432.0
def ours():
    top=[l for l in sh('dumpsys','activity','activities').splitlines() if 'topResumedActivity' in l]
    return bool(top) and 'com.themuslimman.seerah' in top[0]
for a in sys.argv[3:]:
    k,_,v=a.partition(':')
    if k=='launch':
        sh('monkey','-p','com.themuslimman.seerah','-c','android.intent.category.LAUNCHER','1'); time.sleep(float(v or 6)); continue
    if k in ('tap','dtap','text','key','swipe') and not ours():
        print('ABORT: The Muslim Man is not in front; no input sent'); name='-'; break
    if k=='tap':
        x,y=[float(n) for n in v.split(',')]; sh('input','tap',str(int(x*F)),str(int(y*F)))
        time.sleep(0.9)
    elif k=='dtap':
        x,y=[float(n) for n in v.split(',')]
        for _ in range(6): subprocess.Popen(['adb','-s',dev,'shell','input','tap',str(int(x*F)),str(int(y*F))])
        time.sleep(1.5)
    elif k=='sleep': time.sleep(int(v)/1000)
    elif k=='text': sh('input','text',v); time.sleep(0.4)
    elif k=='key': sh('input','keyevent',v); time.sleep(0.7)
    elif k=='swipe':
        x1,y1,x2,y2,ms=[float(n) for n in v.split(',')]
        sh('input','swipe',str(int(x1*F)),str(int(y1*F)),str(int(x2*F)),str(int(y2*F)),str(int(ms))); time.sleep(0.8)
    elif k=='raw': print(sh(*v.split(' ')))
if name!='-' and not ours():
    print('SKIP SHOT: another app is in front')
elif name!='-':
    raw=subprocess.run(['adb','-s',dev,'exec-out','screencap','-p'],capture_output=True).stdout
    im=Image.open(io.BytesIO(raw)).convert('RGB')
    p=r'C:\Users\abe\Documents\Websites\Seerah\qa-crawl\screens\manual\%s.png'%name
    im.resize((432,int(im.height*432/im.width)),Image.LANCZOS).save(p)
    print(p)

