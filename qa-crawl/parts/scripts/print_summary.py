"""Prints a compact ASCII summary of cache/summary.json (console-safe)."""
import json
import os

from build_reports import compress  # noqa: F401  (also rebuilds the reports)
from common import CACHE, LANGS

s = json.load(open(os.path.join(CACHE, "summary.json"), encoding="utf-8"))
for c, f in s["fails"].items():
    if not f:
        continue
    print(c, {l: len(f[l]) for l in LANGS if l in f})
for c in ("title", "subtitle"):
    for l in LANGS:
        if l in s["fails"][c]:
            print("  ", c, l, compress(s["fails"][c][l]))
print("any-fail parts per lang", s["parts_with_any_failure_per_lang"])
print("combos clean/with fail", s["combos_without_any_fail"], s["combos_with_fail"])
