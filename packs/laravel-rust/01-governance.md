# 01 — Governance

Scope: GLOBAL. Defines where truth comes from, how rules are scoped, and which invariants cannot be
traded away.

## 1. Source-of-truth hierarchy

| Rank | Source | Use |
| --- | --- | --- |
| 1 | Operator instruction in the current task | Overrides every rule below. |
| 2 | `MASTER_BUILD_SPECIFICATION.md` and project specs | Domain, stack, entities, business flows, conventions. |
| 3 | Consumer project implementation and tests | Real behavior; wins over docs-derived rules. |
| 4 | This pack (constitution, modules, `12-project-specific/`) | Application and package conventions. |
| 5 | Installed `laravel-rust` bundled docs | Framework API for the exact version. |
| 6 | https://laravel.com/rust/docs | Public docs index; WEAK until confirmed. |
| 7 | Generic Rust or web practice | Last resort. |

Evidence direction: implementation > repeated pattern > tests > configuration > documentation >
comments > naming conventions > generic advice.

## 2. Rule scope

- GLOBAL: git safety, evidence, quality gates, honesty. Always applies.
- UNIVERSAL: Rust style, handler structure, testing, security. Applies to every Laravel for Rust
  project unless the project proves a different convention.
- PROJECT-SPECIFIC: skeleton and package-template invariants. Applies only to the matching project.
- TASK: database, frontend, queues, upgrade. Applies only when the task touches that subsystem.

## 3. Confidence classes

| Class | Meaning | Example in this pack |
| --- | --- | --- |
| CONFIRMED | Repeated in the skeleton repository or template | Handlers live in `src/http/handlers/`; models keep factory and policy in the same file. |
| STRONG INFERENCE | Several examples, not stated explicitly | Sub-resource handler modules for non-CRUD operations. |
| WEAK | Docs or a single example | Exact validation DSL details for a different `laravel-rust` version. |
| UNKNOWN | Not enough evidence | Deployment topology or application-specific domain rules. |

Do not convert WEAK or UNKNOWN into an absolute instruction. Write the uncertainty down and tell the
agent what to inspect before choosing.

## 4. Invariants

These MUST hold in every project using this pack:

1. **Docs before API.** Read the version-matched framework docs before using or changing a framework
   API. Never guess from Laravel PHP or another Rust framework.
2. **Spec before greenfield code.** A greenfield project MUST have a complete
   `MASTER_BUILD_SPECIFICATION.md` before implementation starts.
3. **No direct work on `main`.** Work happens on a feature branch; changes reach `main` only through
   a pull request.
4. **Forward-only migrations.** Never edit or rename a migration that has run in a shared or
   production environment; add a new migration.
5. **Explicit authorization.** Authentication is not authorization and validation is not
   authorization. Protected actions check a policy or gate.
6. **Typed input only.** Use Laravel's `Valid<T>` and `Query<T>`; do not bypass validation with Axum
   extractors.
7. **No secrets in props or JSON.** Password hashes and remember tokens are skipped during
   serialization.
8. **Package driver neutrality.** A package does not choose the application's database driver.
9. **Test isolation.** Tests use the project's isolated test database and factories; no manual table
   cleanup.
10. **Honest verification.** A report states which gates ran and which did not.
11. **Manual registry confirmation.** Publishing to crates.io or any other package registry
    requires explicit manual confirmation from the operator for the exact crate and version. A dry
    run is not confirmation.
12. **Laravel for Rust ecosystem by default.** Every new Rust project belongs to the Laravel for
    Rust ecosystem and starts from the `laravel/rust` application skeleton or the
    `everything-laravel-rust` package template. Another Rust stack is allowed only when the
    operator states it explicitly at project initiation; absent that statement, do not choose a
    different stack, and do not strip the `laravel-rust` dependency, `ServiceProvider`, or
    `playground/` from a package that started from the template.
13. **Downward-only package knowledge.** A package MUST NOT reference, import, link to, or
    document any package above it in the dependency graph. When you create a new abstraction
    package while working on a higher-level package, the new lower-level package MUST NOT know
    the higher-level package that consumes it: no consumer name in its `README`, docs, comments,
    tests, or configuration. Dependencies point downward only; only the consumer may name its
    dependencies. Contract clause: `03-architecture.md` section 5.1.
14. **Never silence the compiler.** A warning is a defect signal. Do not add `#[allow(...)]`,
    `#![allow(...)]`, `#[expect(...)]`, module- or crate-level allow attributes, `RUSTFLAGS`/
    `-A warnings`, `--cap-lints allow`, or a lowered lint level in `Cargo.toml`, CI, or a build
    script to make a build or lint pass. Fix the warning's cause. If the fix cannot be made
    within scope, STOP and report the warning; suppression is a fatal error.
    Contract clause: `04-coding-standards.md` section 1 and `11-forbidden-behavior.md` section 10.
15. **Two-word package stems.** A package crate stem MUST be exactly two concatenated words that
    read as a fruit, tree, flower, food, or drink name, pass the naturalness screen (absurd in
    combination, natural in grammar; `kopisusu` passes, `durianterbang` fails), use lowercase
    letters only, and MUST NOT be `active` or `retired` in the canonical registry before the
    operator accepts it. The crate is `<stem>-laravel`, the repository is `<stem>-laravel-rust`,
    and the self-reference is `<stem>`. A name that breaks the shape, fails the naturalness screen,
    reuses an `active` or `retired` stem, or skips operator acceptance is a fatal error; STOP before
    creating or renaming the package. The self-reference MUST be written in full wherever the package
    names a namespace it owns: table names (`salakbali_contacts`, not `salak_contacts`), migration
    file names, explicit index and constraint names, idempotency, cache, and event key prefixes
    (`lecibangkok:order:…`, not `leci:…`), command names, env prefixes, and route or view namespaces.
    A clipped self-reference (`salak_`, `leci:`, `nanas_`) is a defect, not an abbreviation.
    Contract clause: `05-naming.md` section 5.1, `12-project-specific/package-names.md`, and
    `11-forbidden-behavior.md` section 9.
16. **Task ownership follows invariant ownership.** A task belongs to the package that owns the state
    and invariants it mutates, even when the task calls several lower-level packages. Calling lower
    packages from inside that domain is orchestration at its own level, not a violation of invariant
    13. A composition package, the single entry point consumers depend on, MUST own cross-domain tasks
    that no lower package owns, the public contract, the transaction boundary for those cross-domain
    tasks, provider and configuration wiring, migrations, after-commit events, and the state those
    cross-domain tasks create (a day-close record, a stocktake session, a reconciliation run, a report
    snapshot, an onboarding run). It MAY own tables for that operational state, prefixed with its
    package name. It MUST NOT absorb a task that already has an owner lower in the graph, and MUST NOT
    duplicate a lower package's records in those tables: that separates the invariant from its state
    and turns the entry package into a god object. It MUST NOT expose a dependency's modules, types,
    or errors as its public API. Contract clause: `03-architecture.md` section 5.2 and
    `11-forbidden-behavior.md` section 9.
17. **Consumer integration surface.** A package that owns a record referenced by a higher-level
    package MUST expose a stable consumer integration surface: typed identifiers, the table and
    reference-column names, a `Has*` trait the consumer implements on its own model, service lookups
    that accept that trait, an optional migration fragment for the reference column, after-commit
    events, and batch read helpers for reports. The surface MUST delegate to the package's own
    service and types, MUST NOT name, import, or test a consumer, MUST NOT duplicate the package's
    state, and MUST NOT be re-exported by the entry package. Contract clause:
    `03-architecture.md` section 5.3, `13-database.md` section 5.1, and
    `11-forbidden-behavior.md` section 9.

## 5. Conflict resolution protocol

1. Name the conflicting sources and quote the evidence for each.
2. Apply the hierarchy. Operator beats spec; spec beats pack; code beats docs.
3. If the conflict is same-level and evidence does not decide it, STOP and ask the operator.
4. Record the decision in the task summary: chosen rule, rejected rule, reason.
5. Never resolve a conflict by silently editing a vendored skill or an unrelated module.

## 6. Decision log

For non-trivial choices, record:

- task and date;
- assumption made;
- evidence used (file path, doc guide, commit);
- alternative rejected and why;
- verification performed.

Keep the log in the task report or the project's own notes. Do not create unsolicited documentation
files in the consumer repository.

## 7. Evidence anchors for this pack

| Topic | Anchor |
| --- | --- |
| Skeleton layout and conventions | https://github.com/laravel/rust/blob/0.x/AGENTS.md |
| Skeleton dependencies and versions | https://github.com/laravel/rust/blob/0.x/Cargo.toml |
| Application patterns | https://github.com/laravel/rust/tree/0.x/.agents/skills |
| Package template conventions | https://github.com/sarvamel/everything-laravel-rust |
| Framework docs index | https://laravel.com/rust/docs |

## 8. Verification

- Every rule that changes behavior cites a source or the project's own code.
- No rule is marked CONFIRMED on docs evidence alone.
- Conflicts are recorded, not hidden.
