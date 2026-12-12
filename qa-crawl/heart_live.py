import subprocess, time, sys

D = ['adb', '-s', 'R5CX433F8BE']
OUT = r'c:\Users\abe\Documents\Websites\Seerah\qa-crawl'


def sh(*a):
    return subprocess.run(D + ['shell'] + list(a), capture_output=True, text=True).stdout


def top_ok():
    return 'com.themuslimman.seerah' in sh('dumpsys', 'activity', 'activities', '|', 'grep', 'ResumedActivity')


def shot(name):
    png = subprocess.run(D + ['exec-out', 'screencap', '-p'], capture_output=True).stdout
    open(OUT + '\\' + name, 'wb').write(png)


def tap(x, y):
    if not top_ok():
        print('NOT ON TOP'); sys.exit(1)
    sh('input', 'tap', str(x), str(y))


sh('am', 'force-stop', 'com.themuslimman.seerah')
sh('am', 'start', '-n', 'com.themuslimman.seerah/.MainActivity')
time.sleep(7)
tap(540, 2115); time.sleep(2)
tap(540, 629); time.sleep(2)
shot('live-list.png')
tap(540, 700); time.sleep(3.5)
shot('live-heart-1.png')
time.sleep(1.5)
shot('live-heart-2.png')
sh('input', 'keyevent', '4')
time.sleep(1.5)
shot('live-after.png')
print('top ok', top_ok())
