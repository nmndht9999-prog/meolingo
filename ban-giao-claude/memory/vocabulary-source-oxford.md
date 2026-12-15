---
name: vocabulary-source-oxford
description: English App word list should come from Oxford (Oxford 3000/5000 headwords with CEFR levels)
metadata:
  node_type: memory
  type: project
  originSessionId: f4a3c186-00b7-4a10-8a27-0188c0f01daa
  modified: 2026-12-15T06:31:07.237Z
---

On 2026-12-14 the user decided the app's vocabulary should be taken from Oxford, i.e. the Oxford 3000 / Oxford 5000 word lists (headword, part of speech, CEFR A1–C1).

**Why:** They want a recognised, level-graded word set rather than an invented one.
**How to apply:** Use only the headword list + CEFR level from Oxford. Write the app's own Vietnamese meanings, examples and topic grouping; never copy Oxford dictionary definitions, examples or audio (copyrighted by OUP). Pronunciation audio is our own Kokoro recordings (data/tools/make_audio.py), with iOS text-to-speech only as fallback. As of 2026-12-15: A1 (900 words) and A2 (793) are written; the user asked to pause after A2, B1/B2/C1 come later, and C2 has no Oxford list (needs a source decision). Fine for the user's personal sideloaded app; if they ever publish on the App Store, flag that OUP permission (or an openly licensed list such as NGSL) is needed. Related: [[ios-build-and-install-path]].
