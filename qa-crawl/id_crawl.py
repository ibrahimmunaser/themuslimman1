"""Walk The Muslim Man in Indonesian and record every line of text on every
screen reached by tapping full-width rows. Never taps switches, small
buttons, or anything that buys, deletes, signs out or shares.

Output: id-crawl/screens.jsonl (one record per screen) and
id-crawl/all_text.txt (every unique line with the first screen it was on).
"""
import json
import re
import subprocess
import sys
import time
import xml.etree.ElementTree as ET
from pathlib import Path

DEV = "R5CX433F8BE"
PKG = "com.themuslimman.seerah"
OUT = Path(r"c:\Users\abe\Documents\Websites\Seerah\qa-crawl\id-crawl")
OUT.mkdir(exist_ok=True)
MAX_DEPTH = int(sys.argv[2]) if len(sys.argv) > 2 else 4
MAX_SCREENS = int(sys.argv[3]) if len(sys.argv) > 3 else 60  # per tab
TABS = {"salat": 108, "quran": 324, "doa": 540, "seerah": 756, "akun": 972}
TAB_Y = 2115
ONLY = sys.argv[1].split(",") if len(sys.argv) > 1 and sys.argv[1] != "all" else list(TABS)

SKIP = re.compile(
    r"keluar|logout|log out|sign out|hapus|delete|reset|setel ulang|atur ulang|"
    r"beli|berlangganan|langganan|subscribe|pulihkan|restore|unduh|download|"
    r"kirim|bagikan|share|hubungi|telepon|donasi|donate|beri nilai|nilai kami|"
    r"rate us|tur aplikasi|app tour|upgrade|rp\s?\d|\$\s?\d|uji coba|trial|"
    r"akun saya|bergabung|masuk dengan|lanjutkan dengan|continue with|"
    r"izinkan|allow|tutup aplikasi",
    re.I,
)


def adb(*args, timeout=25):
    return subprocess.run(["adb", "-s", DEV, *args], capture_output=True, timeout=timeout)


def focused():
    r = adb("shell", "dumpsys window | grep mCurrentFocus")
    text = r.stdout.decode("utf-8", "replace")
    lines = [ln for ln in text.splitlines() if "mCurrentFocus=" in ln and "null" not in ln]
    return bool(lines) and all(PKG in ln for ln in lines)


def ensure_app():
    if focused():
        return True
    adb("shell", "am", "start", "-n", f"{PKG}/.MainActivity")
    time.sleep(1.5)
    return focused()


def raw_dump():
    for _ in range(4):
        adb("shell", "uiautomator", "dump", "/sdcard/crawl.xml")
        r = adb("exec-out", "cat", "/sdcard/crawl.xml")
        try:
            return ET.fromstring(r.stdout)
        except ET.ParseError:
            time.sleep(0.8)
    return None


def read(root):
    """Lines of text and the tappable rows on screen."""
    lines, rows = [], []
    for n in root.iter("node"):
        desc = (n.attrib.get("content-desc") or "").strip()
        text = (n.attrib.get("text") or "").strip()
        for blob in (desc, text):
            for ln in blob.split("\n"):
                ln = ln.strip()
                if ln and ln not in lines:
                    lines.append(ln)
        nums = [int(x) for x in re.findall(r"\d+", n.attrib.get("bounds", ""))]
        if len(nums) != 4:
            continue
        x1, y1, x2, y2 = nums
        label = (desc or text).replace("\n", " | ")
        if (
            n.attrib.get("clickable") == "true"
            and n.attrib.get("checkable") != "true"
            and label
            and x2 - x1 >= 640
            and y1 > 150
            and y2 < 2060
            and y2 - y1 >= 60
        ):
            rows.append({"label": label, "x": (x1 + x2) // 2, "y": (y1 + y2) // 2})
    return lines, rows


def signature(lines):
    keep = [re.sub(r"\d+", "#", ln) for ln in lines if "Tab " not in ln and " dari 5" not in ln]
    return "|".join(sorted(set(keep))[:60])


def norm(lines):
    return {re.sub(r"\d+", "#", ln) for ln in lines if "Tab " not in ln and " dari 5" not in ln}


def similar(a, b):
    if not a or not b:
        return False
    return len(a & b) / min(len(a), len(b)) >= 0.6


def snapshot():
    best = ([], [], "")
    for _ in range(3):
        root = raw_dump()
        if root is None:
            continue
        lines, rows = read(root)
        best = (lines, rows, signature(lines))
        content = [ln for ln in lines if "Tab " not in ln and " dari 5" not in ln]
        if len(content) >= 4:
            break
        time.sleep(0.8)
    return best


def probe():
    lines, rows, sig = snapshot()
    return lines, rows, sig, norm(lines)


def swipe(up=True):
    if up:
        adb("shell", "input", "swipe", "540", "1700", "540", "700", "350")
    else:
        adb("shell", "input", "swipe", "540", "700", "540", "1700", "350")
    time.sleep(0.6)


def scroll_top(n=6):
    for _ in range(n):
        swipe(up=False)


def tap(x, y, wait=1.4):
    adb("shell", "input", "tap", str(x), str(y))
    time.sleep(wait)


def back():
    adb("shell", "input", "keyevent", "4")
    time.sleep(1.0)


def go_tab(name):
    for _ in range(3):
        ensure_app()
        tap(TABS[name], TAB_Y, wait=1.6)
        lines, _, _ = snapshot()
        if any(ln.startswith(name.capitalize() if name != "salat" else "Salat") for ln in lines):
            break


tab_start = 0
seen_sigs = set()
all_text = {}
records = []
count = 0
log = open(OUT / "crawl.log", "a", encoding="utf-8")


def say(msg):
    print(msg, flush=True)
    log.write(msg + "\n")
    log.flush()


def record(path, lines):
    global count
    count += 1
    records.append({"path": path, "lines": lines})
    with open(OUT / "screens.jsonl", "a", encoding="utf-8") as f:
        f.write(json.dumps({"path": path, "lines": lines}, ensure_ascii=False) + "\n")
    for ln in lines:
        if ln not in all_text:
            all_text[ln] = path
            with open(OUT / "all_text.txt", "a", encoding="utf-8") as f:
                f.write(f"{ln.replace(chr(10), ' | ')}\t@ {path}\n")


def read_screen(path):
    """All the text on this screen, scrolling down to the end. Returns the
    merged lines and the rows seen at each scroll step."""
    merged, steps = [], []
    for k in range(5):
        lines, rows, _ = snapshot()
        new = [ln for ln in lines if ln not in merged]
        merged.extend(new)
        steps.append((k, rows))
        if k > 0 and not new:
            break
        swipe(up=True)
    scroll_top(k + 1)
    scroll_state["k"] = 0
    return merged, steps


def pick(steps):
    """Rows worth tapping, in order, as (scroll step, label)."""
    chosen, seen = [], set()
    for k, rows in steps:
        for r in rows:
            if SKIP.search(r["label"]) or r["label"] in seen:
                continue
            seen.add(r["label"])
            chosen.append((k, r["label"]))
    if len(chosen) > 14:
        head = chosen[:9]
        rest = chosen[9:]
        stride = max(1, len(rest) // 5)
        chosen = head + rest[::stride][:5]
    return chosen


scroll_state = {"k": 0}


def tap_label(label, k):
    if scroll_state["k"] > 0:
        scroll_top(scroll_state["k"])
    scroll_state["k"] = 0
    for _ in range(k):
        swipe(up=True)
    scroll_state["k"] = k
    _, rows, _ = snapshot()
    for r in rows:
        if r["label"] == label:
            tap(r["x"], r["y"])
            return True
    return False


def explore(path, depth, parent_norm, steps):
    for k, label in pick(steps):
        if count - tab_start >= MAX_SCREENS:
            return
        if not tap_label(label, k):
            continue
        if not ensure_app():
            say("LOST APP")
            return
        probe_lines, _, sig, probe_norm = probe()
        if not sig or similar(probe_norm, parent_norm):
            continue
        child_path = f"{path} > {label[:40]}"
        if sig in seen_sigs:
            back()
            continue
        seen_sigs.add(sig)
        lines, child_steps = read_screen(child_path)
        record(child_path, lines)
        say(f"[{count}] d{depth} {child_path}")
        if depth < MAX_DEPTH:
            explore(child_path, depth + 1, norm(lines), child_steps)
        # return to this screen
        for _ in range(2):
            back()
            _, _, _, now = probe()
            if similar(now, parent_norm):
                break
        else:
            say(f"  could not return to {path}; stopping this branch")
            return


for tab in ONLY:
    tab_start = count
    scroll_state['k'] = 0
    go_tab(tab)
    lines, steps = read_screen(tab)
    _, _, sig = snapshot()
    seen_sigs.add(sig)
    record(tab, lines)
    say(f"[{count}] tab {tab}")
    explore(tab, 1, norm(lines), steps)

say(f"DONE {count} screens, {len(all_text)} unique lines")
