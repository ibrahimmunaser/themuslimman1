import io, subprocess, sys
from PIL import Image
raw = subprocess.run(['adb', '-s', 'R5CX433F8BE', 'exec-out', 'screencap', '-p'], capture_output=True).stdout
im = Image.open(io.BytesIO(raw)).convert('RGB')
w = int(sys.argv[2]) if len(sys.argv) > 2 else 540
im.resize((w, int(im.height * w / im.width)), Image.LANCZOS).save(sys.argv[1])
print(im.size)
