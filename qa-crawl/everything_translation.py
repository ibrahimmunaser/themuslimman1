import subprocess, time

D = ['adb', '-s', 'R5CX433F8BE']
OUT = r'c:\Users\abe\Documents\Websites\Seerah\qa-crawl'


def sh(*a):
    return subprocess.run(D + ['shell', *a], capture_output=True, text=True).stdout


def shot(name):
    png = subprocess.run(D + ['exec-out', 'screencap', '-p'], capture_output=True).stdout
    open(OUT + '\\' + name, 'wb').write(png)


sh('am', 'force-stop', 'com.themuslimman.seerah')
sh('am', 'start', '-n', 'com.themuslimman.seerah/.MainActivity')
time.sleep(7)
sh('input', 'tap', '540', '2115')
time.sleep(2)
sh('input', 'tap', '540', '657')
time.sleep(1)
sh('input', 'tap', '540', '443')
time.sleep(1.2)
for _ in range(18):
    sh('input', 'swipe', '540', '1700', '540', '400', '120')
    time.sleep(0.15)
time.sleep(0.4)
shot('everything-dua.png')
sh('input', 'keyevent', '4')
print('left everything')
