# TOOLS: Usage of Terminal, Search, Linters, Tests

This file defines how the agent should use tools: terminal, search, filesystem, linters,
formatters, framework commands, tests, static analysis, and external tools. The stack is Rust with
`laravel-rust` 0.1.6, Cargo, the `laravel` CLI, and an optional Node/Vite frontend.

> [!IMPORTANT]
> Version anchor: `laravel-rust` 0.1.6. Command names below come from the guides bundled with that
> crate version. Load the relevant skill in `.agents/skills/` before running a framework command you
> have not used in this project (see `01-governance.md`).

---

## General Tool Principles

1. **Inspect before modifying.** The codebase is the authority. Search before creating.
2. **Reuse before creating.** Before adding a reusable item (action, service, policy, rule),
   search for an existing one that fits.
3. **Evidence-based.** Every pattern you follow MUST be backed by an existing example or an
   installed guide.
4. **Minimize scope.** Modify only files directly relevant to the change.

---

## Terminal Usage

- **Explain modifying commands first** before running them (migrations, installs, git writes).
- Use **non-interactive** flags when available, so a command never waits for a prompt.
- Avoid commands likely to need an interactive terminal (`git rebase -i`, an editor that blocks);
  they hang the session.
- Prefer dedicated file/search tools over shell pipelines where they are available.

---

## Filesystem & Paths

- Use absolute paths when referring to files in tool arguments.
- Follow the current working directory of the shell.
- Never modify files outside the change's context.

---

## Parallelism

- Run independent searches and reads in parallel.
- Never run dependent commands in parallel; chain them sequentially.

---

## Linting & Formatting

### Rust

- Format with `cargo fmt`. Verify without writing with `cargo fmt --check`.
- Lint with `cargo clippy --all-targets -- -D warnings` so a warning fails the gate like CI.
- These commands are part of the required verification set (`10-quality-gates.md`).

### TypeScript / Frontend (conditional)

- Prettier and ESLint run through the project's `package.json` scripts. Do not invent commands.
- Type-check with `npm run types:check`; lint and format with `npm run check`, and apply fixes
  with `npm run check:fix`.
- These are the same commands CI runs; keep them green locally.

---

## Framework Commands

Run console commands through the `laravel` CLI from any directory inside the project, or through
Cargo when the CLI is not installed:

```shell
laravel route:list
cargo run -- route:list
```

Common commands for this stack:

```shell
# Inspect
laravel --version                # installed CLI version
laravel list                     # available commands
laravel help route:list          # help for one command
laravel route:list               # registered routes: method, URI, handler
laravel migrate:status           # applied vs pending migrations
laravel schedule:list            # registered scheduled tasks
laravel workflow:list            # workflow runs and status

# Schema
laravel make:migration add_status_to_orders_table
laravel migrate
laravel db:seed
laravel schema:dump              # squash migrations into a schema file

# Diagnostics
RUST_LOG=debug laravel serve     # verbose logs (example)
```

- Read the project's `Cargo.toml` and `package.json` scripts before inventing a command.
- `migrate:fresh` drops and rebuilds the whole schema. Use it only on a disposable local database,
  never on data you need.
- Preview a destructive command's effect (`migrate:status`, `route:list`) before running it.

---

## Debugging & Diagnostics

- Use the `tracing` crate; set verbosity with `RUST_LOG` for one run instead of editing code.
- Inspect SQL with `db::listen` temporarily; remove the listener before committing.
- `laravel route:list` is the fastest way to confirm a handler is registered and at which URI.
- `cargo tree -i laravel-rust` and `Cargo.lock` confirm which crate version is actually built.
- Do not add a debug print and leave it. Remove it, or report deliberately and record why.

---

## Static Analysis

- `cargo clippy` is the static-analysis gate. Treat a new warning as a failure of the change that
  introduced it.
- `cargo check` gives a fast type check while iterating.
- The Rust compiler enforces several rules from this pack (no unhandled `Result`, `PasswordHash`
  not serializable). Do not silence a real error with `unwrap`/`expect` to get a build.

---

## Tests

- Run targeted tests while iterating: `cargo test posts`.
- Run the full suite before opening a PR: `cargo test`. `cargo nextest run` is supported.
- Treat failures honestly: reproduce, isolate, fix the cause, rerun. See `16-debugging.md`.

---

## External Tools

- `cargo` for build, test, clippy, fmt.
- `laravel` (or `cargo run --`) for framework and console commands.
- `npm` for frontend scripts; do not swap in another package manager unless the project already
  uses it.
- `gh` for pull requests when the operator asks. Confirm before any remote-writing command.

---

## Background & Interactive Processes

- Do NOT start a long-running process in the agent session: `laravel dev`, `laravel serve`,
  `laravel queue:work`, `laravel reverb:start`, `laravel schedule:work`, or `npm run dev*`.
  Run them in a separate terminal and ask the user for the logs or errors you need.
- A console command that prompts (`console::ask`) cannot run unattended. Add a flag or an
  environment override, or ask the operator to run it.
- When you must restart a worker after a code change, use `laravel queue:restart` rather than
  leaving a stale worker running.

---

## Broken / Prohibited Tool Usage

- Running a dev server inside the agent session and waiting on it.
- `unwrap()`/`expect()` on a fallible call only to make the compiler stop complaining.
- Editing a migration that has already run instead of adding a new one.
- `migrate:fresh` against a database with data you do not intend to destroy.
- Committing a change with a failing `cargo clippy` or `cargo fmt --check`.
- Inventing a command instead of reading `Cargo.toml`/`package.json`.

---

Cross-references: quality gate command set `10-quality-gates.md`; migration safety
`19-data-reliability.md`; environment reproduction `21-state-delivery-environment.md`.
