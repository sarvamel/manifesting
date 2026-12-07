# PROJECT BASELINE: Canonical Decisions for laravel-rust

This module records the declared decisions of the laravel-rust pack. They are PROJECT scope rules
(`01-governance.md`): deliberate choices for a project that installs this set, not evidence pulled
from one repository. They stand until a project overrides them in `MASTER_BUILD_SPECIFICATION.md`
or in a project-specific module.

> [!IMPORTANT]
> Honesty marker: this module makes no claim of "verbatim from a live codebase". The snippet bank
> in `canonical-snippets.md` records the reference forms to copy until the project's own code
> establishes a different precedent. Real code always outranks a declared form (`01-governance.md`).

---

## Stack (binding at project level)

| Concern | Decision | Scope |
|---------|----------|-------|
| Language | Rust, edition 2024 (`rust-version` pinned in `Cargo.toml`) | PROJECT |
| Framework | `laravel-rust` 0.1.x, exact version pinned in `Cargo.lock` | PROJECT |
| Async runtime | Provided by the framework (tokio); do not add a second runtime | PROJECT |
| Database | PostgreSQL through the `database-postgres` feature; MySQL only when the feature is enabled | PROJECT |
| Cache / queue | Redis and SQS features only when the project uses them | PROJECT |
| Frontend | Inertia + React 19 + TypeScript + Tailwind 4 on Vite | PROJECT |
| JS package manager | npm; never mix lockfiles | PROJECT |
| Templating | Inertia pages under `resources/js/`; HTML mail views under `resources/views/` | PROJECT |
| Testing | `#[laravel::test]` with `cargo test` | PROJECT |
| Formatting | `cargo fmt` (rustfmt) | PROJECT |
| Linting | `cargo clippy --all-targets --all-features -- -D warnings` | PROJECT |

A project that ships no frontend keeps the backend rules and skips `14-frontend.md` and
`20-frontend-and-contracts.md`. A project on a different database records the swap in
`MASTER_BUILD_SPECIFICATION.md` and enables the matching feature.

---

## Architecture Invariants (INVARIANT at project level)

1. **Handlers stay thin.** A handler receives typed extractors, authorizes, delegates, and returns a
   response. Multi-step domain work moves out of the handler.
2. **Typed input is mandatory.** Body input uses `Valid<T>` with `#[laravel::input]`; query-string
   input uses `Query<T>` with `#[laravel::query]`. Raw request maps are not read by hand.
3. **Data access runs through models and typed queries.** `#[model]`, `Model::query()`, declared
   scopes, and relationships carry the query. Raw SQL appears only when the builder cannot express
   the statement, and always binds parameters.
4. **An action is a function, not an empty struct.** Reused multi-step domain flows are plain
   `async fn` values under `src/actions/`, grouped by domain. No wrapper struct and no trait that
   adds nothing.
5. **No runtime model resolution.** A model, handler, or policy is a concrete type, an enum, or a
   `match`. Nothing is resolved from a string at runtime.
6. **No dead code.** Every type, function, parameter, import, and field is used by a use case.
   `#[allow(dead_code)]` is not a fix (`11-forbidden-behavior.md`).

---

## Evidence Model (which source wins)

Order of authority when the sources disagree:

1. A skill in `.agents/skills/` installed for the pinned version. Source of truth for framework
   patterns.
2. The Markdown guide bundled with the installed `laravel-rust` version (found via
   `writing-laravel-rust-apps`).
3. Real code in the current repository.
4. A `[docs]` snippet in `canonical-snippets.md`.
5. A `[declared]` snippet in `canonical-snippets.md`.

An API remembered from training data is never evidence. If a signature is absent from the
installed guide, read the crate source; do not guess.

---

## Whitelist Policy

| Dependency | Status | Purpose |
|------------|--------|---------|
| `laravel-rust` | **MUST** (project) | Framework: routing, models, queries, queues, mail, testing |
| `serde` / `serde_json` | **MUST** (project) | Serialization for props, events, jobs, and payloads |
| `thiserror` | **MAY** (project) | Derive `std::error::Error` for custom error types |
| `tracing` | **MAY** (project) | Structured logging and context |
| Anything else | **PROJECT decision** | Added only when `MASTER_BUILD_SPECIFICATION.md` whitelists it and the audit in `21-state-delivery-environment.md` justifies it |

Never add a dependency outside the whitelist without a recorded project decision. A second async
runtime, a second HTTP client, or a second ORM is a recorded decision, not a default.

---

## Project Override Mechanics

- A project overrides a decision by recording it in `MASTER_BUILD_SPECIFICATION.md` (for example a
  MySQL driver, a different queue connection, or a React state library).
- The override wins at LEVEL 2 (project-specific mandatory) over the LEVEL 5 pack convention
  (`ai-instructions.md` Priority System).
- When the project's existing code contradicts a declared rule, the code wins; record the deviation
  in the decision log (`17-agent-discipline.md`).
- Add a module under `12-project-specific/` for invariants that apply only to one project.

---

Cross-references: governance and evidence `01-governance.md`; architecture `03-architecture.md`;
naming `05-naming.md`; snippet bank `canonical-snippets.md`; dependency audit
`21-state-delivery-environment.md`.
