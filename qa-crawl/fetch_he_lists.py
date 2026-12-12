"""Download HadeethEnc titles from the adhkar-related categories."""
import json
import subprocess
import time
from pathlib import Path

out = Path(r"c:\Users\abe\Documents\Websites\Seerah\qa-crawl\he-adhkar.json")
cats = [268, 290, 292, 293, 301, 302, 303, 305, 306, 307, 308, 313, 465]
rows = []
for cid in cats:
    page = 1
    while True:
        url = (
            "https://hadeethenc.com/api/v1/hadeeths/list/"
            f"?language=en&category_id={cid}&page={page}&per_page=50"
        )
        raw = subprocess.check_output(
            ["curl.exe", "-sS", "-A", "Mozilla/5.0", url],
            timeout=40,
        )
        data = json.loads(raw)
        for item in data.get("data") or []:
            rows.append(
                {
                    "id": item["id"],
                    "title": item.get("title") or "",
                    "langs": item.get("translations") or [],
                    "cat": cid,
                }
            )
        meta = data.get("meta") or {}
        last = int(meta.get("last_page") or 1)
        print(f"cat {cid} page {page}/{last} +{len(data.get('data') or [])}")
        if page >= last:
            break
        page += 1
        time.sleep(0.15)
out.write_text(json.dumps(rows, ensure_ascii=False, indent=2), encoding="utf-8")
print("total", len(rows))
