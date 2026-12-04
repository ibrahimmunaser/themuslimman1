import subprocess, time, sys, os
D = "R5CX433F8BE"
OUT = r"c:\Users\abe\Documents\Websites\Seerah\qa-crawl\screens\manual"
def sh(*a):
    return subprocess.run(["adb", "-s", D, "shell", *a], capture_output=True, text=True).stdout
def ours():
    return "com.themuslimman.seerah" in sh("dumpsys activity activities | grep -E 'topResumedActivity|mResumedActivity'")
def shot(name):
    data = subprocess.run(["adb", "-s", D, "exec-out", "screencap", "-p"], capture_output=True).stdout
    open(os.path.join(OUT, name), "wb").write(data)
def tap(x, y):
    if not ours():
        print("not in front, abort"); sys.exit(1)
    sh("input", "tap", str(x), str(y))
cmd = sys.argv[1]
if cmd == "shot":
    print(ours()); shot(sys.argv[2])
elif cmd == "tap":
    tap(int(sys.argv[2]), int(sys.argv[3]))
    for i, d in enumerate([0.5, 0.7, 1.0, 1.5]):
        time.sleep(d); shot("upd_%d.png" % i)

