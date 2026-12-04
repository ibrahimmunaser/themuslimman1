import zipfile, io

p = r"C:\Users\abe\tools\out.apks"
with zipfile.ZipFile(p) as z:
    names = z.namelist()
    print("entries:", names)
    for n in names:
        if n.endswith(".apk"):
            data = z.read(n)
            with zipfile.ZipFile(io.BytesIO(data)) as apk:
                for info in apk.infolist():
                    if "geonames" in info.filename.lower() or "cities" in info.filename.lower():
                        comp = "STORED" if info.compress_type == zipfile.ZIP_STORED else (
                            "DEFLATED" if info.compress_type == zipfile.ZIP_DEFLATED else str(info.compress_type)
                        )
                        print(n, "->", info.filename, comp, info.file_size, info.compress_size)
