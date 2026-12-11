# 04 — Coding Standards

Scope: UNIVERSAL. Rust style and error-handling rules for Laravel for Rust projects.

## 1. Formatting and linting

- `cargo fmt` is the formatter. Do not hand-format against it.
- `cargo clippy --all-targets -- -D warnings` is the lint gate.
- Edition 2024, MSRV 1.99 for the skeleton and template. Do not use a newer language feature without
  confirming the project's `rust-version`.
- `unsafe_code` is forbidden in the package template. Keep it forbidden unless the operator
  explicitly approves a documented exception.
- A warning MUST be fixed, never silenced. Do not add `#[allow(...)]`, `#![allow(...)]`,
  `#[expect(...)]`, or a compiler flag that lowers the lint level. If the fix is out of scope,
  stop and report the warning instead of suppressing it.

Verification:

```sh
cargo fmt --all -- --check
cargo clippy --all-targets -- -D warnings
```

## 2. Idiomatic Rust

- Name types with domain nouns and functions with verbs.
- Prefer concrete types and direct model queries over trait objects and wrappers.
- Use early returns and `?` to keep the main path flat.
- Keep explicit `match` and `if` branches when they read clearer than a dense expression.
- Use single blank lines like paragraph breaks: setup, guards, main work, final return. Do not put a
  blank line immediately inside a block.
- Keep tightly related lines together; do not split for a line count.
- Prefer `laravel::prelude::*` in handlers and routes; check the installed prelude guide for what it
  includes.

## 3. Error handling

- Return `laravel::Result<T>` from handlers, actions, jobs, commands, and tests.
- Use `?` for propagation; do not swallow an error with `let _ =` unless the error is deliberately
  ignored and the reason is written down.
- Define typed domain errors with `thiserror` and map them to an HTTP status when the error is part of
  the package or domain contract.
- Do not panic in request, job, or command paths for expected failures. Panics are for invariant
  violations.
- When a handler returns a response directly, use the framework response types rather than
  constructing raw status codes.

## 4. Comments

- Write comments sparingly. Let names and small functions explain the code.
- Never narrate what a block does.
- Use a comment only for a non-obvious *why*: an external API quirk, a subtle invariant, a
  workaround with a reference.
- Do not leave commented-out code, TODO placeholders, or commented history in a change.
- Do not add docs to every function; the package template warns on missing docs for public items, so
  document public API items when the warning applies.

## 5. Strings, time, and numbers

- Read the current time with `laravel::now()`, never `SystemTime::now()` or a direct clock call, so
  tests can control time with `app.travel(...)`.
- Use readable duration helpers such as `5.minutes()`, `30.seconds()`, `24.hours()`.
- Use `laravel::numeric::Decimal` for money and exact decimals, never `f64`.
- Do not hardcode IDs in tests or fixtures; use the created model's actual `id`.

## 6. Imports and module order

- Group framework imports, crate imports, and standard-library imports in the style used by sibling
  files.
- Follow the existing module order in `src/lib.rs` and `mod.rs`; add the new module where its domain
  belongs.
- Do not create a module file without declaring it.

## 7. Serialization

- Models derive what the `#[model]` macro provides. Do not derive `Clone`, `Debug`, or `Serialize`
  again on a model.
- Mark secret-bearing fields such as `PasswordHash` and `RememberToken` with `#[serde(skip)]`.
- Pass only the props a page needs; do not serialize whole models when a summary is enough.

## 8. Configuration

- Read environment variables through typed configuration in `src/config/`, not by scattering
  `std::env` calls through handlers.
- Use a project-specific prefix for environment variables.
- Provide defaults in the config struct; do not make every deployment set every key.

## 9. Verification

- Format and clippy pass.
- No new `unsafe`, panic path, or swallowed error without a written reason.
- No `allow`, `expect`, or lowered lint level added to silence a warning.
- Time and money use the framework helpers.
- No undocumented deviation from sibling style.
