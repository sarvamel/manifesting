# FORBIDDEN BEHAVIOR: Explicit Prohibitions

> [!IMPORTANT]
> **This file is the SINGLE SOURCE OF TRUTH for prohibited behaviors.** Modules 03, 05, 06,
> 07, 10, 15–18, 20, 21 and project-specific files may reference these prohibitions, but the
> authoritative list lives here. When adding/removing a prohibition, update THIS file: do not
> drift the other modules. If another module conflicts with this file, this file wins (see
> `01-governance.md` conflict resolution).

The following behaviors are explicitly forbidden. These are absolute rules unless the user
explicitly overrides them for a specific task.

---

## Architecture Violations

- ❌ Writing any code before reading the build specification (root
  `MASTER_BUILD_SPECIFICATION.md`), or before creating it via detailed operator Q&A when it does
  not exist.
- ❌ Guessing project specifications (feature names, columns, relations, conventions) that belong
  in `MASTER_BUILD_SPECIFICATION.md` instead of discussing with the operator.
- ❌ Putting business logic in an HTTP handler or console command. The handler is a short summary of
  the HTTP exchange: receive typed input, authorize, delegate, return a response.
- ❌ Bypassing the model's typed queries with ad-hoc SQL strings scattered through handlers or
  actions. Raw SQL is allowed only when the query builder cannot express the query, and then it is
  parameterized and kept in one place.
- ❌ Wrapping a plain async function in an empty struct, a one-implementation trait, or a manager
  layer that adds no behavior. Actions are functions under `src/actions/`.
- ❌ Resolving a model or table by string name at runtime. The framework works with typed model
  types; do not reintroduce dynamic lookup.
- ❌ Creating unnecessary abstractions or speculative generics (only create a trait or generic when
  a second implementation or a real, immediate need exists).
- ❌ Creating files outside the feature's context.
- ❌ Violating dependency direction rules:
  - Route → Handler → Action / Model
  - Handler → Job / Service / Event
  - Model → Handler (a model must not depend on the HTTP layer)
  - Action → HTTP extractors (`Valid<T>`, `Query<T>`): an action takes domain types, not the
    request surface, so it stays callable from jobs and commands
  - Circular module dependencies
- ❌ Introducing circular module dependencies.
- ❌ Reproducing legacy duplicate type names when a canonical contextual type exists (for example
  creating `CreatePostAction` alongside `posts::store`).

---

## Style Violations

- ❌ Omitting the framework test attribute on feature tests (`#[laravel::test]`; see
  `06-testing.md`).
- ❌ Adding comments unless asked.
- ❌ Writing code that is not self-explanatory: a line that needs a comment to be understood;
  fix the code (rename/extract/simplify), do not comment it.
- ❌ Adding comments that re-state what the code does (chit-chat, e.g. `// increment total`).
- ❌ Using `unwrap()`/`expect()` on user input, network, filesystem, or database results where an
  error should propagate with `?`. A remaining `expect()` must name an invariant that makes the
  failure unreachable.
- ❌ Using `panic!()` for ordinary error handling, or `todo!()`/`unimplemented!()` in committed code.
- ❌ Leaving `dbg!()`, `println!()`, or ad-hoc debug output in committed code.
- ❌ Silencing an unused item with `#[allow(dead_code)]` instead of deleting it or documenting a
  real reason in the decision log.
- ❌ Writing `unsafe` code without a written justification and an operator decision; `unsafe` is
  not a shortcut around the borrow checker.
- ❌ Cloning large data or calling `.unwrap()` to silence the borrow checker instead of fixing the
  ownership design.
- ❌ Using tabs for indentation (rustfmt uses spaces).
- ❌ Using generic/technical names for domain concepts (`Manager`, `Helper`, `Utils`, `DataHandler`).

---

## UI & Copy Violations

- ❌ Producing UI copy, user-facing text, or prose output containing AI-slop patterns: marketing
  buzzwords (the Empty AI Vocabulary list), un-evidenced claims, generic filler, when the
  anti-slop filter (`.opencode/skills/antislop/SKILL.md` + concern skill) is available; the
  filter's Delivery Gate MUST run before such output is final (see `10-quality-gates.md`).
- ❌ Silently bypassing the anti-slop gate or allowlisting its findings without justification in
  the decision log: the filter, when installed, is authoritative for what counts as AI-slop.

---

## Implementation Violations

- ❌ Modifying third-party crate source (the Cargo registry copy) without confirmation. Patch via a
  local fork or an upstream change; do not edit the registry.
- ❌ Adding a dependency without checking the existing codebase and Cargo features first, and
  without whitelist approval in `MASTER_BUILD_SPECIFICATION.md`.
- ❌ Refactoring working code (speculative refactoring).
- ❌ Fixing bugs not directly related to the current task.
- ❌ Doing work directly on `develop` or `main` (create a feature branch from `develop`).
- ❌ Pushing to `main`, or targeting `main` with a PR, outside the approved release flow (main
  accepts changes only via a green-CI, reviewed release PR from `develop`: see `08-git.md`).
- ❌ Creating empty commits.
- ❌ Pushing secrets or credentials.
- ❌ Running the full test suite unless explicitly asked.
- ❌ Replacing the real test database or the framework's fakes with hand-rolled mock layers
  (use `refresh_database` and the framework's fake helpers: `06-testing.md`).
- ❌ Calling an action through an empty struct or a static-style wrapper; actions are plain
  functions under `src/actions/`.
- ❌ Reproducing any `// BAD` pattern from the Retired Patterns section of
  `12-project-specific/canonical-snippets.md`.
- ❌ Referencing types, methods, attributes, or macros that do not exist (broken imports, unknown
  methods, an attribute from another framework). Verify the target against the installed skill,
  the installed guide, or the codebase before using it.
- ❌ Passing fields to a model or an input struct that do not match the migration columns or the
  validation rules.
- ❌ Inventing types, methods, signatures, attributes, or API behavior from memory without opening
  the installed guide or the real file (`12-project-specific/canonical-snippets.md`,
  evidence-anchored programming). "It probably has `update`" is a violation; verify first.
- ❌ Marking work complete without the Senior Self-Review Rubric (`10-quality-gates.md`) and the
  edge-case probes (`15-edge-cases.md`) applied to the touched code paths: the honest estimate of
  "done" includes the boundaries tested. See `16-debugging.md` for the loop a live bug must follow
  (reproduce → isolate → hypothesize → minimal fix → verify), not shotgun edits.
- ❌ Swallowing errors silently (`let _ = ...;`, `.ok()` with no handling, `unwrap_or_default()`
  that hides a failure, an empty `if let Ok(..) {}`) without a documented reason. Errors are a
  contract (`20-frontend-and-contracts.md`); an absorbed error without a decision-logged reason is
  a defect.
- ❌ Hardcoding user-facing strings into code/components instead of the project's lang/message
  source when the project uses i18n (`20-frontend-and-contracts.md`, UI text & i18n).
- ❌ Adding a dependency without audit + justification: existing-alternative check, `cargo audit`,
  and a decision-log reason; a crate duplicating an existing capability is scope creep
  (`21-state-delivery-environment.md`).
- ❌ Running irreversible data operations (dropping columns/tables, lossy type changes, data
  deletion) without operator confirmation, and writing schema changes without a reversible or
  explicitly forward-only plan recorded in the migration (`19-data-reliability.md`).
- ❌ Building phase N+1 before phase N is verified, or declaring a multi-layer feature complete
  without per-phase verification (`18-planning-and-safe-change.md`, phase decomposition).
- ❌ Introducing dead code: an unused struct field, parameter, import, function, `#[allow(dead_code)]`
  attribute, or a module that nothing references (Necessity Ladder: `03-architecture.md`).

---

## Security Violations

- ❌ Storing plaintext passwords.
- ❌ Exposing sensitive data in responses.
- ❌ Trusting user input without validation.
- ❌ Committing secrets or API keys.
- ❌ Logging passwords, tokens, or sensitive data.
- ❌ Returning raw database errors to users.
- ❌ Building SQL query strings by concatenating user input (always parameter binding:
  `13-database.md`).
- ❌ Skipping CSRF verification on state-changing requests when sessions/cookies are used.
- ❌ Putting authorization only in the UI; the handler must enforce it server-side (`07-security.md`).

---

## Scope Violations

- ❌ Modifying unrelated files.
- ❌ Making speculative changes.
- ❌ Fixing unrelated issues while implementing a feature.
- ❌ Creating frontend pages, jobs, or console commands unless explicitly asked (the feature stops
  at the handler plus the model, action, and migration it needs by default).

---

## Unknown Territory Handling

When you encounter a situation not covered by these instructions:

1. State the problem clearly.
2. Propose the minimal fix.
3. Get user confirmation before proceeding.
4. Do not invent new patterns without evidence from the installed skill, the installed guide, or
   the codebase.
