import json
from pathlib import Path

pack = json.loads(
    Path(r"c:\Users\abe\Documents\Websites\Seerah\seerah-mobile\seerah_app\assets\i18n\id.json")
    .read_text(encoding="utf-8")
)
out = Path(r"c:\Users\abe\Documents\Websites\Seerah\qa-crawl\id-ui.txt")
lines = []
for k, v in pack["ui"].items():
    lines.append(f"{k}: {v.replace(chr(10), ' / ')}")
out.write_text("\n".join(lines), encoding="utf-8")
print(len(lines))
