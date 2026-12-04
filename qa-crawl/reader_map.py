import subprocess
raw = subprocess.check_output([
    "git", "show",
    "HEAD:seerah-mobile/seerah_app/lib/features/salah/screens/surah_reader_screen.dart",
], cwd=r"c:\Users\abe\Documents\Websites\Seerah")
lines = raw.decode("utf-8").splitlines()
open(r"c:\Users\abe\Documents\Websites\Seerah\qa-crawl\surah_orig.dart", "w", encoding="utf-8").write("\n".join(lines) + "\n")
print("wrote", len(lines))
