import zipfile

p = r"C:\Users\abe\tools\device_apks\base.apk"
with zipfile.ZipFile(p) as z:
    names = z.namelist()
    print("total entries:", len(names))
    hits = [n for n in names if "geonames" in n.lower() or "cities" in n.lower()]
    print("geonames/cities hits:", hits)
    for info in z.infolist():
        if "geonames" in info.filename.lower() or "cities" in info.filename.lower():
            comp = "STORED" if info.compress_type == zipfile.ZIP_STORED else (
                "DEFLATED" if info.compress_type == zipfile.ZIP_DEFLATED else str(info.compress_type)
            )
            print(info.filename, comp, info.file_size, info.compress_size)
    # show asset-ish entries to see what IS in base.apk
    assets = [n for n in names if n.startswith("assets/")]
    print("assets/ entries count:", len(assets))
    for a in assets[:40]:
        print(" ", a)
