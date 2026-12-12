"""adb_shot.py NAME  -> build/adb/NAME.jpg (small, readable by the agent)."""
import subprocess
import sys
from io import BytesIO

from PIL import Image

name = sys.argv[1]
png = subprocess.run(["adb", "exec-out", "screencap", "-p"], capture_output=True).stdout
img = Image.open(BytesIO(png)).convert("RGB")
img.thumbnail((420, 900))
img.save(f"build/adb/{name}.jpg", quality=70)
print(img.size)
