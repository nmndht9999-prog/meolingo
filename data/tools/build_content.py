"""Build the app's content.json from the hand-written lesson files in data/content/.

Every word is checked against the Oxford 3000/5000 list (data/oxford-words.json):
it must exist there, and its Oxford level must not be above the level it is taught at.

Usage (from the project root):  python data/tools/build_content.py
"""
import json
import pathlib
import sys

ROOT = pathlib.Path(__file__).resolve().parents[2]
SRC = ROOT / "data" / "content"
OXFORD = ROOT / "data" / "oxford-words.json"
OUT = ROOT / "EnglishApp" / "Resources" / "content.json"
ORDER = ["A1", "A2", "B1", "B2", "C1", "C2"]

LEVELS = [  # word counts come from the Oxford lists (lowest level of each headword)
    {"code": "A1", "name": "Mới bắt đầu", "oxfordWords": 902, "color": "22B35E"},
    {"code": "A2", "name": "Sơ cấp", "oxfordWords": 801, "color": "14A3B8"},
    {"code": "B1", "name": "Trung cấp", "oxfordWords": 701, "color": "2F80ED"},
    {"code": "B2", "name": "Trung cao cấp", "oxfordWords": 1300, "color": "7C4DEB"},
    {"code": "C1", "name": "Cao cấp", "oxfordWords": 1297, "color": "F08A0C"},
    # C2: Oxford 3000/5000 has no C2 list. C2 teaches words that Cambridge English Vocabulary
    # Profile marks C2 (data/evp-c2-words.json) and Academic Word List headwords (Coxhead 2000,
    # data/awl-words.json) that A1–C1 do not already teach.
    {"code": "C2", "name": "Thành thạo", "oxfordWords": 62, "color": "C2185B"},
]
AWL = ROOT / "data" / "awl-words.json"
EVP_C2 = ROOT / "data" / "evp-c2-words.json"
# Cambridge EVP words for A1–C1 that the Oxford lists do not have (word + lowest EVP level).
EVP = ROOT / "data" / "evp-words.json"
# Cambridge EVP phrasal verbs (A1–C2), phrase + lowest EVP level. Kept on the local machine only, like the other lists.
EVP_PHRASAL = ROOT / "data" / "evp-phrasal-verbs.json"


def main():
    oxford = {}
    for e in json.loads(OXFORD.read_text(encoding="utf-8")):
        oxford.setdefault(e["word"].lower(), []).append(e["level"])
        if ", " in e["word"]:  # "a, an" also counts as "a" and "an"
            for part in e["word"].lower().split(", "):
                oxford.setdefault(part, []).append(e["level"])

    awl = {e["word"].lower() for e in json.loads(AWL.read_text(encoding="utf-8"))["words"]}
    evp_c2 = {e["word"].lower() for e in json.loads(EVP_C2.read_text(encoding="utf-8"))["words"]}
    for e in json.loads(EVP.read_text(encoding="utf-8"))["words"]:
        oxford.setdefault(e["word"].lower(), []).append(e["level"])
    if EVP_PHRASAL.exists():
        for e in json.loads(EVP_PHRASAL.read_text(encoding="utf-8"))["words"]:
            oxford.setdefault(e["word"].lower(), []).append(e["level"])
            if e["level"] == "C2":
                evp_c2.add(e["word"].lower())

    topics, errors, seen = [], [], set()
    for path in sorted(SRC.glob("*.txt")):
        level, topic, lesson = None, None, None
        for n, raw in enumerate(path.read_text(encoding="utf-8").splitlines(), 1):
            line = raw.strip()
            if not line or line.startswith("#"):
                continue
            where = f"{path.name}:{n}"
            if line.startswith("@level"):
                level = line.split()[1]
                continue
            parts = [p.strip() for p in line.split("|")]
            if line.startswith("@topic"):
                tid, title, title_vi, emoji, color = parts
                topic = {"id": tid.split()[1], "level": level, "title": title, "titleVi": title_vi,
                         "emoji": emoji, "color": color, "lessons": []}
                topics.append(topic)
                continue
            if line.startswith("@lesson"):
                title, title_vi = parts
                lesson = {"id": f"{topic['id']}-{len(topic['lessons']) + 1}", "title": title.split(None, 1)[1],
                          "titleVi": title_vi, "words": []}
                topic["lessons"].append(lesson)
                continue
            if len(parts) != 7:
                errors.append(f"{where}: expected 7 fields, got {len(parts)}")
                continue
            en, ipa, pos, vi, ex, ex_vi, emoji = parts
            key = en.lower()
            if key in seen:
                errors.append(f"{where}: '{en}' is used twice")
            seen.add(key)
            levels = oxford.get(key)
            if level == "C2":
                if key not in awl and key not in evp_c2:
                    errors.append(f"{where}: '{en}' is neither EVP C2 nor in the Academic Word List")
            elif not levels:
                errors.append(f"{where}: '{en}' is not in the Oxford 3000/5000 list or Cambridge EVP")
            elif ORDER.index(min(levels, key=ORDER.index)) > ORDER.index(level):
                errors.append(f"{where}: '{en}' is Oxford {min(levels)} but taught at {level}")
            if en.lower() not in ex.lower() and not any(f in ex.lower() for f in irregular_forms(en)):
                print(f"  note {where}: example does not contain '{en}' literally")
            lesson["words"].append({"id": key, "en": en, "ipa": ipa, "pos": pos, "vi": vi,
                                    "example": ex, "exampleVi": ex_vi, "emoji": emoji})

    if errors:
        print("\n".join(errors))
        sys.exit(1)
    # The app shows "N từ" for each level, so give it the number of cards it really teaches.
    # A level with no content keeps 0, which the app shows as "coming soon".
    taught = {}
    for t in topics:
        taught[t["level"]] = taught.get(t["level"], 0) + sum(len(l["words"]) for l in t["lessons"])
    levels = [{**info, "oxfordWords": taught.get(info["code"], 0)} for info in LEVELS]
    OUT.parent.mkdir(parents=True, exist_ok=True)
    OUT.write_text(json.dumps({"version": 1, "levels": levels, "topics": topics}, ensure_ascii=False, indent=1),
                   encoding="utf-8")
    words = sum(len(l["words"]) for t in topics for l in t["lessons"])
    lessons = sum(len(t["lessons"]) for t in topics)
    print(f"OK: {len(topics)} topics, {lessons} lessons, {words} words -> {OUT.relative_to(ROOT)}")


def irregular_forms(word):
    return {"tooth": ["teeth"], "child": ["children"], "wake": ["wake"], "parent": ["parents"]}.get(word.lower(), [])


if __name__ == "__main__":
    main()
