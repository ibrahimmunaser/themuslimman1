import json
path = r"C:\Users\abe\Documents\Websites\Seerah\data\i18n\id.json"
raw = open(path, encoding="utf-8").read()
old = "ketaatan dan pertobatan yang meluas"
new = "ketaatan dan masuk Islam yang meluas"
print("count", raw.count(old))
raw = raw.replace(old, new)
json.loads(raw)
open(path, "w", encoding="utf-8", newline="\n").write(raw)
print("left", raw.count(old))
