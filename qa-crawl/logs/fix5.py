import io
s=io.open('e.py',encoding='utf-8').read()
s=s.replace("for a in sys.argv[3:]:\n    k,_,v=a.partition(':')","""def ours():
    top=[l for l in sh('dumpsys','activity','activities').splitlines() if 'topResumedActivity' in l]
    return bool(top) and 'com.themuslimman.seerah' in top[0]
for a in sys.argv[3:]:
    k,_,v=a.partition(':')
    if k=='launch':
        sh('monkey','-p','com.themuslimman.seerah','-c','android.intent.category.LAUNCHER','1'); time.sleep(float(v or 6)); continue
    if k in ('tap','dtap','text','key','swipe') and not ours():
        print('ABORT: The Muslim Man is not in front; no input sent'); name='-'; break""")
s=s.replace("if name!='-':","if name!='-' and not ours():\n    print('SKIP SHOT: another app is in front')\nelif name!='-':")
io.open('e.py','w',encoding='utf-8').write(s)
