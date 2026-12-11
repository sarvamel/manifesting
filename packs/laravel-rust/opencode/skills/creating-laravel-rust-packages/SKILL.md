---
name: creating-laravel-rust-packages
description: Creates, renames, and maintains a Laravel for Rust package from the everything-laravel-rust template, covering init-package.sh, provider registration, config, commands, routes, views, assets, migrations, the SQLite/PostgreSQL/MySQL test matrix, the playground, and release checks. Use when scaffolding a package, adding a package capability, or preparing a package release.
---

# Creating Laravel for Rust Packages

Source template: https://github.com/sarvamel/everything-laravel-rust (commit `39654e5`, release
`everything-laravel` 0.1.1, retrieved 2026-12-10). The template pins `laravel-rust` 0.1.6 and Rust
edition 2024 with MSRV 1.99.

## 1. Read the Version-Matched Framework Docs First

Never guess a Laravel for Rust API from Laravel PHP. Locate the docs bundled with the installed
`laravel-rust` crate:

```sh
node .agents/skills/writing-laravel-rust-apps/scripts/docs-path.mjs
```

Read `<docs>/documentation.md` for the table of contents, then the guide you need. The template and
the upstream skeleton may pin different framework versions; the installed crate's docs win.

## 2. Start From a Copy, Never From the Original

```sh
cp -r everything-laravel-rust nanasmuda-laravel-rust
cd nanasmuda-laravel-rust
scripts/init-package.sh nanasmuda-laravel nanasmuda
```

`init-package.sh` refuses to run unless `Cargo.toml` still says `name = "everything-laravel"`. Never
run it in the template checkout itself.

The script accepts kebab-case names only and rewrites the crate, library, repository, provider,
config type, command, environment prefix, route and view namespaces, asset name, docs, tests, and
CI. The self-reference defaults to the crate name with a trailing `-laravel` removed; pass it
explicitly when the default is wrong:

```sh
scripts/init-package.sh nanasmuda-laravel nanasmuda
```

The stem MUST be exactly two concatenated lowercase words that read as a fruit, tree, flower, food,
or drink name (`nanasmuda`, `matchalatte`, `darkcocho`), pass the naturalness screen (absurd in
combination, natural in grammar; `kopisusu` passes, `durianterbang` fails), and MUST NOT be `active`
or `retired` in the package-name registry before the operator accepts it. Read `05-naming.md`
section 5.1 and `12-project-specific/package-names.md` before proposing a name, and record the
accepted stem as `active` after confirmation. A name that breaks this rule is a fatal error: stop
before scaffolding.

Keep the three names distinct:

| Identity | Example | Used for |
| --- | --- | --- |
| GitHub repository | `nanasmuda-laravel-rust` | clone URL, checkout directory |
| Crate | `nanasmuda-laravel` | Cargo dependency, `cargo -p`, `nanasmuda_laravel` imports |
| Self-reference | `nanasmuda` | commands (`nanasmuda:greet`), env prefix (`NANASMUDA_*`), route/view namespaces, `NanasmudaServiceProvider`, `NanasmudaConfig` |

## 3. Review the Renamed Manifest

After initialization, review `Cargo.toml`:

- `description`, `repository`, `keywords`, `categories`, `include`.
- `[lib] name` (the template uses `everything_laravel`; the script rewrites it).
- The `laravel-rust` version floor and feature set. The package must not select a database driver;
  applications enable `database-postgres`, `database-sqlite`, or `database-mysql` themselves.
- `publish = false` if the repository is template-only.

## 4. Replace the Sample, Keep the Wiring

The sample exists to prove the environment works end to end. Replace the sample domain, but keep
the provider registering each capability the package needs. In `src/provider.rs`:

- configuration sections;
- singleton or bound services;
- discovered commands via `app.discover(env!("CARGO_CRATE_NAME"))`;
- migrations;
- routes, middleware, views, and assets;
- scheduled tasks;
- typed error handling.

Applications install the crate and add the provider in their `src/app.rs`. The package does not
own the application's driver choice.

### Package layout taxonomy

The template ships one file per capability (`src/http.rs`, `src/models.rs`, `src/greeting.rs`).
Once the package grows past the sample, adopt the application taxonomy instead of growing flat
files:

| Responsibility | Directory |
| --- | --- |
| HTTP handlers / middleware | `src/http/handlers/`, `src/http/middleware/` |
| Domain actions | `src/actions/` (group by domain) |
| Container services and API clients | `src/services/` |
| Models, factories, policies | `src/models/` |
| Jobs, workflows, events, listeners | `src/jobs/`, `src/workflows/`, `src/events/`, `src/listeners/` |
| Mail, notifications, rules | `src/mail/`, `src/notifications/`, `src/rules/` |
| Small pure functions | `src/support/` or `src/helpers/` (one function per file) |
| Provider wiring | `src/provider.rs` |
| Migrations, views, assets | `database/migrations/`, `resources/views/`, `public/` |

Rules:

- Promote `src/http.rs` to `src/http/handlers/` plus `src/http/middleware/` at the second file of
  that responsibility; do not append unrelated handlers to one growing file.
- One implementation per file: one model per file in `src/models/` (an enum that types a model column
  stays in that model's file; an input DTO or value object lives in `src/support/`), one command per
  file in `src/console/`, one pure function per file in `src/support/`. Promotion without splitting
  leaves the defect in a new directory.
- One responsibility per directory, then group by domain inside a layer.
- No `src/common/`, `src/misc/`, or `src/utils/`; `support/`/`helpers/` hold one small pure function
  per file, grouped into concern subdirectories when there is more than one, plus the input and value
  types the package accepts.
- Declare every new module in `src/lib.rs` and its parent `mod.rs`.
- Record the layout in `docs/` once the package ships more than the sample domain.

## 5. Match the Template's Conventions

- Typed configuration with a package-specific env prefix. Do not read env vars in handlers.
- Services registered with `#[singleton]` (or `#[bind]` for fresh values), resolved via `Inject<T>`.
- Commands declared with `#[command("nanasmuda:verb")]` and tested through `app.command(...)`.
- Routes under a package namespace; views registered with a namespace such as `nanasmuda::greeting`;
  assets served under `/vendor/nanasmuda/`.
- Models, factories, and migrations follow the framework skill rules: `#[model]`, forward-only
  migrations, factories beside models.
- Tests use the package test application in `tests/common/mod.rs`; keep SQLite as the default and
  use `TEST_DATABASE_URL` for PostgreSQL and MySQL.

## 6. Run the Test Matrix

```sh
just test            # SQLite in memory + doctests
just test-pg         # PostgreSQL on 127.0.0.1:5433
just test-mysql      # MySQL on 127.0.0.1:3307
just test-playground # playground smoke tests
just test-template   # copy, init-package.sh, build and test the copy
just lint            # cargo fmt --check + clippy -D warnings
just docs            # rustdoc with warnings denied
just publish-dry-run # cargo publish --dry-run
just ci              # lint + test + playground + docs + dry run
just ci-full         # ci + PostgreSQL + MySQL + template initialization
```

Docker services expose PostgreSQL on 5433, MySQL on 3307, and Redis on 6380. The playground is a
real Laravel for Rust application; use it for migrations, routes, middleware, policies, and HTTP
checks.

## 7. Prepare the Release

Decide the product path before the first release:

- **Template-only**: set `publish = false`, remove or disable the publish job, drop crates.io
  installation text, keep the release workflow if you want GitHub releases.
- **Published crate**: update `version` and `CHANGELOG.md`, raise the `laravel-rust` floor only
  after testing, run the full checks, inspect `cargo package --list`, and tag `vX.Y.Z` only after
  the dry run passes.

Publishing is manual and irreversible: get explicit confirmation from the operator for the exact
crate and version before tagging for publish, running `cargo publish`, or enabling the publish job.
A dry run is not confirmation.

`cargo package --list` must include `src/`, `database/migrations/`, `resources/views/`, `public/`,
`docs/`, `README.md`, `LICENSE.md`, `CHANGELOG.md`, and `build.rs`. It must exclude `target/`,
`.env`, and `playground/`.

## Footguns

- Do not commit `playground/.env` or the temporary `[patch.crates-io]` block used for local
  testing.
- Do not add a database driver feature to the package's own dependency list as a default.
- Do not edit or rename a migration that has already run; write a forward migration.
- Do not skip `just test-template` after changing names or provider wiring; it is the check that
  proves renaming still builds.
- Do not publish, tag for publish, or set `PUBLISH_CRATE=true` without the operator's confirmation
  for that exact version.
- Do not claim a release is ready without `just ci-full` when Docker is available.

## Report

State the package name, crate name, self-reference, the registry row appended for the accepted stem,
files replaced, commands run, which database targets were exercised, and any check that was not run.
