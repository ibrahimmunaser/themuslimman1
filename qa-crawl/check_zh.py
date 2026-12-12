import re
from pathlib import Path
import zhconv

text = Path(
    r"c:\Users\abe\Documents\Websites\Seerah\seerah-mobile\seerah_app"
    r"\lib\features\dua_library\data\allah_name_meanings.dart"
).read_text(encoding="utf-8")
body = re.search(r"'zh': \[(.*?)\n  \],", text, flags=re.S).group(1)
rows = re.findall(r"^\s+'((?:\\'|[^'])*)',", body, flags=re.M)
changed = [(i + 1, r, zhconv.convert(r, "zh-cn")) for i, r in enumerate(rows) if zhconv.convert(r, "zh-cn") != r]
print("changed", len(changed))
for item in changed[:12]:
    print(item)
