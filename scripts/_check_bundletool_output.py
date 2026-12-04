import zipfile

apks_path = r"C:\Users\abe\tools\out.apks"
with zipfile.ZipFile(apks_path) as z:
    names = z.namelist()
    universal = [n for n in names if "universal" in n.lower()]
    print("entries:", names[:10], "...")
    print("universal entries:", universal)
    target = universal[0] if universal else names[0]
    data = z.read(target)

import io
with zipfile.ZipFile(io.BytesIO(data)) as apk:
    for info in apk.infolist():
        if "cities.tsv.gz" in info.filename:
            comp = "STORED" if info.compress_type == zipfile.ZIP_STORED else (
                "DEFLATED" if info.compress_type == zipfile.ZIP_DEFLATED else str(info.compress_type)
            )
            print(f"{info.filename}  compress_type={comp}  size={info.file_size} compressed_size={info.compress_size}")
