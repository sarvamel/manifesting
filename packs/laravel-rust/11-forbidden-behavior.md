# 11 — Forbidden Behavior

Scope: GLOBAL. Explicit prohibitions. This file is the single source of truth; other modules
cross-reference it.

## 1. Framework and documentation

- MUST NOT guess a Laravel for Rust API from Laravel PHP, Axum, Actix, or another Rust framework.
- MUST NOT rely on memory of a different `laravel-rust` version when the installed version differs.
- MUST NOT edit or paraphrase the version-matched docs; read them.
- MUST NOT claim a docs-derived rule is CONFIRMED without project evidence.

## 2. Spec and scope

- MUST NOT write greenfield code before `MASTER_BUILD_SPECIFICATION.md` exists and is complete.
- MUST NOT invent domain rules, entities, or business flows that the spec does not define.
- MUST NOT fix an unrelated module "because it is almost the same"; use a separate branch or PR.
- MUST NOT create unsolicited documentation files in the consumer repository.

## 3. Git

- MUST NOT work, commit, push, or merge directly on `main` or the protected branch.
- MUST NOT force-push a shared branch or rewrite reviewed history without warning.
- MUST NOT commit `.env`, secrets, tokens, `target/`, `node_modules/`, or build output.
- MUST NOT commit a temporary `[patch.crates-io]` block used for local testing.
- MUST NOT merge your own PR to `main`.

## 4. Application structure

- MUST NOT put business logic in handlers beyond one action and response.
- MUST NOT add custom verb functions to an existing resource handler; create a sub-resource module.
- MUST NOT add speculative repositories, manager wrappers, or trait layers around direct model
  queries.
- MUST NOT create catch-all `helpers`, `common`, or `utils` modules.
- MUST NOT put more than one model in a file under `src/models/`.
- MUST NOT give an enum, input DTO, or value object its own file under `src/models/`; the enum stays
  in the model's file and the value type belongs in `src/support/`.
- MUST NOT put more than one unrelated function in a file under `src/support/`.
- MUST NOT append a second implementation to a file that already holds one; create the file named
  after the new implementation. The enums that type a model's columns stay in the model's file.
- MUST NOT add a file without declaring its module in `lib.rs` or the relevant `mod.rs`.
- MUST NOT introduce a second way to do something a sibling file already does one way.

## 5. Input and security

- MUST NOT use Axum `Form<T>`, `Json<T>`, or `Query<T>` extractors for Laravel request input.
- MUST NOT use `Valid<T>` anywhere except the handler's last argument; use `ValidRequest<T>` when a
  request is also needed.
- MUST NOT omit the authorization mode on a request-validated `#[laravel::input]` struct.
- MUST NOT treat authentication or validation as authorization.
- MUST NOT serialize password hashes or remember tokens into props or JSON.
- MUST NOT interpolate untrusted input into raw SQL or pass a user-controlled sort column.
- MUST NOT read environment variables directly in handlers.
- MUST NOT log secrets or full sensitive payloads.

## 6. Data

- MUST NOT edit or rename a migration that has run in a shared or production environment.
- MUST NOT assume relationships are lazy-loaded; eager load or query explicitly.
- MUST NOT load a full relationship only to count it; use a count.
- MUST NOT paginate without a deterministic order.
- MUST NOT use `f64` for money.
- MUST NOT hardcode auto-increment IDs in tests or assertions.
- MUST NOT write manual table cleanup or create tables inside tests.

## 7. Jobs, events, and workflows

- MUST NOT store borrowed references in job, workflow, or event structs.
- MUST NOT use `tokio::time::sleep` to suspend a workflow; use the workflow's sleep or wait.
- MUST NOT put non-deterministic side effects outside a workflow step.
- MUST NOT run the scheduler in a test to exercise scheduled logic; call the target directly.
- MUST NOT drop a fake guard with `let _ = subsystem::fake();`.

## 8. Frontend

- MUST NOT use `<a>` for internal navigation when Inertia's `<Link>` is available.
- MUST NOT submit raw `<form>` elements outside Inertia's `<Form>` or `useForm` when Inertia is in
  use.
- MUST NOT create `tailwind.config.js` for Tailwind v4; configure tokens in CSS with `@theme`.
- MUST NOT render deferred props without an initial loading state.
- MUST NOT pass timestamps, locale values, or random values that differ between SSR and client
  renders.

## 9. Packages

- MUST NOT run the template initialization script in the pristine template checkout.
- MUST NOT create or rename a package crate whose stem is not exactly two concatenated lowercase
  words that read as a fruit, tree, flower, food, or drink name.
- MUST NOT use a stem that fails the naturalness screen: an inedible, animal, object, or abstract
  second word, or word salad (`durianterbang`, `nasikaca`).
- MUST NOT reuse a stem that is `active` or `retired` in `12-project-specific/package-names.md`, or a
  trivial mutation of one.
- MUST NOT treat a package name as accepted before the operator confirms it and the name is recorded
  in the registry. Self-acceptance is a fatal error.
- MUST NOT shorten a package's own namespace: table names, migration file names, explicit index and
  constraint names, and idempotency, cache, or event key prefixes use the full accepted stem
  (`salakbali_contacts`, `lecibangkok:order:…`), never a clipped form (`salak_`, `leci:`).
- MUST NOT move a task into the entry package while the state and invariant it mutates stay in a
  lower package. Calling lower packages from inside the owning domain is allowed; absorbing the task
  upward is not (`01-governance.md` invariant 16).
- MUST NOT duplicate a lower package's records inside the entry package's own tables. Entry-package
  tables hold only state created by cross-domain tasks: day close, stocktake, reconciliation, report
  snapshots, and onboarding runs (`03-architecture.md` section 5.2, rule 2).
- MUST NOT expose a dependency's module, type, or error in the entry package's public API: no
  `pub use dependency::*`, no dependency type in a public signature, no public error variant that
  wraps a dependency error.
- MUST NOT create an "orchestration" package layer that pulls domain tasks upward because the top
  package "connects everything". Orchestration is a relationship, not a layer
  (`03-architecture.md` section 5.2).
- MUST NOT name, import, link to, or test a consumer package, type, or model inside a lower package's
  integration trait, constants, documentation, or tests (`03-architecture.md` section 5.3).
- MUST NOT require a consumer to read a lower package's tables or join them; expose a typed lookup on
  the owner's service and let the consumer implement the reference trait.
- MUST NOT duplicate a lower package's state or cache it behind an integration helper; the owner stays
  authoritative.
- MUST NOT add a cross-package database foreign key, cascade, or cross-table join; use an indexed
  opaque ID or stable key (`13-database.md` section 5.1).
- MUST NOT re-export a dependency's integration trait or owner model from the entry package's public
  API (`03-architecture.md` section 5.2, rule 3).
- MUST NOT add a callback, observer, or hook registry to a dependency package in place of an
  after-commit event; the event is the hook.
- MUST NOT add a database driver feature to the package's default dependency set.
- MUST NOT publish a package without a passing dry run.
- MUST NOT publish to crates.io or any other registry, set `PUBLISH_CRATE=true`, push a publish
  tag, or merge a publish PR without explicit manual confirmation from the operator for that exact
  crate and version. A dry run is not confirmation.
- MUST NOT commit `playground/.env`.
- MUST NOT tag a version that has not passed `just test-template`.

## 10. Verification

- MUST NOT claim completion when an applicable gate failed.
- MUST NOT hide a check that could not run; name it in the report.
- MUST NOT weaken a lint, test, or CI check to make a change pass.
- MUST NOT silence a compiler warning with `#[allow(...)]`, `#![allow(...)]`, `#[expect(...)]`,
  `-A warnings`, `--cap-lints allow`, or any equivalent suppression. Fix the warning or report
  it; suppression is a fatal error (`01-governance.md` invariant 14).

## 11. Verification

Before finishing, scan the diff against this list. Any hit is a defect, not a style preference.
