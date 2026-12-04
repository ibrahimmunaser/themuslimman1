"""Copies the server content files of a git revision into the QA cache (read-only on the repo).

The local branch is one commit ahead of origin/main and that commit rewrites the lesson
data, so "what production serves" has to be checked against origin/main, not the working tree.

Usage: python export_rev.py [rev]      (default origin/main) -> cache/local/rev_<rev>/...
"""
import os
import subprocess
import sys

from common import LOCAL, PACK_LANGS, ROOT

rev = sys.argv[1] if len(sys.argv) > 1 else "origin/main"
out_root = os.path.join(LOCAL, "rev_" + rev.replace("/", "_"))
files = ["lib/part-content-data.ts", "lib/part-content-data-ar.ts", "lib/part-content-data-fr.ts"]
files += ["data/i18n/%s.json" % l for l in PACK_LANGS]
for kind in ("ar-quizzes", "fr-quizzes", "ar-flashcards", "fr-flashcards"):
    for b in ("01-25", "26-50", "51-75", "76-100"):
        files.append("lib/%s/batch-%s.ts" % (kind, b))
files += ["lib/part-titles-ar.ts", "lib/part-titles-fr.ts", "lib/types.ts",
          "scripts/ar-source/en-quizzes.json", "scripts/ar-source/en-flashcards.json",
          "seerah-mobile/seerah_app/lib/features/course/data/revised_key_facts.dart"]
for f in files:
    dst = os.path.join(out_root, f.replace("/", os.sep))
    os.makedirs(os.path.dirname(dst), exist_ok=True)
    r = subprocess.run(["git", "show", "%s:%s" % (rev, f)], cwd=ROOT, capture_output=True)
    if r.returncode != 0:
        print("MISSING in %s: %s (%s)" % (rev, f, r.stderr.decode("utf-8", "replace").strip()[:80]))
        continue
    with open(dst, "wb") as fh:
        fh.write(r.stdout)
print("exported", len(files), "files of", rev, "to", out_root)
print(subprocess.run(["git", "rev-parse", "--short", rev], cwd=ROOT, capture_output=True, text=True).stdout.strip())
