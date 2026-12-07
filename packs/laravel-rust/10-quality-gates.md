# QUALITY GATES: Before Considering Work Complete

All the following conditions MUST be met before any task is considered complete.

---

## Mandatory Quality Gates

1. [ ] Code follows existing patterns (has analogous examples in the codebase or a canonical
       snippet: `12-project-specific/canonical-snippets.md`).
2. [ ] Static analysis passes: `cargo clippy --all-targets --all-features -- -D warnings`.
3. [ ] Formatting passes: `cargo fmt --check`.
4. [ ] Relevant tests pass (only if tests were requested/run).
5. [ ] No unrelated code was modified.
6. [ ] Code style matches neighboring files.
7. [ ] No comments were added unless asked.
8. [ ] No secrets or sensitive data were introduced.
9. [ ] Scope is limited to the requested feature.
10. [ ] All naming conventions followed.
11. [ ] No speculative changes were made.
12. [ ] No `dbg!()`, `println!()`, `todo!()`, `unimplemented!()`, or unjustified `panic!()` in
        committed code (see `11-forbidden-behavior.md`, single source of truth).
13. [ ] File organization respects the feature's context (`03-architecture.md`).
14. [ ] `MASTER_BUILD_SPECIFICATION.md` was read before writing code, or, if it was missing, it
        was created (complete, detailed, precise) via operator Q&A and confirmed before any code.
15. [ ] Senior self-review done (rubric below), every condition traced on both branches, diff
        read as a reviewer, not as its author.
16. [ ] Edge-case probes applied to every touched code path (see `15-edge-cases.md`), boundaries
        tested or explicitly designed for.
17. [ ] Multi-layer feature decomposed into ordered phases, each verified before advancing (see
        `18-planning-and-safe-change.md`).
18. [ ] Contract discipline kept in the same change (handler input ↔ validation struct ↔ model
        columns ↔ Inertia props: see `20-frontend-and-contracts.md` where a frontend exists).
19. [ ] Change reproducible in a clean environment (`Cargo.lock`, `cargo build --locked`, fresh
        database migration) and, for any user-visible flow, verified end-to-end (see
        `21-state-delivery-environment.md`).
20. [ ] Decision log present: key decisions, assumptions, and anything that was NOT verified are
        surfaced to the operator (see `17-agent-discipline.md`).
21. [ ] No dead code: every type, function, parameter, field, and import is used by the use case
        (Necessity Ladder, `03-architecture.md`; `11-forbidden-behavior.md`).
22. [ ] No `unwrap()`/`expect()` on user input, I/O, or database results where an error should
        propagate; every remaining `expect()` names an invariant that makes it unreachable
        (`04-coding-standards.md`).
23. [ ] Anti-AI-slop gate for UI copy, user-facing text, and prose output: the anti-slop filter
        (`.opencode/skills/antislop/SKILL.md` + the relevant concern skill: `antislop-copywriting`,
        `antislop-ui`, `antislop-code`) is loaded BEFORE writing, the output is free of AI-slop
        patterns, and the filter's Delivery Gate ran before finalizing (rules live in the filter,
        not rewritten here). If the filter is not installed, obtain the vendored system from the
        manifesting repository (upstream miqdadbadjuber/anti-slop, MIT) or apply its Empty AI
        Vocabulary rules manually and log the filter's absence in the decision log (see below).

---

## Anti-AI-Slop Gate (UI / Copy / Prose)

The anti-AI-slop system is a vendored filter (MIT, upstream miqdadbadjuber/anti-slop). It is
the canonical rule set for detecting machine-marketing prose and is **NOT rewritten into these
modules**, the rules live in the filter's own skills:

- Load `.opencode/skills/antislop/SKILL.md` (core) + the concern skill
  (`antislop-copywriting` for copy/text, `antislop-ui` for UI work, `antislop-code` for
  code comments) before writing UI copy, user-facing text, or prose-heavy output.
- Run the filter's Delivery Gate before considering such output final. Output carrying
  AI-slop patterns, such as marketing buzzwords (the Empty AI Vocabulary list in the
  copywriting skill), un-evidenced claims, or generic filler, is NOT done.
- If the filter is not installed at `.opencode/skills/antislop/`, obtain the vendored system
  from the manifesting repository (upstream miqdadbadjuber/anti-slop, MIT), or state the
  absence explicitly in the decision log and apply the Empty AI Vocabulary rules manually. Do not
  silently skip the gate.

---

## Senior Self-Review Rubric

Before considering any task complete, read your own diff **as a senior reviewer**, not as its
author. Answer each dimension with **PASS / FAIL + evidence**. Any FAIL blocks finalize:

- **Correctness**: trace every condition through both branches mentally; verify each error path
  surfaces (not swallowed), each return is the right type, and no statement is dead.
- **Boundaries**: the probes from `15-edge-cases.md` were actually run (missing/empty/`None`,
  collisions, missing vs deleted records, permissions, large data, concurrency).
- **Minimalism & scope**: the diff is the smallest possible change; no unrelated files, no
  speculative edits, no dead code (see `11-forbidden-behavior.md`).
- **Readability & naming**: a stranger reading only the diff can reconstruct the intent; any
  line needing a comment is rewritten instead (self-explanatory rule, `04-coding-standards.md`).
- **Security requirements held**, no new trust of input without validation, authorization still
  decided server-side (`07-security.md`).
- **Data held**: migrations keep constraints/indexes, queries avoid N+1, performance lens from
  `13-database.md` applied.
- **Verifiable claim**: you can state what you changed, why, and how you know it is right
  (static analysis + the tests/probes you actually ran).

A self-review that cannot produce evidence for a dimension is itself a FAIL: investigate, do
not rationalize. This rubric complements (does not replace) the gate checklist above and the
human-review triggers below.

---

## Verification Decision Tree

```
Have I finished a coding task?
├── Did I read the build specification (MASTER_BUILD_SPECIFICATION.md), or create it via operator Q&A?
│   └── NO → Read/create it. Do not finalize.
├── Did I run static analysis and formatting?
│   └── NO → Run cargo clippy and cargo fmt --check now. Do not finalize.
├── Did I test what I changed (if requested)?
│   └── NO → Run relevant tests. Do not finalize.
├── Did I modify only files relevant to this feature?
│   └── NO → Revert unrelated changes. Do not finalize.
├── Does my code follow existing project patterns?
│   └── NO → Find an analogue and align. Do not finalize.
├── Is every type/method/signature I use verified to exist in the installed guide or the codebase?
│   └── NO → Open the real guide/snippet and verify. Do not finalize.
├── Did I leave debug output, todo!/unimplemented!, or dead code?
│   └── YES → Remove it. Do not finalize.
└── Everything passes → Finalize.
```

---

## Final Verification Checklist

1. All files created/modified are necessary.
2. Code follows all project conventions.
3. Static analysis and formatting pass.
4. No speculative changes were made.
5. Scope is limited to the requested feature.
6. `MASTER_BUILD_SPECIFICATION.md` existed (or was created and confirmed) before coding, no
   assumptions contradict it.
7. Self-audit against the Master Self-Audit Checklist (root `ai-instructions.md`, section 10).

---

## Project-Specific Quality Gates

For the laravel-rust pack, the following gates apply unless the project overrides them in
`MASTER_BUILD_SPECIFICATION.md`:

- [ ] `cargo clippy --all-targets --all-features -- -D warnings` passes.
- [ ] `cargo fmt --check` passes.
- [ ] `cargo test` passes for the tests the change touches (full suite only when asked).
- [ ] Frontend projects: the `package.json` check command (commonly `npm run check`) passes.
- [ ] No references to non-existent types, methods, attributes, or macros; every framework API
      is confirmed in the installed framework skill or the installed `laravel-rust` guide.
- [ ] No dead code introduced (Necessity Ladder, `03-architecture.md`).
- [ ] No raw SQL string built by concatenating input; no data access that bypasses the model's
      typed queries without a documented reason (`13-database.md`).
- [ ] No `unwrap()`/`expect()` on fallible user input, network, filesystem, or database results
      outside a proven invariant.

---

## CI Pipeline (GitHub Actions)

`.github/workflows/` runs the following on push/PR to `develop` and `main` (see `08-git.md`):

| Workflow | Command | Purpose |
|----------|---------|---------|
| `tests` | `cargo test` | Verify no regression across unit + feature tests |
| `lint` | `cargo fmt --check`, `cargo clippy --all-targets --all-features -- -D warnings`, `npm run check` (frontend) | Static analysis + style enforcement |

**Local parity rule:** before expecting a merge, the local branch MUST pass the same checks the
CI runs:

```bash
cargo fmt --check
cargo clippy --all-targets --all-features -- -D warnings
cargo test
npm run check        # when the project has a frontend
```

**CI failure handling:**

- Fix CI failures on the feature branch, never merge a red pipeline.
- `lint` failures: run `cargo fmt` and `cargo clippy --fix` where appropriate, then re-run the
  check by hand and read every remaining diagnostic; do not silence it with `#[allow(...)]`
  unless the allowance is justified in the decision log.
- `tests` failures: reproduce with `cargo test <failing_test>` and fix only feature-related code.

---

## When Human Review Is Required

A task is NOT considered complete if any of the following is true: ask the operator for
review/confirmation before finalizing:

1. The change alters data integrity semantics (schema changes, constraint changes, lossy data
   transformations).
2. The change touches security-relevant surfaces (auth, authorization, upload handling, rate
   limiting, secrets/config).
3. The change modifies domain invariants (status transitions, audit/activity behavior).
4. The change introduces a new dependency or a new architectural layer (service, new validation
   engine, event system) that has no existing analogue.
5. The change requires a new pattern that has no canonical snippet or analogue in the codebase
   (see `11-forbidden-behavior.md` Unknown Territory Handling).
6. `MASTER_BUILD_SPECIFICATION.md` needs updating to stay truthful with a significant feature
   change.
