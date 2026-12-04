"""Re-runs the whole parts crawl in order. Every step is cached / idempotent.

  python run_all.py            # everything (live stages only fetch what is not cached yet)
  python run_all.py --offline  # skip the live crawl, rebuild analysis + reports from the cache

Order:
  1. export_rev.py origin/main      copy the production revision of the content files into cache/local/
  2. dump_ts_data.mjs (x2)          TypeScript content modules -> JSON (origin/main and working tree)
  3. crawl_live.py                  anonymous GETs against production (<=4 concurrent, cached)
  4. compare_revs.py                which revision does production serve?
  5. analyze.py (QA_REV=prod, head) every check -> cache/results_<rev>.json
  6. brief.py / evidence.py / live_report.py / dump_titles.py   human-readable digests in cache/
  7. build_reports.py               matrix.csv, coverage.md
findings.md is written by hand from those digests and is not regenerated.
Nothing outside qa-crawl/parts/ is written; the repository is only read (git show, file reads).
"""
import os
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(HERE, "..", "..", ".."))
LOCAL = os.path.join(HERE, "..", "cache", "local")


def run(args, env=None, cwd=HERE):
    print(">>", " ".join(args), flush=True)
    e = dict(os.environ)
    e.update(env or {})
    r = subprocess.run(args, cwd=cwd, env=e)
    if r.returncode != 0:
        sys.exit(r.returncode)


offline = "--offline" in sys.argv
py = sys.executable
run([py, "export_rev.py", "origin/main"])
node = ["node", "--experimental-strip-types", "--no-warnings", os.path.join(HERE, "dump_ts_data.mjs")]
run(node + [os.path.join(LOCAL, "rev_origin_main"), os.path.join(LOCAL, "prod")], cwd=ROOT)
run(node, cwd=ROOT)
if not offline:
    run([py, "crawl_live.py", "free", "media", "extras", "edge", "gate"])
run([py, "compare_revs.py"])
run([py, "analyze.py"], env={"QA_REV": "prod"})
run([py, "analyze.py"], env={"QA_REV": "head"})
for s in ("brief.py", "evidence.py", "live_report.py", "dump_titles.py", "build_reports.py"):
    run([py, s])
print("done")
