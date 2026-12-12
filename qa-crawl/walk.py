"""Scripted walk with compact output.

python walk.py "tab:doa" "tap:Cari doa" "dump:search" back ...

Steps
  tab:NAME         salat | quran | doa | seerah | akun
  tap:TEXT         tap the first tappable node whose text contains TEXT
  tapn:N:TEXT      tap the Nth match (0-based)
  xy:X,Y           tap at pixels
  dump:NAME        read all text, scrolling to the end; prints only lines
                   not seen before, and marks lines that look English
  view:NAME        read the current screen only (no scrolling)
  back             Android back
  up / down        one page scroll
  top              scroll to the top
  wait:SECONDS
  shot:NAME        screenshot to id-crawl/NAME.png
  buttons          list tappable rows on this screen
"""
import re
import subprocess
import sys
import time
import xml.etree.ElementTree as ET
from pathlib import Path

DEV = "R5CX433F8BE"
PKG = "com.themuslimman.seerah"
OUT = Path(r"c:\Users\abe\Documents\Websites\Seerah\qa-crawl\id-crawl")
CORPUS = OUT / "corpus.txt"
TABS = {"salat": 108, "quran": 324, "doa": 540, "seerah": 756, "akun": 972}

ENGLISH = re.compile(
    r"\b(the|and|of|for|your|you|with|from|this|that|are|will|can|not|use|tap|"
    r"open|settings?|notifications?|location|method|prayer|prayers|times?|"
    r"minutes?|hours?|days?|daily|weekly|reminders?|enable|disable|save|cancel|"
    r"done|next|back|choose|select|search|loading|error|please|set|manual|"
    r"current|default|automatic|none|all|off|on|show|hide|add|remove|edit|"
    r"delete|share|copy|play|pause|stop|start|about|help|privacy|policy|terms|"
    r"language|theme|appearance|account|sign|login|password|email|free|plan|"
    r"month|year|lifetime|price|restore|purchase|purchases|version|reading|"
    r"verse|verses|translation|translations|commentary|bookmark|bookmarks|"
    r"favorites?|history|progress|goal|streak|today|yesterday|tomorrow|"
    r"morning|evening|night|sleep|wake|travel|anger|sad|fear|grateful|"
    r"worried|afraid|angry|sick|pain|hard|easy|more|less|only|also|every|each|"
    r"when|while|after|before|during|between|about|into|over|under|without|"
    r"within|through|here|there|what|which|who|how|why|if|or|but|is|was|were|"
    r"be|been|being|have|has|had|do|does|did|it|its|they|them|their|we|our|"
    r"us|he|she|his|her|my|me|to|in|at|by|as|an|a)\b",
    re.I,
)
# Words that are fine in an Indonesian line.
OK_SHORT = {"a", "an", "in", "as", "at", "by", "me", "my", "he", "us", "we", "is",
            "it", "on", "off", "do", "be", "all", "set", "play", "pause", "stop",
            "start", "tab", "email", "login", "hard", "sign", "plan", "none",
            "free", "more", "less", "also", "here", "sad", "easy", "night",
            "edit", "add", "back", "next", "done", "open", "save", "show",
            "copy", "share", "help", "about", "only", "use", "can", "not"}
EASTERN = re.compile(r"[\u0660-\u0669\u06F0-\u06F9]")
ARABIC_LETTER = re.compile(r"[\u0600-\u065F\u066A-\u06EF\u06FA-\u06FF\u0750-\u077F]")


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
        adb("shell", "uiautomator", "dump", "/sdcard/walk.xml")
        r = adb("exec-out", "cat", "/sdcard/walk.xml")
        try:
            return ET.fromstring(r.stdout)
        except ET.ParseError:
            time.sleep(0.8)
    return None


def parse(root):
    lines, nodes = [], []
    for n in root.iter("node"):
        desc = (n.attrib.get("content-desc") or "").strip()
        text = (n.attrib.get("text") or "").strip()
        label = desc or text
        nums = [int(x) for x in re.findall(r"\d+", n.attrib.get("bounds", ""))]
        if len(nums) == 4 and label:
            nodes.append(
                {
                    "label": label,
                    "box": nums,
                    "clickable": n.attrib.get("clickable") == "true",
                    "checkable": n.attrib.get("checkable") == "true",
                    "checked": n.attrib.get("checked") == "true",
                }
            )
        for blob in (desc, text):
            for ln in blob.split("\n"):
                ln = ln.strip()
                if ln and ln not in lines:
                    lines.append(ln)
    return lines, nodes


def snapshot():
    for _ in range(3):
        root = raw_dump()
        if root is None:
            continue
        lines, nodes = parse(root)
        content = [ln for ln in lines if "Tab " not in ln and " dari 5" not in ln]
        if len(content) >= 3:
            return lines, nodes
        time.sleep(0.8)
    return ([], [])


def suspicious(line):
    if "Tab " in line and " dari 5" in line:
        return None
    reasons = []
    if EASTERN.search(line) and not ARABIC_LETTER.search(line):
        reasons.append("EASTERN-DIGITS")
    if ARABIC_LETTER.search(line):
        return reasons[0] if reasons else None
    words = re.findall(r"[A-Za-z']+", line)
    hits = [w for w in ENGLISH.findall(line) if w.lower() not in OK_SHORT]
    # single English word screens
    if hits and (len(words) >= 2 or len(hits) >= 1):
        reasons.append("EN:" + ",".join(sorted(set(h.lower() for h in hits))[:6]))
    if re.search(r"\d{1,3}(,\d{3})+\b", line):
        reasons.append("COMMA-THOUSANDS")
    if re.search(r"\b\d+\.\d{1,2}\b(?!\s*[a-zA-Z])", line) and "Versi" not in line:
        reasons.append("DOT-DECIMAL?")
    if re.search(r"\$\s?\d", line):
        reasons.append("DOLLAR")
    if re.search(r"\b(AM|PM)\b", line):
        reasons.append("AMPM")
    return ";".join(reasons) if reasons else None


def load_corpus():
    seen = set()
    if CORPUS.exists():
        for ln in CORPUS.read_text(encoding="utf-8").splitlines():
            seen.add(ln.split("\t@")[0])
    return seen


def remember(name, lines):
    seen = load_corpus()
    new = []
    with open(CORPUS, "a", encoding="utf-8") as f:
        for ln in lines:
            one = ln.replace("\n", " | ")
            if one in seen:
                continue
            seen.add(one)
            f.write(f"{one}\t@ {name}\n")
            new.append(ln)
    return new


def swipe(up=True):
    if up:
        adb("shell", "input", "swipe", "540", "1700", "540", "700", "350")
    else:
        adb("shell", "input", "swipe", "540", "700", "540", "1700", "350")
    time.sleep(0.7)


def tap_xy(x, y, wait=1.6):
    ensure_app()
    adb("shell", "input", "tap", str(x), str(y))
    time.sleep(wait)


def do_dump(name, scroll=True):
    ensure_app()
    merged = []
    steps = 0
    for k in range(7 if scroll else 1):
        lines, _ = snapshot()
        new = [ln for ln in lines if ln not in merged]
        merged.extend(new)
        steps = k
        if k > 0 and not new:
            break
        if scroll:
            swipe(up=True)
    if scroll:
        for _ in range(steps + 1):
            swipe(up=False)
    fresh = remember(name, merged)
    print(f"== {name}: {len(merged)} lines, {len(fresh)} new")
    for ln in fresh:
        if "Tab " in ln and " dari 5" in ln:
            continue
        flag = suspicious(ln)
        shown = ln.replace("\n", " | ")
        if len(shown) > 220:
            shown = shown[:220] + "…"
        print(("  ?? " if flag else "     ") + shown + (f"   <{flag}>" if flag else ""))


def find(text, nth=0):
    for attempt in range(3):
        lines, nodes = snapshot()
        hits = [n for n in nodes if text in n["label"] and n["box"][3] < 2060]
        clickable = [n for n in hits if n["clickable"]]
        pool = clickable or hits
        if len(pool) > nth:
            n = pool[nth]
            x1, y1, x2, y2 = n["box"]
            return (x1 + x2) // 2, (y1 + y2) // 2, n
        time.sleep(1.0)
    return None


def main():
    for step in sys.argv[1:]:
        if step.startswith("tab:"):
            ensure_app()
            for _ in range(2):
                tap_xy(TABS[step[4:]], 2115, wait=1.8)
        elif step.startswith("tapn:"):
            _, n, text = step.split(":", 2)
            hit = find(text, int(n))
            if not hit:
                print(f"!! not found: {text}")
                continue
            tap_xy(hit[0], hit[1])
        elif step.startswith("tap:"):
            text = step[4:]
            hit = find(text)
            if not hit:
                print(f"!! not found: {text}")
                continue
            tap_xy(hit[0], hit[1])
        elif step.startswith("xy:"):
            x, y = step[3:].split(",")
            tap_xy(int(x), int(y))
        elif step.startswith("dump:"):
            do_dump(step[5:], scroll=True)
        elif step.startswith("view:"):
            do_dump(step[5:], scroll=False)
        elif step == "back":
            ensure_app()
            adb("shell", "input", "keyevent", "4")
            time.sleep(1.2)
        elif step == "up":
            swipe(up=True)
        elif step == "down":
            swipe(up=False)
        elif step == "top":
            for _ in range(8):
                swipe(up=False)
        elif step.startswith("wait:"):
            time.sleep(float(step[5:]))
        elif step.startswith("shot:"):
            r = adb("exec-out", "screencap", "-p")
            (OUT / f"{step[5:]}.png").write_bytes(r.stdout)
        elif step == "buttons":
            lines, nodes = snapshot()
            for n in nodes:
                if n["clickable"] and n["box"][3] < 2060:
                    x1, y1, x2, y2 = n["box"]
                    sw = " [switch=%s]" % ("on" if n["checked"] else "off") if n["checkable"] else ""
                    print(f"  {(x1+x2)//2},{(y1+y2)//2} w={x2-x1}  {n['label'][:90]!r}{sw}")
        else:
            print(f"?? unknown step {step}")


if __name__ == "__main__":
    sys.stdout.reconfigure(encoding="utf-8")
    main()
