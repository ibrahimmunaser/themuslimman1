import urllib.request, urllib.parse, json

titles = [
    "File:Adhan During the Lebanese Protests in Tripoli 2019.webm",
    "File:Adhan in Istanbul.webm",
    "File:Adhan in Shalqar mosque.webm",
    "File:Adhan, Great Mosque of Mecca - Jan 21, 2013.webm",
    "File:Call to prayer by Sabah Fakhry.mp3",
    "File:Eid al-Fitr Fajr azan at Malmö Mosque - 19 August 2012.webm",
    "File:Hminsec150 Konya.webm",
    "File:Islamic call to worship.oga",
    "File:Llamada a oración Mezquita Hassan II.wav",
    "File:Maghrib Adhan at the Masjid al Haram, Mecca - 25 Feb, 2012.webm",
    "File:The Adhan - Muslim Call to Prayer - Aaqib Azeez.mp3",
    "File:The sound of Syria (2007).webm",
    "File:Tour guide recite Adhan in the Shah mosque in Isfahan, Iran.webm",
    "File:اذان حسین صبحدل.webm",
]

base = "https://commons.wikimedia.org/w/api.php"
headers = {"User-Agent": "SeerahApp/1.0 (research)"}

for t in titles:
    params = {
        "action": "query",
        "titles": t,
        "prop": "imageinfo",
        "iiprop": "url|size|mime|extmetadata|duration",
        "format": "json",
    }
    url = base + "?" + urllib.parse.urlencode(params)
    req = urllib.request.Request(url, headers=headers)
    with urllib.request.urlopen(req) as resp:
        d = json.loads(resp.read().decode("utf-8"))
    pages = d.get("query", {}).get("pages", {})
    for pid, page in pages.items():
        ii = (page.get("imageinfo") or [{}])[0]
        ext = ii.get("extmetadata", {})
        lic = ext.get("LicenseShortName", {}).get("value", "?")
        dur = ii.get("duration")
        size = ii.get("size")
        url_direct = ii.get("url")
        print("===", t)
        print("  license:", lic)
        print("  duration(s):", dur, "size:", size)
        print("  url:", url_direct)
