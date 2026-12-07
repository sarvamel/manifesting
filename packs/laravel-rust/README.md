# OPENCODE INSTRUCTIONS: laravel-rust Module Map

This directory is the laravel-rust pack of the manifesting instruction system. It targets a Rust
application built on the `laravel-rust` framework with an Inertia + React + TypeScript + Tailwind
frontend. Read the constitution (`ai-instructions.md` at the pack root) first, then the modules the
task needs.

---

## Module Map

| Module | Topic | Scope |
|--------|-------|-------|
| `ai-instructions.md` | Constitution: entry point, priority, scope, workflow, gates | GLOBAL |
| `01-governance.md` | Priority, conflict resolution, rule scope, evidence honesty | GLOBAL |
| `02-agent-workflow.md` | Mandatory workflow and decision points | GLOBAL |
| `03-architecture.md` | Handler, action, model layout; dependency direction; decisions | UNIVERSAL + PROJECT |
| `04-coding-standards.md` | Rust and React/TypeScript style, formatting, comments | UNIVERSAL + PROJECT |
| `05-naming.md` | Naming for code, database, routes, tests, frontend | UNIVERSAL + PROJECT |
| `06-testing.md` | `#[laravel::test]` strategy, database isolation, fakes, assertions | UNIVERSAL + PROJECT |
| `07-security.md` | Auth, authorization, validation, CSRF, uploads, secrets, rate limits | UNIVERSAL + PROJECT |
| `08-git.md` | Branching (`develop`/`main`), commits, PR flow, releases | UNIVERSAL + PROJECT |
| `09-tools.md` | Cargo, clippy, rustfmt, the `laravel` CLI, npm scripts, runtime | UNIVERSAL + PROJECT |
| `10-quality-gates.md` | Gates, senior self-review rubric, anti-AI-slop gate | GLOBAL |
| `11-forbidden-behavior.md` | Explicit prohibitions; single source of truth | GLOBAL |
| `12-project-specific/pack-baseline.md` | Declared stack, invariants, evidence model, whitelist | PROJECT |
| `12-project-specific/canonical-snippets.md` | Verbatim snippet bank with evidence anchors | PROJECT |
| `12-project-specific/{project}.md` | Per-project invariants (added by a consumer project) | PROJECT-SPECIFIC |
| `13-database.md` | Migrations, models, relationships, typed queries, factories, seeders | UNIVERSAL + PROJECT |
| `14-frontend.md` | Inertia, React, TypeScript, Tailwind conventions | CONDITIONAL |
| `15-edge-cases.md` | Boundary probes before "done" | GLOBAL |
| `16-debugging.md` | Systematic debugging loop | GLOBAL |
| `17-agent-discipline.md` | Feedback absorption, decision log, honesty, scope-stop | GLOBAL |
| `18-planning-and-safe-change.md` | Phase decomposition, impact analysis, safe change | GLOBAL |
| `19-data-reliability.md` | Migration safety, transactions, queues, upload lifecycle | UNIVERSAL + PROJECT |
| `20-frontend-and-contracts.md` | FE↔BE contract, localization, accessibility, error contract | CONDITIONAL |
| `21-state-delivery-environment.md` | State machines, reproducibility, e2e verification, dependencies | UNIVERSAL + PROJECT |

---

## How to Use

1. Read `ai-instructions.md` (constitution). Mandatory.
2. Read `01-governance.md` and `02-agent-workflow.md`. Mandatory.
3. Read `12-project-specific/pack-baseline.md` and `12-project-specific/canonical-snippets.md` for
   the declared stack and the reference code shapes.
4. Read the topic modules relevant to the task (`13` for schema/data, `14`/`20` for the frontend,
   `15` before declaring done, `16` for a defect, `19` for state changes, `21` before closing a
   user-visible flow).
5. Load the relevant skill in `.agents/skills/` before writing framework code. The skills ship with
   each project, match the pinned crate version, and are the source of truth for framework patterns.
   Do not duplicate their content into this pack.
6. Read `MASTER_BUILD_SPECIFICATION.md` at the project root, or create it via detailed operator Q&A
   if it is missing. It is the project's authoritative definition and outranks general rules.

---

## Evidence Model

Every framework token in this pack carries one of three anchors:

- `[repo]`: verbatim from a real application file at the named `path:line`. Highest confidence. When
  the application pins an older crate version, the entry names that version and is used only after
  the construct is confirmed identical in the pinned guide.
- `[docs 0.1.6]`: verbatim from the guides bundled with `laravel-rust` 0.1.6.
- `[declared]`: a convention with no framework support and no code anchor yet. It becomes binding
  only after a project accepts it.

Prose yields to the snippet when the two disagree. If an API is absent from the installed guide,
read the crate source; do not infer it from another framework or from memory.

---

## Consumer Project Notes

- Copy the pack contents into the consumer project: `ai-instructions.md` becomes the project
  `AGENTS.md`, and the modules become `ai-instructions/`.
- Create `MASTER_BUILD_SPECIFICATION.md` at the consumer project root, or confirm the existing one.
- Add a `12-project-specific/{project}.md` module as project invariants accumulate.
- Refresh by pulling the latest source and copying the pack again. No distribution CLI is shipped.
- Do not commit generated adoption artifacts back into the manifesting repository.
