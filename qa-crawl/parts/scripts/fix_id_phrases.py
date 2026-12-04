"""Fix the remaining Indonesian titles and the XSawsx token."""
import json
import os

ROOT = r"C:\Users\abe\Documents\Websites\Seerah"
FILES = [
    os.path.join(ROOT, r"seerah-mobile\seerah_app\assets\i18n\id.json"),
    os.path.join(ROOT, r"data\i18n\shell\id.json"),
    os.path.join(ROOT, r"data\i18n\id.json"),
]

EXACT = {
    "Pertobatan Hamzah dan Umar رضي الله عنهما": "Masuk Islamnya Hamzah dan Umar رضي الله عنهما",
    "Yayasan Komunitas Madinah": "Pembentukan Komunitas Madinah",
    "Yayasan Masyarakat Islam di Madinah": "Pembentukan Masyarakat Islam di Madinah",
    "Disposisi Paksa di Uhud": "Penempatan Pasukan di Uhud",
    "Pelukan Islam Secara Massal": "Masuk Islam secara Besar-besaran",
    "Ziarah Perpisahan": "Haji Wada'",
    "berwudhu dengan air lumpur": "berwudhu dengan satu mudd air",
}


def fix(value, stats):
    if not isinstance(value, str):
        return value
    if "XSawsx" in value:
        stats["xsawsx"] += value.count("XSawsx")
        value = value.replace("XSawsx", "ﷺ")
    for old, new in EXACT.items():
        if old in value:
            stats["titles"] += value.count(old)
            value = value.replace(old, new)
    return value


def walk(obj, stats):
    if isinstance(obj, dict):
        for k, v in list(obj.items()):
            if isinstance(v, str):
                obj[k] = fix(v, stats)
            else:
                walk(v, stats)
    elif isinstance(obj, list):
        for i, v in enumerate(obj):
            if isinstance(v, str):
                obj[i] = fix(v, stats)
            else:
                walk(v, stats)


def main():
    for path in FILES:
        raw = open(path, encoding="utf-8").read()
        data = json.loads(raw)
        stats = {"xsawsx": 0, "titles": 0}
        walk(data, stats)
        out = json.dumps(data, ensure_ascii=False, separators=(",", ":"))
        if raw.endswith("\n"):
            out += "\n"
        open(path, "w", encoding="utf-8", newline="\n").write(out)
        left = open(path, encoding="utf-8").read()
        print(os.path.basename(os.path.dirname(path)) + "/" + os.path.basename(path), stats, "XSawsx left", left.count("XSawsx"))


if __name__ == "__main__":
    main()
