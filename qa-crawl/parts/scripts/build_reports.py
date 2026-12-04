"""Builds the deliverables from the analysis results:
  qa-crawl/parts/matrix.csv     one row per part x language
  qa-crawl/parts/coverage.md    per-check Passed / Failed / Blocked + what could not be verified
  cache/summary.json            totals + failing parts/languages (used when writing findings.md)
No network access."""
import csv
import io
import json
import os

from common import CACHE, FREE_PART, LANGS, PARTS, QA
from manual_review import TITLE_REVIEW

prod = json.load(open(os.path.join(CACHE, "results_prod.json"), encoding="utf-8"))
head = json.load(open(os.path.join(CACHE, "results_head.json"), encoding="utf-8"))
R, H = prod["combos"], head["combos"]

CHECKS = [
    ("title", "1. Title shown by the app (bundled data)"),
    ("subtitle", "1b. Subtitle shown by the app (automated checks only)"),
    ("lesson_text", "2. Lesson text (briefingText)"),
    ("key_facts", "4a. Key facts (statementOfFactsText)"),
    ("quiz", "4b. Quiz"),
    ("flashcards", "4c. Flashcards"),
    ("media_video", "3a. Video reachable (live)"),
    ("media_audio", "3b. Audio reachable (live)"),
    ("media_slides", "3c. Slides reachable (live)"),
    ("media_infographic", "3d. Infographic reachable (live)"),
    ("media_thumbnail", "3e. Thumbnail reachable (live)"),
    ("media_mindmap", "3f. Mind map (live; English only by design)"),
    ("access", "5. Free vs paid access for an anonymous caller (live)"),
    ("live_delivery", "Live API returns the same text/quiz/flashcards as the repository"),
    ("progress_quiz_regrade", "6. Progress: quiz re-grade on the server (code review + offline simulation, NOT executed)"),
]
KEYMAP = {"lesson_text": "lesson", "live_delivery": "live_matches_source"}

rows = []
counts = {c: {"PASS": 0, "FAIL": 0, "BLOCKED": 0} for c, _ in CHECKS}
fails = {c: {} for c, _ in CHECKS}
for n in PARTS:
    for lang in LANGS:
        key = "%d|%s" % (n, lang)
        r = R[key]
        row = {"part": n, "lang": lang, "english_title": prod["titles"]["en"][str(n)], "title_shown": prod["titles"][lang][str(n)],
               "evidence": "live production API + repository (origin/main)" if n == FREE_PART else
               "repository data at origin/main only; live delivery of this paid part is BLOCKED (401 without a paid session)"}
        for c, _ in CHECKS:
            if c == "progress_quiz_regrade":
                g = prod["mobile_grade"][lang].get(str(n))
                st = "BLOCKED"
                note = ("code review only, not executed. Simulation: a 100%% correct attempt in this language is re-graded as %s%% by "
                        "/api/mobile-progress/track (it grades against the English quiz); pass mark is 80%%" % g)
            else:
                st, note = r[KEYMAP.get(c, c)]
            if c == "title":
                mr = TITLE_REVIEW.get(n, {}).get(lang)
                if mr:
                    sev, mnote = mr
                    hard = sev == "M" or any(w in mnote for w in ("left in English", "left untranslated", "English in ", "transliterated English", "English transliterated"))
                    if hard:
                        st = "FAIL"
                        note = ("manual review: " + mnote) if note.startswith(("parts_data", "assets/", "parts_titles")) else (note + "; manual review: " + mnote)
                    else:
                        note = "minor (manual review): " + mnote
            if c == "media_slides" and st == "PASS" and lang != "en":
                note += " | NOTE served as full-size PNG for both 'medium' and 'thumb'" if lang != "ar" else ""
            row[c] = st
            row[c + "_note"] = note
            counts[c][st] += 1
            if st == "FAIL":
                fails[c].setdefault(lang, []).append(n)
        delta = []
        for c in ("lesson", "key_facts", "quiz", "flashcards"):
            if H[key][c][0] != r[c][0]:
                delta.append("%s %s->%s" % (c, r[c][0], H[key][c][0]))
        row["pending_local_commit_changes"] = "; ".join(delta)
        rows.append(row)

cols = ["part", "lang", "english_title", "title_shown"]
for c, _ in CHECKS:
    cols += [c, c + "_note"]
cols += ["pending_local_commit_changes", "evidence"]
with open(os.path.join(QA, "matrix.csv"), "w", encoding="utf-8-sig", newline="") as f:
    w = csv.DictWriter(f, fieldnames=cols)
    w.writeheader()
    for row in rows:
        w.writerow(row)

# ── summary ──
summary = {"counts": counts, "fails": fails, "gate": prod["gate_stats"], "mobile_grade_summary": prod["mobile_grade_summary"]}
any_fail = {}
for c in fails:
    for l, ps in fails[c].items():
        for p in ps:
            any_fail.setdefault(l, set()).add(p)
summary["parts_with_any_failure_per_lang"] = {l: len(any_fail.get(l, ())) for l in LANGS}
clean = [(r["part"], r["lang"]) for r in rows if not any(r[c] == "FAIL" for c, _ in CHECKS)]
summary["combos_without_any_fail"] = len(clean)
summary["combos_with_fail"] = len(rows) - len(clean)
json.dump(summary, open(os.path.join(CACHE, "summary.json"), "w", encoding="utf-8"), ensure_ascii=False, indent=1)


def compress(ps):
    ps = sorted(ps)
    out, i = [], 0
    while i < len(ps):
        j = i
        while j + 1 < len(ps) and ps[j + 1] == ps[j] + 1:
            j += 1
        out.append(str(ps[i]) if i == j else "%d-%d" % (ps[i], ps[j]))
        i = j + 1
    return ", ".join(out)


o = io.StringIO()
o.write("# Coverage - parts crawl (100 parts x 15 languages = 1,500 combinations)\n\n")
o.write("Generated by `scripts/build_reports.py`. A combination is only PASS when a script actually checked it.\n\n")
o.write("## What was checked, and against what\n\n")
o.write("- **Live production API** (`https://themuslimman.com`, anonymous GET only): the free part (15) in all 15 languages on all 6 endpoints (90 requests), "
        "353 media files for the free part (1-byte ranged GET each), the paid gate (3,960 requests), 183 edge-case requests and 27 sibling-route requests.\n")
o.write("- **Repository data at `origin/main`** (exported with `git show`, nothing in the repo was changed): lesson text, key facts, quizzes and flashcards for all 100 parts x 15 languages. "
        "`origin/main` was used, not the working tree, because the free part served by production is byte-identical to `origin/main` in all 15 languages "
        "(60 of 60 comparisons) while the working tree (one unpushed commit ahead) matches in only 44 of 60. "
        "Results for the working tree are in `cache/results_head.json`; the `pending_local_commit_changes` column of the matrix shows where it differs.\n")
o.write("- **App source (working tree)**: titles and subtitles are bundled in the app (`parts_data.dart`, `parts_titles_fr.dart`, `assets/i18n/<lang>.json`), not fetched from the API.\n")
o.write("- **English quizzes and flashcards** live in R2, not in the repository. They were checked from the local copies `scripts/ar-source/en-quizzes.json` and `en-flashcards.json`, "
        "which are identical to the live API for the free part; for the other 99 parts that equality could not be confirmed.\n\n")
o.write("- **Access check depth**: every paid part was requested anonymously on all 6 endpoints in en, ar, fr, ur and bn (99 x 6 x 5), and on the content endpoint in the other 10 languages (99 x 10). "
        "The access PASS for those 10 languages therefore rests on 1 of 6 endpoints per part; the note column says which endpoints were hit.\n\n")
o.write("## Totals per check\n\n| Check | Passed | Failed | Blocked |\n|---|---:|---:|---:|\n")
for c, label in CHECKS:
    o.write("| %s | %d | %d | %d |\n" % (label, counts[c]["PASS"], counts[c]["FAIL"], counts[c]["BLOCKED"]))
o.write("\nCombinations with no FAIL in any check: **%d of 1,500**; with at least one FAIL: **%d**.\n\n" % (summary["combos_without_any_fail"], summary["combos_with_fail"]))
o.write("## Blocked - could not be verified without a paid session\n\n")
o.write("Only part 15 is free. For the other 99 parts every content endpoint answers `401 {\"error\":\"Authentication required\"}` to an anonymous caller, so for those 1,485 combinations:\n\n")
o.write("- **Media (video, audio, slides, infographics, thumbnails, mind maps): BLOCKED.** Whether each file exists in storage, is reachable, is the right language, "
        "or silently falls back to the English audio track was not checked for any paid part. The server builds Arabic and translated video/infographic URLs without checking the file exists, "
        "so a missing file would only show up as a player error.\n")
o.write("- **Live delivery of text, quiz and flashcards: BLOCKED.** They were checked in the repository at `origin/main` instead; that production serves exactly that data was confirmed for part 15 only.\n")
o.write("- **Arabic study guide and English report/study guide text** come from R2 and were only seen for part 15.\n")
o.write("- **What a paying user gets for part numbers 0 and 101, or after their access lapses: BLOCKED.**\n")
o.write("- **Progress (check 6): not executed at all.** No account was created and nothing was written. It is a code review of the app and of `/api/mobile-progress/*`, "
        "plus an offline simulation of the server's quiz re-grade. All 1,500 rows are marked BLOCKED for that column.\n")
o.write("- **Access for a signed-in but unpaid account, an unverified e-mail account, an expired subscription: BLOCKED** (needs accounts). Only the anonymous caller was exercised.\n\n")
o.write("## Not covered by any script\n\n")
o.write("- Subtitles were machine-checked (present, translated, right script) but not read one by one; the 1,500 titles were.\n")
o.write("- Translation quality of the lesson text was sampled by reading parts 15, 50 and 88 in every language and then searching all parts for the error classes found. "
        "It is not a full linguistic review; a PASS in `lesson_text` means none of the automated checks failed, not that a native speaker approved the text.\n")
o.write("- The visual content of videos, slides and infographics (is the picture in the right language, is it the right part) was not inspected; only reachability, content type and size.\n")
o.write("- The app was not run; rendering statements (for example how a malformed heading displays) come from reading the Flutter code.\n\n")
o.write("## Parts with failures, per check and language\n\n")
for c, label in CHECKS:
    if not fails[c]:
        continue
    o.write("### %s\n\n" % label)
    for l in LANGS:
        if l in fails[c]:
            o.write("- **%s** (%d): %s\n" % (l, len(fails[c][l]), compress(fails[c][l])))
    o.write("\n")
open(os.path.join(QA, "coverage.md"), "w", encoding="utf-8").write(o.getvalue())
print(json.dumps(counts))
print(summary["combos_without_any_fail"], summary["combos_with_fail"], summary["parts_with_any_failure_per_lang"])
