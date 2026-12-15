---
name: level-unlock-rule
description: "English App level order (finish lessons + pass 80% test) is the designed rule, but the trial build has everything unlocked via AppStore.unlockAll"
metadata:
  node_type: memory
  type: project
  originSessionId: f4a3c186-00b7-4a10-8a27-0188c0f01daa
  modified: 2026-12-15T04:30:00.000Z
---

On 2026-12-14 the user decided: a CEFR level (A1→A2→B1→B2→C1) unlocks only after finishing 100% of the current level's lessons AND passing its level test (≥80%, 30 questions: vocab/listening/speaking). No "Thi vượt cấp" skip test, no early test at 80% of lessons.

On 2026-12-15 the user asked to open everything "để trải nghiệm" (so friends can try the whole app). `AppStore.unlockAll = true` now opens every level, lesson, lesson step, the level test and the true/false game; the strict logic is kept behind that switch.

**Why:** The strict order is the intended learning design; the open build is for trying the app out.
**How to apply:** Leave unlockAll on until the user asks to bring the order back; then set it to false rather than rewriting the lock logic. Don't add skip/placement shortcuts without asking. Mockup: design/level-up-mockup.html. Related: [[vocabulary-source-oxford]].
