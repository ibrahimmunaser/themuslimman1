"""Indonesian UI lines that still contain English words."""
import json
import re
from pathlib import Path

root = Path(r"c:\Users\abe\Documents\Websites\Seerah\seerah-mobile\seerah_app")
pack = json.loads((root / "assets" / "i18n" / "id.json").read_text(encoding="utf-8"))

# Words that are normal to keep in Indonesian.
keep = {
    "seerah", "video", "audio", "kuis", "quiz", "islam", "muslim", "allah",
    "nabi", "muhammad", "quran", "qur'an", "al-qur'an", "al-quran", "hadits",
    "hadis", "makkah", "madinah", "ka'bah", "kaaba", "ramadan", "safar",
    "rajab", "h", "ok", "email", "google", "play", "app", "store", "pdf",
    "wifi", "offline", "online", "id", "tafsir", "juz", "surah", "ayah",
    "wudu", "azan", "adzan", "kiblat", "salat", "shalat", "doa", "dzikir",
    "tasbih", "subuh", "zuhur", "asar", "magrib", "isya", "dhuha", "tahajud",
    "fajr", "dhuhr", "asr", "isha", "hanafi", "jakim", "kemenag", "umm",
    "al-qura", "sahih", "muslim", "bukhari", "abu", "dawud", "tirmidzi",
    "nasai", "ibnu", "majah", "slide", "slides", "login", "password",
}

# English words that should have been translated.
bad_words = re.compile(
    r"\b(the|and|of|your|with|for|this|from|that|you|are|was|have|not|"
    r"flash|flashcards|settings|continue|cancel|save|please|welcome|"
    r"account|subscription|reminder|completed|unlock|access|family|"
    r"individual|lifetime|billing|current|confirm|update|guest|tour|"
    r"already|learning|device|payment|available|could|open|listed|"
    r"prayer|times|location|course|lessons|resources|progress|reference|"
    r"sign|create|forgot|reset|check|begin|first|follow|pick|password|"
    r"characters|match|renews|cancels|billed|through|amount|exit|what|"
    r"view|pricing|manage|anytime|heart|tomorrow|enable|loading|error|"
    r"back|next|done|close|retry|search|delete|edit|share|copy|send|"
    r"home|part|parts|full|free|start|here|plan|plans|month|year|"
    r"practice|review|overview|summary|briefing|mind|map|grid|standard|"
    r"detailed|presented|concise|medium|tap|reveal|answer|question|"
    r"complete|seerah)\b",
    re.I,
)

hits = []
for section in ("ui", "phrases"):
    for key, val in pack[section].items():
        if not isinstance(val, str):
            continue
        words = bad_words.findall(val)
        # Drop words we allow, and the key itself when the phrase key is English
        # (phrases are keyed by English; the VALUE is what we judge).
        flagged = [w for w in words if w.lower() not in keep]
        if flagged:
            shown = val.replace("\n", " ")
            if len(shown) > 140:
                shown = shown[:140] + "…"
            hits.append((section, key if section == "ui" else key[:70], flagged[:8], shown))

print("hits", len(hits))
for section, key, flagged, shown in hits:
    print(f"[{section}] {key}")
    print(f"  flags: {', '.join(flagged)}")
    print(f"  {shown}")
