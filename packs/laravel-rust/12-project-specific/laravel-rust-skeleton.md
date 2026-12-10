# 12 — Project-Specific: laravel/rust Skeleton

Scope: PROJECT-SPECIFIC. Invariants of the official `laravel/rust` skeleton. Apply when the
repository is built from that skeleton; verify against the project's own manifest before assuming a
version.

## 1. Identity

| Field | Value |
| --- | --- |
| Package | `laravel-rust-skeleton` 0.1.0 |
| Library name | `app` |
| Framework | `laravel-rust` 0.3 |
| Framework features | `database-postgres`, `redis`, `sqs` |
| Edition / MSRV | 2024 / Rust 1.99 |
| Frontend | Inertia + React + TypeScript + Tailwind |
| Source | https://github.com/laravel/rust, branch `0.x`, commit `fbfe533`, 2026-12-08 |

The skeleton is an application, not a package. The package template is a separate identity; see the
everything module.

## 2. Layout

| Path | Responsibility |
| --- | --- |
| `src/app.rs` | `Application::configure()`, migrations, auth, routing, middleware |
| `src/routes/web.rs`, `api.rs`, `channels.rs` | Route definitions |
| `src/http/handlers/` | Request handlers by resource |
| `src/http/middleware/` | Middleware including `HandleInertiaRequests` |
| `src/models/` | Models and factories |
| `src/config/` | Configuration structs |
| `src/console/` | Console commands and schedule |
| `src/events/`, `src/listeners/` | Events and listeners |
| `database/migrations/` | SQL migrations |
| `resources/js/pages/` | Inertia React pages |
| `tests/` | Feature and direct component tests |

## 3. Commands

```sh
cargo test
cargo test posts
laravel <command>          # or: cargo run -- <command>
cargo clippy --all-targets
cargo fmt
npm run types:check
npm run check
npm run build
npm run build:ssr
```

## 4. Invariants

1. Keep the library name `app`; tests import from `app::*`.
2. Declare every new module in `src/lib.rs` and every submodule in the relevant `mod.rs`.
3. Check sibling files before adding a pattern.
4. Keep handlers lean and resource-oriented; use a sub-resource module for non-CRUD operations.
5. Keep a model's factory and policy in the model file.
6. Group small event or listener sets rather than splitting every type into its own file.
7. Prefer direct model queries and concrete types; no speculative repositories or wrappers.
8. Read version-matched docs; never guess from Laravel PHP or another Rust framework.
9. Write HTTP feature tests and test jobs, listeners, and scheduled logic directly.
10. Do not create unsolicited documentation files.

## 5. Skeleton-specific evidence

- Layout and commands: https://github.com/laravel/rust/blob/0.x/AGENTS.md
- Manifest and features: https://github.com/laravel/rust/blob/0.x/Cargo.toml
- Application patterns: https://github.com/laravel/rust/tree/0.x/.agents/skills

## 6. Confidence

CONFIRMED for the skeleton commit above. A consumer project may have changed the layout; inspect its
manifest and source before applying a skeleton invariant.
