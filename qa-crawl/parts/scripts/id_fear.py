import os, sys
sys.path.insert(0, os.path.dirname(__file__))
from load_local import load_server_data
b = load_server_data("head")["en"][15]["briefing"]
i = b.find("and said")
print(b[i:i+220])
