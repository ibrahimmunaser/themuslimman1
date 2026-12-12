import re, sys
text = open(sys.argv[1], encoding="utf-8").read()
for node in re.finditer(r"<node [^>]*class=\"[^\"]*Switch[^\"]*\"[^>]*>", text):
    print(node.group(0)[:200])
