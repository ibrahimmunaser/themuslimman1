import zipfile
import re

z = zipfile.ZipFile(r"c:\Users\abe\Documents\Websites\Seerah\seerah-mobile\seerah_app\build\app\outputs\bundle\release\app-release.aab")
data = z.read("BundleConfig.pb")
print("gz in protobuf bytes:", b"gz" in data, "len", len(data))
strings = re.findall(rb"[\x20-\x7e]{3,}", data)
interesting = [s for s in strings if any(k in s.lower() for k in (b"gz", b"compress", b"glob", b"uncompr"))]
print(interesting)
print("---all strings---")
for s in strings:
    print(s)
