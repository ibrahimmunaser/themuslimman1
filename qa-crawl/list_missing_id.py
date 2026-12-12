"""List dua entries whose Indonesian meaning is not verified."""
import re
from pathlib import Path

root = Path(
    r"c:\Users\abe\Documents\Websites\Seerah\seerah-mobile\seerah_app"
    r"\lib\features\dua_library\data\content"
)
files = [
    "daily_life_content.dart",
    "morning_evening_content.dart",
    "after_salah_content.dart",
]
for name in files:
    text = (root / name).read_text(encoding="utf-8")
    # Split on const/final entry starts.
    parts = re.split(r"\n(?:const|final) (\w+) = DuaEntry\(", text)
    # parts[0] is preamble, then name, body, name, body...
    print(f"\n===== {name} entries {(len(parts)-1)//2}")
    for i in range(1, len(parts), 2):
        ename = parts[i]
        body = parts[i + 1]
        vm = re.search(r"verifiedLanguages:\s*(\{.*?\})", body, re.S)
        verified = vm.group(1) if vm else "?"
        has_id = "'id'" in verified
        src = re.search(r"source:\s*'((?:\\'|[^'])*)'", body)
        src2 = re.search(r'source:\s*"((?:\\"|[^"])*)"', body)
        source = (src or src2).group(1) if (src or src2) else "?"
        title = re.search(r"title:\s*'((?:\\'|[^'])*)'", body)
        title = title.group(1) if title else "?"
        if not has_id:
            print(f"- {ename}")
            print(f"  {title[:80]}")
            print(f"  {source[:100]}")
