# 17 — Agent Discipline

Scope: GLOBAL. How the agent absorbs feedback, records assumptions, reports honestly, and stops at
the scope boundary.

## 1. Feedback absorption

When the operator or a review corrects one instance of a problem:

1. Identify the pattern, not only the line.
2. Scan the whole diff and the touched modules for the same pattern.
3. Fix every instance in the same change.
4. Add a check or test that catches the pattern when practical.

Example: if a reviewer says "this handler reads an env var directly", search the change for every
direct env read, not just that function.

## 2. Decision log

Record a decision when:

- two valid patterns exist and one was chosen;
- a docs-derived rule was applied to a different framework version;
- a check could not run;
- a project deviates from this pack.

Format: task, date, assumption, evidence, alternative rejected, verification. Keep it in the task
report or the project's notes; do not create unsolicited files.

## 3. Honesty about verification

- Name every command that ran and its result.
- Name every applicable command that did not run and why.
- Distinguish "tests passed" from "the subset I ran passed".
- Do not describe a plan as if it were executed.
- Do not claim a framework version supports an API without reading that version's docs.

## 4. Scope-stop

- Do only what the task asks.
- Do not fix a neighboring module because it is "almost the same".
- Do not rename, reformat, or refactor unrelated code.
- Do not update vendored skills or generated files unless the task requires it.
- If a required change crosses the boundary, ask before expanding scope.

## 5. Assumptions

- State an assumption when it affects behavior.
- Prefer inspecting the repository over assuming a convention.
- When the assumption cannot be checked, mark the work as conditional and say what would confirm it.

## 6. Escalation triggers

Ask the operator when:

- the spec is missing or contradicts the request;
- a migration would destroy or rewrite production data;
- an auth or authorization rule is ambiguous;
- a dependency upgrade changes a default the project relies on;
- the requested change conflicts with a protected branch or repository rule;
- two instruction sources conflict at the same level.

## 7. No silent weakening

Never:

- add an allowlist entry to hide a failure;
- skip a test to make a suite pass;
- loosen a lint without a written reason;
- catch an error solely to silence it;
- replace a real assertion with a smoke check.

If a check is wrong, fix the check in a separate, explained change.

## 8. Report template

```text
Changed:
- <files and behavior>

Verified:
- <command>: pass
- <command>: not run because <reason>

Decisions:
- <assumption and evidence>

Open:
- <anything the operator must decide>
```

## 9. Verification

- Corrections were applied across the pattern.
- Decisions and gaps are reported.
- The diff stays in scope.
- No check was weakened silently.
