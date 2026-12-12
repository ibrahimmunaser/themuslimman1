import json
import re
from pathlib import Path

pack = json.loads(
    Path(r"c:\Users\abe\Documents\Websites\Seerah\seerah-mobile\seerah_app\assets\i18n\id.json")
    .read_text(encoding="utf-8")
)
pat = re.compile(
    r"\b(of|the|and|with|for|from|your|this|that|Heart|Complete|Flash|Guest|Settings|Click|Tap|Overview|Summary)\b"
)
for section in ("ui", "phrases"):
    for k, v in pack[section].items():
        if not isinstance(v, str):
            continue
        if pat.search(v):
            print(f"[{section}] {k[:75]}")
            print(f"  {v[:130].replace(chr(10), ' ')}")
