"""Why each wrong option is wrong, read from data/explain/*.txt and attached to choice and reading questions.

Line format: question id | wrong option = reason | wrong option = reason | …
The build stops when a wrong option has no reason, or a line names an option or question that does not exist.
"""
from pathlib import Path

FOLDER = Path(__file__).resolve().parents[1] / "explain"


def load(pattern):
    """(question id -> {option: reason}, problems)"""
    notes, problems = {}, []
    for path in sorted(FOLDER.glob(pattern)):
        for n, line in enumerate(path.read_text(encoding="utf-8").splitlines(), 1):
            if not line.strip() or line.startswith("#"):
                continue
            qid, *parts = [p.strip() for p in line.split(" | ")]
            if qid in notes:
                problems.append(f"{path.name}:{n}: {qid} appears twice")
            reasons = {}
            for part in parts:
                option, sep, reason = part.partition(" = ")
                if not sep or not reason.strip():
                    problems.append(f"{path.name}:{n}: no reason in '{part}'")
                    continue
                if option.strip() in reasons:
                    problems.append(f"{path.name}:{n}: '{option}' appears twice")
                reasons[option.strip()] = reason.strip()
            notes[qid] = reasons
    return notes, problems


def attach(notes, questions):
    """Set q["optionNotes"] (same order as the options, "" for the right one).
    questions: (id, question dict, index of the right option)."""
    problems, used = [], set()
    for qid, q, right in questions:
        reasons = dict(notes.get(qid, {}))
        used.add(qid)
        result = []
        for i, option in enumerate(q["options"]):
            reason = "" if i == right else reasons.pop(option, "")
            if i != right and not reason:
                problems.append(f"{qid}: no reason for '{option}'")
            result.append(reason)
        for option in reasons:
            problems.append(f"{qid}: '{option}' is not a wrong option")
        q["optionNotes"] = result
    return problems + [f"{qid}: unknown question" for qid in notes if qid not in used]
