# 02 — Agent Workflow

Scope: GLOBAL. The mandatory sequence for every task, plus decision trees for common changes.

## Workflow

### Step 0 — Spec gate

- Read `MASTER_BUILD_SPECIFICATION.md` in the project root.
- If it is missing and the project is greenfield, STOP. Interview the operator about features,
  entities, database design, conventions, dependencies, and business flows. Write the specification
  completely before writing code.
- If it exists but the task contradicts it, ask the operator before changing either.

### Step 1 — Classify the task and load context

| Task | Read |
| --- | --- |
| New endpoint or feature | `03-architecture.md`, skill `writing-laravel-rust-apps` |
| Model, query, migration | `13-database.md`, skill `database-and-models` |
| Request validation or form | `07-security.md`, skill `validation-and-input` |
| Login, policy, permissions | `07-security.md`, skill `auth-and-authorization` |
| Job, event, schedule, workflow | `19-data-reliability.md`, skill `queues-and-workflows` |
| Inertia page or React component | `14-frontend.md`, `20-frontend-and-contracts.md`, skill `inertia-frontend` |
| Tests | `06-testing.md`, skill `testing-laravel-rust-apps` |
| Package creation | `12-project-specific/everything-laravel-rust.md`, `12-project-specific/package-names.md`, skill `creating-laravel-rust-packages` |
| Framework upgrade | `21-state-delivery-environment.md`, skill `upgrading-laravel-rust` |

### Step 2 — Read version-matched docs

Run the docs-path script from the vendored skill:

```sh
node .agents/skills/writing-laravel-rust-apps/scripts/docs-path.mjs
```

Read the guide for the subsystem you are changing. If the project installs the skills elsewhere,
use the path where they were installed. Do not proceed on memory of another version.

### Step 3 — Inspect before writing

- Find the nearest sibling handler, model, test, or page that already does something similar.
- Check module registration: `src/lib.rs`, `src/models/mod.rs`, and any `mod.rs` that must declare a
  new file.
- Check `Cargo.toml` feature flags before using an optional driver or integration.
- Read the existing test for the endpoint or behavior you are changing.

### Step 4 — Plan

Write a short plan before editing:

- files to add or change;
- data changes and migration order;
- authorization and validation decisions;
- test cases, including boundary cases from `15-edge-cases.md`;
- verification commands.

### Step 5 — Implement

- Keep handlers thin: receive typed input, authorize, perform one action, return a response.
- Put reusable multi-step domain operations in `src/actions/` as plain async functions.
- Put slow or retryable side effects in jobs; put external API calls in services.
- Register every new module; an undeclared module is silently skipped by Rust.
- Prefer small, reviewable steps over one large edit.

### Step 6 — Verify

Run the gates in `10-quality-gates.md` that apply. Fix the root cause; do not weaken a check.

### Step 7 — Diff review

Read the diff as a reviewer:

- Is the change inside the requested scope?
- Does naming match siblings?
- Are authorization, validation, and mass assignment explicit?
- Are migrations forward-only and database-safe?
- Do tests assert behavior, not framework internals?
- Did any vendor file or unrelated module change without reason?

### Step 8 — Report

State: what changed, files touched, commands run, results, and what was not run. Name any decision
logged under `01-governance.md`.

## Decision trees

### Where does this code go?

1. Is it an HTTP handler for a standard action? → `src/http/handlers/<resource>.rs`.
2. Is it a non-CRUD operation on a resource? → new sub-resource module such as
   `src/http/handlers/published_posts.rs`.
3. Is it a reusable multi-step domain operation? → `src/actions/` as a plain function.
4. Is it slow, retryable, or external? → `src/jobs/` or `src/services/`.
5. Is it a model, policy, or factory? → one file under `src/models/`, ordered model, policy,
   factory.
6. Is it a shared value object, enum, or rule? → the owning domain module, or `src/rules.rs` for
   validation rules.
7. Is it package wiring? → `src/provider.rs`.

### Adding an endpoint

1. Choose the resource module and action.
2. Define the input struct with `#[laravel::input]`, the authorization mode, and rules.
3. Add the route in the owning route module.
4. Implement the handler.
5. Add the frontend page or JSON response.
6. Add the boundary tests: unauthenticated, unauthorized, invalid input, happy path.
7. Run the gates.

### Changing the schema

1. Generate a new migration; never edit a shipped one.
2. Use a transaction by default; use a non-transactional connection only when the statement requires
   it.
3. For MySQL, keep each DDL change in its own migration.
4. Update the model and factory.
5. Add or update tests that read and write the changed fields.
6. Run migrations against every database target the project supports.

### Adding a package capability

1. Read the template module and load the package skill.
2. Decide which provider registration the capability needs.
3. Add config, service, command, route, view, asset, migration, schedule, or error handling in the
   template's existing structure.
4. Add a package test and a playground check when the capability touches HTTP or the database.
5. Run the package matrix.

### Upgrading the framework

Follow the `upgrading-laravel-rust` skill in order. Read the new version's upgrade guide after the
version bump, apply sections oldest to newest, then run formatting, clippy, tests, and a CLI smoke
check.

## Checklists

### Feature checklist

- [ ] Spec or task requirement read.
- [ ] Version-matched docs read for the API used.
- [ ] Sibling pattern inspected.
- [ ] Route, handler, input, authorization, and response implemented.
- [ ] Module declared in `mod.rs` and `src/lib.rs` where needed.
- [ ] Tests: unauthenticated, unauthorized, invalid, happy path.
- [ ] Gates run.
- [ ] Diff reviewed.

### Bug checklist

- [ ] Reproduced with a test or a concrete request.
- [ ] Root cause isolated, not guessed.
- [ ] Minimal fix applied.
- [ ] Regression test added.
- [ ] Gates run.
- [ ] Report states the cause and the fix.

### Package checklist

- [ ] Stem accepted by the operator: two concatenated words that read as a fruit, tree, flower,
      food, or drink name, pass the naturalness screen (absurd in combination, natural in grammar),
      and are not `active` or `retired` in `12-project-specific/package-names.md` before acceptance.
- [ ] Registry row added or promoted to `active` with the accepted stem.
- [ ] Template copied and initialized with the template's initialization script.
- [ ] Sample domain replaced.
- [ ] Provider registrations updated.
- [ ] Tests pass on SQLite.
- [ ] PostgreSQL, MySQL, playground, and template tests run when available.
- [ ] Release path chosen.
- [ ] Operator confirmed the registry publish for this exact crate and version (when publishing).
