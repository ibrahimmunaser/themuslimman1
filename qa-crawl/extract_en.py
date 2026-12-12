"""Pull the English meaning of every dua that still lacks Indonesian."""
import re
from pathlib import Path

root = Path(
    r"c:\Users\abe\Documents\Websites\Seerah\seerah-mobile\seerah_app"
    r"\lib\features\dua_library\data\content"
)
need = {
    "beforeSleeping", "uponWaking", "wakingDuringNight", "afterFrighteningDream",
    "gettingDressed", "wearingNewClothes", "forgotBismillah", "someoneFeedsYou",
    "breakingTheFast", "stoppingSomewhere", "allahummaBikaAmsayna",
    "asbahnaWaAsbahaMulkuLillah", "amsaynaWaAmsaMulkuLillah",
    "sayyidAlIstighfarMorningEvening", "threeQulsMorningEvening",
    "bismillahProtectionMorningEvening", "istighfarAfterSalam",
    "tahlilAfterSalah", "ayatulKursiAfterSalah", "threeQulsAfterSalah",
    "subhanallahBeforeSleepingNote",
}
for name in (
    "daily_life_content.dart",
    "morning_evening_content.dart",
    "after_salah_content.dart",
):
    text = (root / name).read_text(encoding="utf-8")
    parts = re.split(r"\n(?:const|final) (\w+) = DuaEntry\(", text)
    for i in range(1, len(parts), 2):
        ename = parts[i]
        if ename not in need:
            continue
        body = parts[i + 1]
        # English translation string, possibly concatenated.
        m = re.search(
            r"'en': (?:const )?DuaLanguageText\(\s*translation:\s*((?:'(?:\\'|[^'])*'|\s*\n?\s*)+)",
            body,
        )
        if not m:
            print("NO EN", ename)
            continue
        chunks = re.findall(r"'((?:\\'|[^'])*)'", m.group(1))
        en = "".join(chunks).replace("\\'", "'").replace("\\n", " ")
        print(f"\n## {ename}")
        print(en[:700])
