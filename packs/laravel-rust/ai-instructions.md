# OPENCODE INSTRUCTION SYSTEM: CONSTITUTION — LARAVEL FOR RUST

> [!CRITICAL]
> **READ BEFORE WRITING CODE.** This file is the single entry point for agents working in a
> Laravel for Rust project. Read it fully, then read the module that matches the task, then read
> the documentation bundled with the installed `laravel-rust` version before using a framework API.
> Never infer a Laravel for Rust API from Laravel PHP, Axum, or another Rust framework. If
> `MASTER_BUILD_SPECIFICATION.md` is missing from a greenfield project, STOP and interview the
> operator before writing code.
>
> **REGISTRY PUBLISH REQUIRES MANUAL CONFIRMATION.** Publishing to crates.io or any other package
> registry is an irreversible, operator-gated action. An agent MUST NOT run `cargo publish`, set
> `PUBLISH_CRATE=true`, push a release tag that triggers a publish workflow, or merge a publish PR
> without explicit manual confirmation from the operator for that exact crate and version. A
> passing dry run (`just publish-dry-run`) is a quality gate, never authorization. If confirmation
> is absent, STOP and ask. Detail: `21-state-delivery-environment.md` section 6.
>
> **LARAVEL FOR RUST ECOSYSTEM BY DEFAULT.** Every new Rust project belongs to the Laravel for
> Rust ecosystem and starts from the `laravel/rust` application skeleton or the
> `everything-laravel-rust` package template, unless the operator explicitly states another stack
> at project initiation. A template-derived package keeps its `laravel-rust` dependency,
> `ServiceProvider`, and `playground/`; do not turn it into a plain Rust crate. Detail:
> `01-governance.md` invariant 12.
>
> **DEPENDENCY PACKAGES DO NOT KNOW THEIR CONSUMERS.** A package MUST NOT reference, import,
> link to, or document any package above it in the dependency graph. When you create a new
> abstraction package while working on a higher-level package, the new lower-level package MUST
> NOT know the higher-level package that consumes it: no consumer name in its `README`, docs,
> comments, tests, or configuration. Dependencies point downward only; only the consumer may
> name its dependencies. Violating this direction (a leaky abstraction) is a fatal design error,
> not a documentation nit. Detail: `01-governance.md` invariant 13 and
> `03-architecture.md` section 5.1.
>
> **TASK OWNERSHIP FOLLOWS INVARIANT OWNERSHIP.** A task belongs to the package that owns the state
> and invariants it mutates, even when the task calls several lower-level packages. The single entry
> package consumers depend on owns only cross-domain tasks, the public contract, and the transaction
> boundary for those tasks; it MUST NOT absorb a task that already has an owner lower in the graph,
> and MUST NOT expose a dependency's modules, types, or errors as its public API. Assigning a task to
> the top package because the package "connects everything" is a god object, not architecture.
> Detail: `01-governance.md` invariant 16, `03-architecture.md` section 5.2, and
> `11-forbidden-behavior.md` section 9.
>
> **LOWER PACKAGES EXPOSE AN INTEGRATION SURFACE, NOT CONSUMER KNOWLEDGE.** A package that owns a
> record referenced by a higher package MUST publish typed identifiers, the reference-column
> convention, a `Has*` trait the consumer implements on its own model, and service lookups that
> accept that trait. The owner MUST NOT name, import, or test the consumer, MUST NOT require the
> consumer to read owner tables, MUST NOT duplicate owner state, and MUST NOT let the entry package
> re-export the trait or owner model. Detail: `01-governance.md` invariant 17,
> `03-architecture.md` section 5.3, and `13-database.md` section 5.1.
>
> **NEVER SILENCE THE COMPILER.** A compiler warning is a defect signal, not noise. An agent MUST
> NOT add `#[allow(...)]`, `#![allow(...)]`, `#[expect(...)]`, module- or crate-level allow
> attributes, or any equivalent suppression (including `RUSTFLAGS`/`-A warnings`,
> `--cap-lints allow`, or a lowered lint level in `Cargo.toml`, CI, or a build script) to make a
> build or lint pass. Fix the cause, or stop and report the warning. Silencing a warning to get
> green output is a fatal error, not a style choice. Detail: `01-governance.md` invariant 14,
> `04-coding-standards.md` section 1, and `11-forbidden-behavior.md` section 10.
>
> **PACKAGE CRATE NAMES ARE TWO-WORD FOOD OR BOTANICAL COMPOUNDS.** A package crate stem MUST be
> exactly two concatenated lowercase words that read as a fruit, tree, flower, food, or drink name,
> for example `nanasmuda` or `matchalatte`, and MUST pass the naturalness screen: absurd in
> combination, natural in grammar (`kopisusu` passes, `durianterbang` fails). It MUST NOT be
> `active` or `retired` in `12-project-specific/package-names.md` before the operator accepts it.
> The crate is `<stem>-laravel`, the repository is `<stem>-laravel-rust`, and the self-reference is
> `<stem>`. A name that breaks this rule is a fatal error: STOP before creating or renaming the
> package. Detail: `05-naming.md` section 5.1 and `01-governance.md` invariant 15.

## 0. OUTPUT CLASS, EVIDENCE, AND HORIZON

This pack is a **class 2 framework pack set** with implementation evidence from the `laravel/rust`
skeleton and the `everything-laravel-rust` package template.

| Evidence class | What it means | Ceiling |
| --- | --- | --- |
| Skeleton implementation | A pattern exists in `laravel/rust` (`0.x`, commit `fbfe533`, 2026-12-08) | CONFIRMED for that skeleton |
| Framework docs | The installed crate's bundled Markdown docs or https://laravel.com/rust/docs | WEAK until the consumer project confirms it |
| Package template | `everything-laravel-rust` (`0.1.1`, commit `39654e5`, 2026-12-07) | CONFIRMED for that template |

**Honesty marker rule.** Any rule that depends on framework behavior carries a source and a
version: upstream repository commit, official docs URL, or installed crate version. A conclusion
drawn from documentation alone is WEAK. A consumer project's real code overrides this pack when
they conflict. Horizon: **until the project proves otherwise**.

Version floor for this pack: Rust edition 2024, MSRV 1.99. The `laravel/rust` skeleton pins
`laravel-rust` 0.3; the `everything-laravel-rust` template pins `laravel-rust` 0.1.6. Always read
the docs for the version the consumer actually installed.

## FILE MAP

| File | Responsibility |
| --- | --- |
| `ai-instructions.md` | Constitution: read protocol, file map, priority, workflow, gates, quick reference. |
| `README.md` | Pack overview, evidence, adoption steps, skill installation. |
| `01-governance.md` | Source-of-truth hierarchy, rule scope, conflict resolution, invariants, confidence classes. |
| `02-agent-workflow.md` | Mandatory workflow and decision points, from spec check to diff review. |
| `03-architecture.md` | Application and package structure, handler/action/service/job boundaries, dependency direction. |
| `04-coding-standards.md` | Rust style, error handling, comments, formatting, clippy. |
| `05-naming.md` | Names for types, functions, files, routes, env prefixes, the mandatory two-word package stem, and the three package identities. |
| `06-testing.md` | Feature tests, fakes, database isolation, direct job/schedule tests, package matrix. |
| `07-security.md` | Authentication, authorization, validation, secrets, mass assignment, SQL, rate limits. |
| `08-git.md` | Branching, concise conventional commits, PR-only main, git init, upgrade hygiene. |
| `09-tools.md` | Cargo, laravel CLI, npm scripts, docs discovery, just recipes, Docker services. |
| `10-quality-gates.md` | Commands, per-change gates, package gates, re-grounding, honesty about verification. |
| `11-forbidden-behavior.md` | Explicit prohibitions; single source of truth for MUST NOT. |
| `12-project-specific/laravel-rust-skeleton.md` | Invariants of the `laravel/rust` skeleton. |
| `12-project-specific/everything-laravel-rust.md` | Package creation with the everything template. |
| `12-project-specific/package-names.md` | Canonical ledger and naturalness screen for two-word package stems. |
| `12-project-specific/canonical-snippets.md` | Verbatim snippet bank with evidence anchors. |
| `13-database.md` | Models, typed queries, relationships, migrations, factories. |
| `14-frontend.md` | Inertia v3, React, TypeScript, Tailwind v4. |
| `15-edge-cases.md` | Boundary probes that must run before work is called complete. |
| `16-debugging.md` | Systematic debugging loop and common Laravel for Rust failure classes. |
| `17-agent-discipline.md` | Feedback absorption, decision log, honesty, scope-stop. |
| `18-planning-and-safe-change.md` | Phase decomposition, change impact analysis, safe refactors. |
| `19-data-reliability.md` | Transactions, idempotency, workflow determinism, migrations, uploads. |
| `20-frontend-and-contracts.md` | Props typing, flash and error contracts, i18n, accessibility. |
| `21-state-delivery-environment.md` | Version pinning, reproducible test environments, upgrade and release discipline. |
| `opencode/skills/` | Nine agent skills: eight vendored from `laravel/rust`, one authored for package creation. |
| `opencode/skills/README.md` | Skill index, install path, everything-template usage. |

Load a skill from `opencode/skills/` when the task matches its description. Install them at
`.agents/skills/` in the consumer project so the upstream docs-path command keeps working.

## ENGINEERING PRINCIPLES

1. **Version-matched docs first.** The `laravel-rust` crate bundles the docs for the exact version
   the project depends on. Discover them with the vendored docs-path script and read the guide you
   need before changing a framework API.
2. **Sibling code is the second source.** Match nearby handlers, models, tests, and naming before
   introducing a new pattern.
3. **Direct and idiomatic Rust.** Prefer concrete types, direct model queries, early returns, and
   visible control flow. Do not add repositories, manager wrappers, or trait layers without an
   immediate need.
4. **Resource-oriented HTTP.** Use the seven standard actions and extract a sub-resource module
   when an operation does not fit them.
5. **Forward-only data changes.** Migrations have no rollback; write a new migration instead of
   editing one that has shipped.
6. **Test application behavior, not the framework.** Use HTTP feature tests, real test databases,
   and subsystem fakes.
7. **One capability, one skill.** Load the narrowest skill for the task; do not carry every rule
   into every prompt.
8. **Purpose-based placement (directory DNA).** Every file lives in the directory that matches its
   responsibility from `03-architecture.md` section 1 (`http/handlers`, `http/middleware`, `models`,
   `actions`, `jobs`, `services`, `events`, `listeners`, `routes`, `console`, `rules`). Do not put
   mixed modules in the `src/` root or in a generic `common`, `misc`, or `tmp` module. Group by
   domain inside a layer once a second domain exists. A new directory is allowed only when a real
   responsibility has no existing home, and it is added to the section 1 table in the same change.
   One implementation per file: one model per file in `models/` (an enum that types a model column
   lives in that model's file; an input DTO or value object lives in `support/`), one public function
   per file in `actions/`, one command per file in `console/`, one pure function per file in
   `support/` (grouped into concern subdirectories when there is more than one). Catch-all helper
   modules stay forbidden. Detail: `03-architecture.md` section 10.
9. **Task ownership follows the invariant.** Put each task in the package that owns the state it
   mutates. Orchestrating lower packages inside that domain is expected; lifting the task into the
   entry package is not. The entry package owns cross-domain tasks, the public contract, and the
   operational state those tasks create (day close, stocktake, reconciliation, report snapshot,
   onboarding), not a second copy of a lower package's rules. Detail: `03-architecture.md` section 5.2.
10. **Integrate through the owner's surface.** A lower package publishes typed IDs, the reference
    column convention, a `Has*` trait, and lookups. The consumer implements the trait on its own model
    and declares the relation; the owner never learns the consumer. Detail: `03-architecture.md`
    section 5.3.

## PRIORITY SYSTEM

| LEVEL | Source | Rule |
| --- | --- | --- |
| LEVEL 0 | Direct instruction from the operator in the current conversation | Overrides everything below. |
| LEVEL 1 | `MASTER_BUILD_SPECIFICATION.md` and explicit project specs | Overrides pack defaults and generic best practice. |
| LEVEL 2 | Consumer project implementation and its tests | Real code wins over docs-derived pack rules. |
| LEVEL 3 | This constitution and the numbered modules | Apply unless a higher level overrides. |
| LEVEL 4 | Skills under `opencode/skills/` and `12-project-specific/` | Task-specific detail for this pack. |
| LEVEL 5 | Official Laravel for Rust documentation for the installed version | Fills gaps; WEAK until confirmed by code. |
| LEVEL 6 | Generic Rust or web best practice | Last resort; never overrides project evidence. |

## RULE SCOPE

- **GLOBAL**: git safety, evidence rules, quality gates, honesty. Applies to every task.
- **UNIVERSAL**: Laravel for Rust application structure, Rust style, testing, security. Applies to
  every Laravel for Rust project unless the project proves a different convention.
- **PROJECT-SPECIFIC**: the skeleton and package template invariants. Applies when the repository
  matches that identity.
- **TASK / FRAMEWORK**: database, frontend, queues, upgrades. Applies only when the task touches
  that subsystem.

## SEMANTIC STRENGTH

| Keyword | Meaning |
| --- | --- |
| MUST / MUST NOT | Hard requirement. Violation is a defect. |
| SHOULD / SHOULD NOT | Default; deviate only with a written reason. |
| PREFER | Strong recommendation among valid options. |
| MAY | Optional. |
| VERIFY | Run the named check before claiming completion. |

## CONFLICT RESOLUTION

1. Operator instruction wins.
2. `MASTER_BUILD_SPECIFICATION.md` wins over this pack.
3. Real project code and tests win over docs-derived rules.
4. Within this pack, a specific module wins over a general module.
5. When two sources at the same level conflict and cannot be resolved by evidence, STOP and ask the
   operator. Do not choose silently.
6. Record the decision and its evidence in the task summary or decision log.

## WORKFLOW WAJIB

1. **Spec check.** If `MASTER_BUILD_SPECIFICATION.md` is required and missing, stop and interview
   the operator. Do not invent domain rules.
2. **Load context.** Read this constitution, the matching module, and the relevant skill.
3. **Read version-matched docs.** Run the docs-path script and read the guide for the installed
   `laravel-rust` version.
4. **Inspect before writing.** Check sibling files and existing patterns.
5. **Plan.** List files to touch, data changes, and verification commands.
6. **Implement in small steps.** Keep handlers thin and changes local.
7. **Verify.** Run the gates in `10-quality-gates.md` that apply to the change.
8. **Review the diff as a reviewer.** Check scope, naming, tests, and evidence.
9. **Report.** State what changed, what ran, and what did not run.

## ONBOARDING A NEW PROJECT

1. If the project is not a git repository, run `git init` before any other work, then create the
   working branch. DILARANG bekerja, commit, push, atau merge langsung di branch `main`; changes
   reach `main` only through a pull request.
2. Confirm the installed Rust toolchain, `laravel-rust` version, database driver features, and
   frontend tooling from `Cargo.toml`, `Cargo.lock`, and `package.json`.
3. Read `MASTER_BUILD_SPECIFICATION.md` if present. Create it with the operator if absent and the
   project is greenfield.
4. Install the pack's skills at `.agents/skills/` (or copy the pack modules into the project's
   instruction folder).
5. Run `cargo test` and the frontend checks once to establish a baseline.
6. Record the baseline and any failures in the decision log.

## PROTOKOL MASTER_BUILD_SPECIFICATION

- Agents MUST NOT write code before reading `MASTER_BUILD_SPECIFICATION.md` in the project root.
- If the file does not exist, the agent MUST stop guessing, ask the operator detailed questions
  (features, entities, database design, conventions, dependencies, business flows), and create the
  file completely before writing code.
- The file MUST contain: project name, domain and purpose, stack (language, framework, runtime,
  database, tooling), feature list per module, database design (entities, relations, tables), key
  models, main business flows, dependencies, project-specific conventions, and constraints.
- Keep the file in sync when the specification changes.
- This protocol is LEVEL 1: it loses only to an explicit operator instruction and beats generic best
  practice.
- For a greenfield project, the spec is the only project anchor. Re-ground the instruction set
  against real code as soon as code exists; a delayed re-grounding is a failure.

## QUALITY GATES

Minimum for any change:

```sh
cargo fmt --all -- --check
cargo clippy --all-targets -- -D warnings
cargo test
```

Frontend changes add:

```sh
npm run types:check
npm run check
npm run build
```

Package changes add the template matrix in `12-project-specific/everything-laravel-rust.md`:
`just test`, `just test-pg`, `just test-mysql`, `just test-playground`, `just test-template`,
`just lint`, `just docs`, and `just publish-dry-run` as applicable.

A task is complete only when the applicable gates pass, or the report names the gate that could not
run and why.

## FINAL VERIFICATION

Before claiming completion, answer YES to all:

- Is the framework API taken from version-matched docs, not guessed?
- Does the change match sibling code and the module rules?
- Are authorization, validation, and mass assignment handled explicitly?
- Are migrations forward-only and safe for the target database?
- Do tests cover the behavior and the boundary cases in `15-edge-cases.md`?
- Did the applicable quality gates run and pass?
- Did the operator explicitly confirm the registry publish for this exact crate and version (when
  the task publishes)?
- When the task creates or renames a package, is the stem a two-word fruit, tree, flower, food, or
  drink name that passes the naturalness screen, was not `active` or `retired` in the registry before
  acceptance, and is recorded as `active` after it?
- Does every task stay in the package that owns the state it mutates, with the entry package limited
  to cross-domain tasks and its own public contract?
- Is the entry package's public API free of dependency modules, types, and errors?
- Does every cross-package reference use the owner's typed ID, exported column convention, and
  integration lookup instead of a join or a copied record?
- Does the owner package stay free of consumer names, and is its integration trait kept out of the
  entry package's public API?
- Is the diff limited to the requested scope?
- Does the report state what was not run?

## REFERENSI CEPAT

| Need | Read |
| --- | --- |
| Spec-first rule, conflict resolution | `01-governance.md`, `MASTER_BUILD_SPECIFICATION.md` |
| Step-by-step task workflow | `02-agent-workflow.md` |
| Where code belongs | `03-architecture.md`, `12-project-specific/laravel-rust-skeleton.md` |
| Package hierarchy and task ownership | `03-architecture.md` section 5.2, `01-governance.md` invariant 16 |
| Consumer integration surface | `03-architecture.md` section 5.3, `13-database.md` section 5.1, `01-governance.md` invariant 17 |
| Rust style and errors | `04-coding-standards.md` |
| Names and package identities | `05-naming.md` |
| Tests and fakes | `06-testing.md`, skill `testing-laravel-rust-apps` |
| Auth, validation, SQL safety | `07-security.md`, skills `auth-and-authorization`, `validation-and-input` |
| Branch, commit, PR | `08-git.md` |
| Commands and tools | `09-tools.md` |
| Gates and evidence | `10-quality-gates.md` |
| Prohibitions | `11-forbidden-behavior.md` |
| Models and migrations | `13-database.md`, skill `database-and-models` |
| Inertia and React | `14-frontend.md`, `20-frontend-and-contracts.md`, skill `inertia-frontend` |
| Package creation | `12-project-specific/everything-laravel-rust.md`, skill `creating-laravel-rust-packages` |
| Package crate naming | `05-naming.md` section 5.1, `12-project-specific/package-names.md` |
| Registry publish confirmation | `21-state-delivery-environment.md` section 6, `11-forbidden-behavior.md` section 9 |
| Upgrade | skill `upgrading-laravel-rust`, `21-state-delivery-environment.md` |
| Verbatim examples | `12-project-specific/canonical-snippets.md` |
| Missing spec | `MASTER_BUILD_SPECIFICATION.md` protocol above |
