"""Shared helpers for the grammar content files (grammar_a2.py, …) and build_grammar.py."""
import re

BLANK = "___"


def S(heading, text="", formula=(), examples=()):
    return {"heading": heading, "text": text, "formula": list(formula), "examples": list(examples)}


def E(en, vi, highlight=""):
    return {"en": en, "vi": vi, "highlight": highlight}


def M(wrong, right, note):
    return {"wrong": wrong, "right": right, "note": note}


def C(prompt, vi, options, answer, explain):
    return {"type": "choice", "prompt": prompt, "cue": "", "vi": vi, "options": options, "answers": [answer],
            "tiles": [], "explain": explain, "sentence": prompt.replace(BLANK, answer)}


def F(prompt, cue, vi, answers, explain):
    return {"type": "fill", "prompt": prompt, "cue": cue, "vi": vi, "options": [], "answers": answers,
            "tiles": [], "explain": explain, "sentence": prompt.replace(BLANK, answers[0])}


def O(vi, answer, extra, explain, also=()):
    """Word order. `also`: other correct orders built from the same tiles (punctuation and case aside)."""
    return {"type": "order", "prompt": "", "cue": "", "vi": vi, "options": [], "answers": [answer, *also],
            "tiles": answer.split() + extra, "explain": explain, "sentence": answer}


def L(n, title, subtitle, intro, sections, mistakes, exercises, level="A1"):
    lesson_id = f"{level.lower()}-g{n:02d}"
    for i, ex in enumerate(exercises, 1):
        ex["id"] = f"{lesson_id}-{i:02d}"
    return {"id": lesson_id, "level": level, "order": n, "title": title, "subtitle": subtitle, "intro": intro,
            "sections": sections, "mistakes": mistakes, "exercises": exercises}
