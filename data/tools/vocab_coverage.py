"""Which Oxford headwords of a level are not taught yet.

Usage: python -I data/tools/vocab_coverage.py A2
"""
import glob
import json
import pathlib
import sys

ROOT = pathlib.Path(__file__).resolve().parents[2]
level = sys.argv[1]
used = set()
for f in glob.glob(str(ROOT / "data" / "content" / "*.txt")):
    for line in open(f, encoding="utf-8"):
        if line.strip() and not line.startswith(("#", "@")) and "|" in line:
            used.add(line.split("|")[0].strip().lower())
ox = json.loads((ROOT / "data" / "oxford-words.json").read_text(encoding="utf-8"))
words = sorted({e["word"] for e in ox if e["level"] == level})
left = [w for w in words if w.lower() not in used]
print(f"{level}: {len(words) - len(left)}/{len(words)} taught, {len(left)} left")
if left:
    print(", ".join(left))
