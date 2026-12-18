---
name: c2-source-and-build-runner
description: MeoLingo C2 vocabulary comes from the Academic Word List; build runner is macos-15 (arm64) since 2026-12-16, owner-approved after Intel shortages
metadata:
  node_type: memory
  type: project
  originSessionId: a63f1db4-b51d-49b9-851b-89c5357f0476
  modified: 2026-12-16T15:29:14.832Z
---

On 2026-12-16 (owner asleep, full auto-approval) C2 was built from the Academic Word List (Coxhead 2000, Victoria University of Wellington), saved as data/awl-words.json; build_content.py validates C2 words against it. Only AWL headwords not already taught in A1–C1 are used (62 words).

Runner history: on 2026-12-15 the owner chose "Giữ máy Intel" (keep macos-15-intel). On 2026-12-16, after 6 straight "job was not acquired" failures on Intel, the owner answered "Đổi sang arm64": build-ipa.yml and record-demo.yml now use `macos-15`.

**Why:** Owner wants official sources (see [[official-sources-required]]) and decides the runner question explicitly.
On 2026-12-18, after 3 straight arm64 "job was not acquired" failures on the public repo, the owner answered "Đổi đi": build-ipa.yml uses `macos-15-intel` again (the 16/12 Intel failures were really the private repo running out of minutes).

**How to apply:** Keep `macos-15-intel` for build-ipa.yml; on runner shortage rerun the job. Don't switch runners again without asking. Grammar levels were checked against Cambridge English Grammar Profile (data/doi-chieu-ngu-phap-EGP.md).

Repo history: on 2026-12-18 the owner chose their own account as the main repo: `nmndht9999-prog/meolingo` is now PUBLIC (free macOS minutes), recreated from a clean history without the Oxford/EVP word lists (`data/oxford-words.json`, `data/evp-words.json`, `data/evp-c2-words.json`, now in .gitignore and kept only on local machines). Old clones must re-clone. Private backup with full history: `nmndht9999-prog/meolingo-private` (do not push). `truongbuom02-cyber/meolingo` belongs to the previous owner; not used. Never commit those three lists.
