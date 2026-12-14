"""Parse `pdftotext -raw` output of the Oxford 3000 / 5000 PDFs into structured entries.

Usage: python -I parse_oxford.py <oxford3000.raw.txt> <oxford5000.raw.txt> <out.json>
"""
import json
import re
import sys

LEVEL = r"(?:A1|A2|B1|B2|C1)"
POS_WORDS = [
    "indefinite article", "definite article", "infinitive marker", "auxiliary v.", "modal v.", "linking v.",
    "ordinal number", "number", "noun.", "adj.", "adv.", "prep.", "pron.", "det.", "conj.", "exclam.", "n.", "v.",
]
POS_ALT = "|".join(re.escape(p) for p in POS_WORDS)
POS_RE = re.compile(rf"(?:^|\s)((?:{POS_ALT})(?:/(?:{POS_ALT}))*)(?=[\s,]|$)")
SENSE_RE = re.compile(rf"(.+?)\s+({LEVEL})(?:,\s*|$)")
ENDS_ENTRY = re.compile(rf"\b{LEVEL}$")


def parse_entry(text):
    # Headword may carry a sense note in parentheses, which can itself contain words like "n."
    paren_end = text.rfind(")")
    search_from = paren_end + 1 if paren_end != -1 and text.find("(") < paren_end else 0
    m = None
    for cand in POS_RE.finditer(text, search_from):
        if cand.start(1) > 0:  # headword itself may be a POS word, e.g. "number"
            m = cand
            break
    if not m:
        return None
    head = text[: m.start(1)].strip().rstrip(",")
    rest = text[m.start(1):]
    senses = []
    for pos_part, level in SENSE_RE.findall(rest):
        poses = [("n." if p.strip() == "noun." else p.strip()) for p in re.split(r"[,/]", pos_part) if p.strip()]
        senses.append({"pos": poses, "level": level})
    if not head or not senses:
        return None
    note = None
    nm = re.match(r"^(.*?)\s*\((.+)\)$", head)
    if nm:
        head, note = nm.group(1), nm.group(2)
    homograph = None
    hm = re.match(r"^(.*?[a-z])(\d)$", head)
    if hm:
        head, homograph = hm.group(1), int(hm.group(2))
    entry = {"word": head, "senses": senses, "level": min(s["level"] for s in senses)}
    if note:
        entry["note"] = note
    if homograph:
        entry["homograph"] = homograph
    return entry


def parse_file(path, source):
    entries, rejects, buf = [], [], ""
    with open(path, encoding="utf-8") as f:
        lines = [l.replace(" ", " ").replace("’", "'").replace("™", "").strip() for l in f]
    started = False
    for line in lines:
        if not line or "Oxford University Press" in line or line.startswith("The Oxford"):
            continue
        if not started:
            # skip intro sentences until the first real entry line
            if re.search(rf"\b{LEVEL}$", line) and POS_RE.search(line) and len(line) < 60:
                started = True
            else:
                continue
        buf = (buf + line) if buf.endswith("/") else (f"{buf} {line}" if buf else line)
        if ENDS_ENTRY.search(buf):
            e = parse_entry(buf)
            if e:
                e["list"] = source
                entries.append(e)
            else:
                rejects.append(buf)
            buf = ""
    if buf:
        rejects.append(buf)
    return entries, rejects


def main():
    p3, p5, out = sys.argv[1:4]
    e3, r3 = parse_file(p3, "oxford3000")
    e5, r5 = parse_file(p5, "oxford5000")
    words = e3 + e5
    for i, w in enumerate(words, 1):
        w["id"] = i
        w["pos"] = list(dict.fromkeys(p for s in w["senses"] for p in s["pos"]))
    ordered = [{k: w[k] for k in ("id", "word", "homograph", "note", "pos", "level", "senses", "list") if k in w} for w in words]
    with open(out, "w", encoding="utf-8") as f:
        json.dump(ordered, f, ensure_ascii=False, indent=1)
    by_level = {}
    for w in words:
        by_level[w["level"]] = by_level.get(w["level"], 0) + 1
    print(f"3000 list: {len(e3)} entries, 5000 extra: {len(e5)} entries, total {len(words)}")
    print("by lowest level:", dict(sorted(by_level.items())))
    print("unique headwords:", len({w['word'].lower() for w in words}))
    print("rejected:", len(r3) + len(r5))
    for r in (r3 + r5)[:30]:
        print("  REJECT:", r)


if __name__ == "__main__":
    main()
