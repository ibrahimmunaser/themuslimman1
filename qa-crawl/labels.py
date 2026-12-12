import re, sys
text = open(sys.argv[1], encoding="utf-8").read()
for node in re.finditer(r"<node [^>]*>", text):
    chunk = node.group(0)
    label = re.search(r'content-desc="([^"]*)"', chunk)
    bounds = re.search(r'bounds="(\[[0-9,\[\]]+\])"', chunk)
    checked = re.search(r'checked="([^"]*)"', chunk)
    if label and bounds and label.group(1):
        state = checked.group(1) if checked else ""
        print(label.group(1).replace("&#10;", " | "), bounds.group(1), state)
