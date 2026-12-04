"""Fix Indonesian wording that says the wrong thing about the Seerah."""
import json
import re

PATH = r"C:\Users\abe\Documents\Websites\Seerah\data\i18n\id.json"

# Longer strings first. These are conversions into Islam, not tawbah.
PHRASES = [
    ("Pertobatan Penting: Dua", "Masuk Islam yang Penting: Dua"),
    ("Dampak: Pertobatan mereka meningkatkan", "Dampak: Masuk Islam mereka meningkatkan"),
    ("Pertobatan Ḥamzah ibn 'Abd al-Muṭṭalib", "Masuk Islamnya Ḥamzah ibn 'Abd al-Muṭṭalib"),
    ("Pertobatan 'Umar ibn al-Khaṭṭāb", "Masuk Islamnya 'Umar ibn al-Khaṭṭāb"),
    ("Pertobatan Ḥamzah dimulai", "Masuk Islamnya Ḥamzah dimulai"),
    ("Pertobatan Penting: Pengaruh Pemimpin Suku", "Masuk Islam yang Penting: Pengaruh Pemimpin Suku"),
    ("Pertobatan penting: 'Abdullah bin 'Amr", "Masuk Islam yang penting: 'Abdullah bin 'Amr"),
    ("Pertobatan ʿAbdullah ibn Salam", "Masuk Islamnya ʿAbdullah ibn Salam"),
    ("Pertobatan Kepemimpinan Yaman", "Masuk Islamnya Pimpinan Yaman"),
    ("pertobatan Negus", "masuk Islamnya Negus"),
    ("Pertobatan Abū Sufyān", "Masuk Islamnya Abū Sufyān"),
    ("menghasilkan pertobatan yang penting", "menghasilkan masuk Islam yang penting"),
    ("Dialog Pertobatan", "Dialog Masuk Islam"),
    ("Pertobatan ʿAdī ibn Ḥātim", "Masuk Islamnya ʿAdī ibn Ḥātim"),
    ("Ziarah Tahun Kesembilan", "Haji Tahun Kesembilan"),
    ("Ziarah Terakhir", "Haji Wada'"),
    ("Disposisi Intelektual dan Pribadi", "Watak Intelektual dan Pribadi"),
    ("Disposisi Awal:", "Sikap Awal:"),
    ("Disposisi Kekuatan", "Penempatan Pasukan"),
    ("disposisi kekuatan", "penempatan pasukan"),
    ("disposisi musuh", "susunan pasukan musuh"),
    ("Khalifah Quraisy", "Tokoh Quraisy"),
    (" [kanan]", " رضي الله عنه"),
    (" [pbuh]", " ﷺ"),
    ("[pbuh]", "ﷺ"),
    (" [SAW]", " ﷺ"),
    (" [R]", " رضي الله عنه"),
    (" [r]", " رضي الله عنه"),
]


def fix_text(text):
    n = 0
    for old, new in PHRASES:
        c = text.count(old)
        if c:
            text = text.replace(old, new)
            n += c
    # "Semenanjung" meaning the Arabian Peninsula, not a generic word already qualified.
    text2, c = re.subn(r"Semenanjung(?! Arab)", "Jazirah Arab", text)
    # Aisha's honorific was grouped with the men.
    text2 = text2.replace("‘Ā’ishah bint Abī Bakr رضي الله عنه", "‘Ā’ishah bint Abī Bakr رضي الله عنها")
    text2 = text2.replace("Aisyah binti Abi Bakr رضي الله عنه", "Aisyah binti Abi Bakr رضي الله عنها")
    return text2, n + c


def walk(obj, stats):
    if isinstance(obj, dict):
        for k, v in list(obj.items()):
            if isinstance(v, str):
                nv, c = fix_text(v)
                if c:
                    obj[k] = nv
                    stats["n"] += c
            else:
                walk(v, stats)
    elif isinstance(obj, list):
        for i, v in enumerate(obj):
            if isinstance(v, str):
                nv, c = fix_text(v)
                if c:
                    obj[i] = nv
                    stats["n"] += c
            else:
                walk(v, stats)


def main():
    raw = open(PATH, encoding="utf-8").read()
    data = json.loads(raw)
    stats = {"n": 0}
    walk(data["parts"], stats)
    out = json.dumps(data, ensure_ascii=False, separators=(",", ":"))
    if raw.endswith("\n"):
        out += "\n"
    open(PATH, "w", encoding="utf-8", newline="\n").write(out)
    text = open(PATH, encoding="utf-8").read()
    print("replacements", stats)
    for token in ("[kanan]", "[pbuh]", "[SAW]", "[R]", "[r]", "Khalifah Quraisy", "Semenanjung", "Pertobatan", "Disposisi", "Ziarah Terakhir"):
        print(f"  {token}: {text.count(token)}")


if __name__ == "__main__":
    main()
