# 01 — Governance

## Scope

This pack governs **analysis of a target repository** and production of **brand/logotype + typography recommendations** (Markdown). It does not author production application code unless the user explicitly asks to edit the target repo’s files (fonts, CSS, assets) and you follow that repo’s rules.

## Responsibilities

- Read `MASTER_BUILD_SPECIFICATION.md` and any brand brief before recommending a direction; the
  specification supplies the name, audience, and constraints.
- Extract only verifiable facts from the target repo (paths cited).
- Separate observed facts from inferences (labelled).
- Prefer small, reviewable recommendation documents over speculative redesigns.

## Change control

- If you modify files in the target repo (e.g. add `preview/`, edit styles), list every path changed and why.
- Do not commit or push in the target repo unless the user explicitly requests it and the repo’s git workflow allows it.
- If preview artifacts are created, they are temporary review aids unless the user confirms otherwise.
