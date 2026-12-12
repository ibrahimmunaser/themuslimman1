import json
import re
from pathlib import Path

md = json.loads(
    Path(
        r"C:\Users\abe\.cursor\projects\c-Users-abe-Documents-Websites-Seerah"
        r"\agent-tools\eba6c02f-09f8-489f-8043-adaa61bb3d55.txt"
    ).read_text(encoding="utf-8")
)["markdown"]
for key in ("LATIF", "MUGHNI", "BAQI", "WARITH", "RASHID"):
    i = md.find(key)
    print("\n---", key, i)
    print(md[i - 120 : i + 280].replace("\n", " | "))

dart = Path(
    r"c:\Users\abe\Documents\Websites\Seerah\seerah-mobile\seerah_app"
    r"\lib\features\dua_library\data\allah_name_meanings.dart"
).read_text(encoding="utf-8")
body = re.search(r"'ar': \[(.*?)\n  \],", dart, flags=re.S).group(1)
got = re.findall(r"^\s+'((?:\\'|[^'])*)',", body, flags=re.M)
for i in (19, 20, 21, 22, 23, 24, 65, 66, 89, 90, 91):
    print(f"\nAR {i+1}: {got[i]}")
