import zipfile
import sys

def check(path, needle):
    print("===", path)
    with zipfile.ZipFile(path) as z:
        found = False
        for info in z.infolist():
            if needle in info.filename:
                found = True
                comp = "STORED" if info.compress_type == zipfile.ZIP_STORED else (
                    "DEFLATED" if info.compress_type == zipfile.ZIP_DEFLATED else str(info.compress_type)
                )
                print(f"  {info.filename}  compress_type={comp}  size={info.file_size}  compressed_size={info.compress_size}")
        if not found:
            print("  (no match for", needle, ")")
            # show a sample of asset-ish entries
            for info in z.infolist():
                if 'asset' in info.filename.lower() or 'geonames' in info.filename.lower():
                    print("   candidate:", info.filename)

aab = r"c:\Users\abe\Documents\Websites\Seerah\seerah-mobile\seerah_app\build\app\outputs\bundle\release\app-release.aab"
apk = r"c:\Users\abe\Documents\Websites\Seerah\seerah-mobile\seerah_app\build\app\outputs\flutter-apk\app-release.apk"

check(apk, "cities.tsv.gz")
check(aab, "cities.tsv.gz")
