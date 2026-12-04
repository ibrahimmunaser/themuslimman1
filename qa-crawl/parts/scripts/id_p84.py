import os, sys
sys.path.insert(0, os.path.dirname(__file__))
from load_local import load_server_data
en = load_server_data("head")["en"][84]["briefing"]
for needle in ("Sufyan", "blame", "pardon", "repent", "Yusuf", "Joseph"):
    i = en.lower().find(needle.lower())
    print(needle, "->", en[max(0,i-50):i+120].replace("\n"," ") if i>=0 else "no")
