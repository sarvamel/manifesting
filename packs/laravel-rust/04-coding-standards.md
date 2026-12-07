# CODING STANDARDS: Style, Formatting, Conventions

This file defines Rust and frontend style for a Laravel for Rust application. It complements the
compiler-enforced rules in `03-architecture.md` and the naming rules in `05-naming.md`.

> [!IMPORTANT]
> Rust style is enforced by `rustfmt` and `clippy`, not by preference. Load the relevant skill in
> `.agents/skills/` before writing framework code (see `01-governance.md`).

---

## Rust Style

### General

- Format with `cargo fmt`. Do not hand-align or hand-wrap; let the formatter decide.
- One item per concern. A file may hold a model, its enums, its policy, and its factory when they
  belong together.
- Prefer immutable bindings. Add `mut` only where mutation happens.
- Return early with guard clauses instead of nesting. A function that needs four indent levels is
  usually two functions.
- Prefer `?` over `match` on a `Result` you only propagate.
- Prefer iterator chains for a transformation, and a `for` loop when the body has side effects or
  early exits. Do not contort a chain to avoid a loop.
- No `unwrap()` or `expect()` on a fallible call in a request path. Return `laravel::Result` and
  propagate. A test may unwrap when the failure is the assertion.

### Item Structure

Within a file, order items:

1. `use` declarations (`std`, external crates, `crate`).
2. Type definitions, structs, enums.
3. `impl` blocks (inherent, then trait impls).
4. Free functions.
5. Test module (`#[cfg(test)]`) when tests live beside the code.

### Function Style

- Functions are verbs and do one thing. Keep the parameter list short; group related values into a
  struct when it grows.
- Take `&str` rather than `&String`, and `&[T]` rather than `&Vec<T>`, when ownership is not needed.
- Return `laravel::Result<T>` for a fallible handler, job, action, or service method.
- An async function that performs I/O stays `async`; do not block inside it.
- A function with a boolean argument that changes its behavior is two functions.

### Visibility

- Default to private. Mark `pub` only what another module uses.
- A handler is `pub` because the router references it. A helper stays private.
- Do not re-export an item the rest of the crate does not use.

### Conditionals and Matching

- Prefer `if let` / `let else` for one pattern, and `match` for several.
- A `match` on a domain enum must handle every variant; do not add a catch-all that hides a new
  variant.
- Use `Option` for absence, not a sentinel value. Use a domain enum for a closed set of states.

### Collections and Ownership

- Prefer borrowing in a signature and owning at the boundary that stores the value.
- `clone()` is a decision, not a default. Clone when two owners genuinely need the value, and say
  why in the commit when it is not obvious.
- Use `Vec<T>` for an ordered list, `HashMap<K, V>` for a lookup, and a typed struct over a tuple
  once the tuple passes two fields.

### Strings

- Use `format!` for interpolation, not `+` and not repeated `push_str`.
- Trim and normalize at the boundary where the value enters, not in every consumer.
- Keep a user-facing message in the copy/localization layer (`20-frontend-and-contracts.md`), not
  inline in a handler.

### Import Ordering

Group imports as `std`, external crates, then `crate`, separated by blank lines. `cargo fmt` does
not reorder groups, so keep the grouping consistent by hand. Within a group, order alphabetically.

```rust
use std::sync::Arc;

use laravel::inertia::{self, Page, props};
use laravel::prelude::*;
use serde::Serialize;

use crate::models::Post;
```

### Canonical Skeletons

Model and factory: section 2 of `12-project-specific/canonical-snippets.md`.

Handler: section 7 of `12-project-specific/canonical-snippets.md`.

Action (multi-step domain work):

```rust
use laravel::prelude::*;
use laravel::time::Timestamp;

use crate::models::Post;

pub async fn publish(post: &mut Post) -> laravel::Result<()> {
    if post.published_at.is_some() {
        return Ok(());
    }

    post.published_at = Some(Timestamp::now());

    post.update().await
}
```

Test: section 10 of `12-project-specific/canonical-snippets.md`.

---

## TypeScript / React Style

### General

- Function components and hooks. No class components.
- One component per file, named for the file (`PostCard.tsx` exports `PostCard`).
- Props typed with an `interface`; no untyped props and no `any`.
- Keep JSX shallow. Extract a named component when a block has its own state or is reused.
- No unused variables or imports; the type-check gate fails on them.

### Component Structure

1. Imports.
2. Types and `interface Props`.
3. Component function with typed props.
4. Derived values and handlers.
5. JSX return.

Full conventions: `14-frontend.md`.

### TypeScript Types

- `interface` for object shapes, `type` for unions and aliases.
- A prop type mirrors the server payload, including `T | null` for an optional field.
- Shared types live in `resources/js/types/`; a page-local type stays in the page until reused.

### CSS Classes

- Tailwind utilities inline. Add a stylesheet only when a utility cannot express the rule.
- Conditional classes go through `cn(...)` or a template literal in one place, not scattered
  string concatenation.
- Colors and spacing come from the Tailwind theme tokens, not raw hex values.

---

## Comment Style

**Do not add comments unless asked.** The code should read without them.

- A comment may explain a reason a reader cannot infer from the code: a non-obvious business
  invariant, a framework constraint, a workaround with a reference, or a `why` decision.
- Never restate what the code does (`// increment total`).
- Never leave a commented-out block in committed code. Delete it; git has the history.
- Keep a doc comment where the tool consumes it (a `#[command]` help string, a public API contract
  that is not obvious from the signature). Do not write a doc comment that repeats the name.

---

## Code Documentation

**Self-explanatory code is mandatory.** Every function should read the way a person explains it,
without a comment. Achieve it through:

- Names that state intent (`publish_post`, `has_unread_comments`), not mechanism (`process`).
- Small functions with one responsibility and a short parameter list.
- Linear flow with guard clauses and early returns.
- Extracting a condition or a side effect into a named predicate or variable.
- Named constants instead of magic numbers.
- No clever one-liners. State the operation plainly.

A line that needs a comment to be understood FAILS this rule. Fix the code (rename, extract,
simplify), do not add the comment.

---

## Formatting Rules (Enforced by Tools)

### Rust

- `cargo fmt` (rustfmt, edition from `Cargo.toml`).
- `cargo clippy --all-targets -- -D warnings` treats a warning as a failure.
- `cargo fmt --check` in CI or before a PR.

### TypeScript / Frontend

- Prettier and ESLint run through the project's `package.json` scripts.
- `npm run types:check` (TypeScript), `npm run check` (lint + format check), `npm run check:fix`
  (apply fixes).
- `npm run build` and, when SSR is enabled, `npm run build:ssr` must pass.

Do not disable a lint rule to make the gate green. Fix the code or record an operator-approved
exception.

---

## File Organization Summary

```
src/
├── app.rs                 ← application configuration: auth, middleware, routing, errors
├── lib.rs                 ← module declarations
├── models/                ← #[model] structs, factories, policies
├── http/
│   ├── handlers/          ← resource handler modules
│   └── middleware/        ← request-wide middleware
├── actions/               ← multi-step domain functions, grouped by domain
├── jobs/                  ← Queueable structs with #[job]
├── workflows/             ← Queueable structs with #[workflow]
├── events/                ← #[derive(Event)] structs
├── listeners/             ← #[listener] functions
├── mail/                  ← Mailable structs
├── notifications.rs       ← notification structs and impls
├── policies/              ← policies not kept beside their model
├── services/              ← external clients and long-lived collaborators
├── console/               ← #[command] functions and the schedule
├── routes/                ← web.rs, api.rs, channels.rs
└── config/                ← config sections (cors, queue, workflow)
database/
├── migrations/            ← forward-only migrate functions
└── seeders/               ← #[seeder] functions
tests/                     ← integration tests
resources/js/              ← Inertia pages, components, types
```

Do not create a folder with no concrete occupant. A domain folder appears when it has several
files, not in advance.

---

Cross-references: architecture and layers `03-architecture.md`; naming `05-naming.md`; frontend
conventions `14-frontend.md`; quality gates `10-quality-gates.md`; canonical code shapes
`12-project-specific/canonical-snippets.md`.
