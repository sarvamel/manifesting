# 12 — Project-Specific: everything-laravel-rust Package Template

Scope: PROJECT-SPECIFIC. Creating and maintaining a Laravel for Rust package from the
`everything-laravel-rust` template.

Evidence: https://github.com/sarvamel/everything-laravel-rust, commit `39654e5`, release
`everything-laravel` 0.1.1 (2026-12-07), retrieved 2026-12-10.

## 1. Identity

| Field | Value |
| --- | --- |
| Repository | `everything-laravel-rust` (clone URL, checkout directory) |
| Crate | `everything-laravel` (`cargo -p`, `everything_laravel` imports) |
| Self-reference | `everything` (commands, env prefix, namespaces, `EverythingServiceProvider`, `EverythingConfig`) |
| Framework pin | `laravel-rust` 0.1.6 |
| Edition / MSRV | 2024 / Rust 1.99 |
| License | MIT |

The template pins an older framework than the upstream skeleton (`laravel-rust` 0.3). Read the
installed crate's docs before applying a skill example that was written against a newer version.

## 2. Start from a copy

```sh
cp -r everything-laravel-rust nanasmuda-laravel-rust
cd nanasmuda-laravel-rust
scripts/init-package.sh nanasmuda-laravel nanasmuda
```

Rules:

- Never run the script in the pristine template; it refuses unless `Cargo.toml` says
  `name = "everything-laravel"`.
- Names must be kebab-case (`^[a-z][a-z0-9-]*$`).
- The stem MUST be exactly two concatenated words that read as a fruit, tree, flower, food, or drink
  name, pass the naturalness screen (`kopisusu` yes, `durianterbang` no), be accepted by the
  operator, and not be `active` or `retired` in `package-names.md` before acceptance. Detail:
  `05-naming.md` section 5.1.
- The self-reference defaults to the crate name with a trailing `-laravel` removed.
- Pass the self-reference explicitly when the default is wrong:
  `scripts/init-package.sh nanasmuda-laravel nanasmuda`.
- The script rewrites the crate, library, repository, provider, config type, command, env prefix,
  route and view namespaces, asset name, tests, docs, and CI.
- It avoids GNU-only `sed -i` and Bash 4 case conversion, so it runs on macOS Bash 3.2.

## 3. Layout

| Path | Responsibility |
| --- | --- |
| `src/lib.rs` | Public API and doctest |
| `src/config.rs` | Typed configuration section |
| `src/console.rs` | Discovered command |
| `src/error.rs` | Typed error with an HTTP status |
| `src/greeting.rs` | Singleton service |
| `src/http.rs` | Route handlers and query extraction |
| `src/models.rs` | Model and factory |
| `src/provider.rs` | Config, migrations, routes, views, assets, schedule, errors |
| `database/migrations/` | Package migrations |
| `resources/views/` | Namespaced views |
| `public/` | Assets served under `/vendor/<self>/` |
| `tests/common/mod.rs` | Test application and database switch |
| `tests/database/migrations/` | Host tables needed by tests |
| `tests/template.rs` | Package integration tests |
| `playground/` | Real application wired to the package |
| `docs/` | Package documentation |
| `docker-compose.yml` | PostgreSQL 18, MySQL 8.4, Redis |
| `justfile` | Development recipes |

### Taxonomy for a new package

The template ships one file per capability (`src/http.rs`, `src/models.rs`, `src/greeting.rs`) as a
starting sample. A package that grows past that sample MUST adopt the application taxonomy from
`03-architecture.md` section 1 instead of growing flat files:

| Responsibility | Directory |
| --- | --- |
| HTTP handlers | `src/http/handlers/` |
| HTTP middleware | `src/http/middleware/` |
| Reusable domain actions | `src/actions/` (group by domain) |
| Container services and API clients | `src/services/` |
| Models, factories, policies | `src/models/` (one model per file) |
| Jobs and workflows | `src/jobs/`, `src/workflows/` |
| Events and listeners | `src/events/`, `src/listeners/` |
| Mail and notifications | `src/mail/`, `src/notifications/` |
| Reusable validation rules | `src/rules/` |
| Small pure functions | `src/support/` or `src/helpers/` (one function per file, grouped by concern) |
| Provider wiring | `src/provider.rs` |
| Migrations, views, assets | `database/migrations/`, `resources/views/`, `public/` |
| Tests | `tests/` (`tests/common/`, `tests/database/migrations/`, feature tests) |

Rules:

- Promote the sample file to a directory at the second file of that responsibility: `src/http.rs`
  becomes `src/http/handlers/` plus `src/http/middleware/`; do not append unrelated handlers to one
  growing file.
- One implementation per file: one model per file in `src/models/` (an enum that types a model column
  stays in that model's file; an input DTO or value object lives in `src/support/`), one command per
  file in `src/console/`, one pure function per file in `src/support/`. A promoted directory that
  still holds one file with several models has not been split.
- One responsibility per directory; group by domain inside a layer once a second domain exists.
- Do not create `src/common/`, `src/misc/`, or `src/utils/`. Catch-all `helpers` modules that mix
  unrelated functions are forbidden; `support/`/`helpers/` hold one small pure function per file,
  plus the input and value types the package accepts.
- Declare every new module in `src/lib.rs` and its parent `mod.rs`; an undeclared module is not
  compiled and its attributes never run.
- Record the package layout in `docs/` once the package ships more than the sample domain.

## 4. Provider wiring

The provider registers each capability the package needs. After renaming, keep the wiring and replace
the sample domain:

```rust
app.views()
    .namespace("everything", laravel::embed!("resources/views"));

app.routing()
    .assets("everything", laravel::embed!("public"))
    .web(|route| {
        route.get("/everything", crate::http::greet);
        route.get("/everything/{name}", crate::http::greet_name);
    });
```

Command discovery uses the crate name:

```rust
#[command("everything:greet")]
pub async fn greet(
    #[arg(long)]
    name: Option<String>,
    greeting: Inject<Greeting>,
    console: &mut Console,
) -> laravel::Result<()> {
    let message = greeting.for_name(name.as_deref())?;

    console.line(message.as_str());

    Ok(())
}
```

The provider calls `app.discover(env!("CARGO_CRATE_NAME"))`; the initialization script rewrites the
crate name and command prefix together.

## 5. Configuration and services

```rust
#[derive(Clone, Debug, Section)]
pub struct EverythingConfig {
    #[env("EVERYTHING_GREETING", default = "Hello from everything")]
    pub greeting: String,
}

#[singleton]
async fn greeting(config: Section<EverythingConfig>) -> laravel::Result<Greeting> {
    Ok(Greeting::new(config.greeting.clone()))
}
```

- Use a package-specific prefix; never a generic name such as `GREETING`.
- Override config in tests with `common::configure().with_envs(...)`, not by touching the shell.
- Resolve services with `Inject<T>`.
- Use `#[bind]` when every resolution must build a fresh value.

## 6. Application integration

```toml
[dependencies]
everything-laravel = "0.2"
```

```rust
use laravel::Application;

Application::configure()
    .with_providers(|providers| {
        providers.add(everything_laravel::EverythingServiceProvider);
    })
```

The package does not select a database driver. The application enables `database-postgres`,
`database-sqlite`, or `database-mysql` on its own `laravel-rust` dependency.

For local development, use a path dependency from the playground or a temporary patch:

```toml
[patch.crates-io]
everything-laravel = { path = "../everything-laravel-rust" }
```

Do not commit the patch unless the application intentionally tracks the local checkout.

### 6.1 Consumer integration surface

When the package owns a record that another package will reference, ship the consumer integration
surface from `03-architecture.md` section 5.3:

- typed identifiers for every reference (`ContactId`, `OutletId`, and so on);
- exported table, key, and reference-column names;
- a `Has*` trait the consumer implements on its own model;
- service lookups that accept the trait;
- an optional migration fragment for the indexed reference column;
- after-commit events and batch read helpers for reports.

The package still MUST NOT name a consumer. Do not add a consumer type, a consumer package name, or a
reverse dependency to the package to make integration easier.

## 7. Test matrix

```sh
just test            # SQLite in memory + doctests
just test-pg         # PostgreSQL 18 on 127.0.0.1:5433
just test-mysql      # MySQL 8.4 on 127.0.0.1:3307
just test-playground # playground smoke tests
just test-template   # copy, init, build, and test the copy
just lint            # fmt --check + clippy -D warnings
just docs            # rustdoc with warnings denied
just publish-dry-run # cargo publish --dry-run
just ci              # lint + test + playground + docs + dry run
just ci-full         # ci + PostgreSQL + MySQL + template initialization
```

- SQLite is the default and needs no Docker.
- PostgreSQL and MySQL use `TEST_DATABASE_URL` and the matching Cargo feature.
- `refresh_database` gives each test an isolated database copy; the database users need permission to
  create databases.
- The template test proves the initialization script produces a crate that still builds and passes
  after renaming.
- The playground is a real application for migrations, routes, middleware, policies, and HTTP checks.

## 8. Release path

Choose one before the first release.

**Template-only**

- Add `publish = false` to `[package]`.
- Remove or disable the publish job; keep the release workflow if you want GitHub releases.
- Remove crates.io install text from the docs and README.

**Published crate**

- Bump `version` and add a `CHANGELOG.md` entry.
- Raise the `laravel-rust` floor only after testing against the new release.
- Run the full checks, then `cargo package -p <crate> --list`.
- Stop and get explicit manual confirmation from the operator for this exact version before tagging
  or publishing.
- Tag `vX.Y.Z`; the workflow verifies the tag against `Cargo.toml`.
- Publishing to crates.io requires the `CARGO_REGISTRY_TOKEN` secret and `PUBLISH_CRATE=true`; the
  agent does not set `PUBLISH_CRATE=true` or enable the publish job without the operator's
  confirmation for this version.

The archive must include `src/`, `database/migrations/`, `resources/views/`, `public/`, `docs/`,
`README.md`, LICENSE.md, `CHANGELOG.md`, and `build.rs`. It must exclude `target/`, `.env`, and
`playground/`.

## 9. Footguns

- Running the initialization script in the template checkout.
- Adding a database driver to the package's default dependency set.
- Committing `playground/.env` or a temporary crate patch.
- Skipping `just test-template` after a rename.
- Tagging without a passing dry run.
- Publishing or tagging for publish before the operator confirms the exact version.
- Assuming the template's `laravel-rust` version matches the newest docs.
- Moving a domain task into the package that "connects everything" instead of the package that owns
  the state it mutates (`03-architecture.md` section 5.2).

## 10. Checklist

- [ ] Package stem accepted by the operator and recorded in `package-names.md`.
- [ ] Template copied; the initialization script run with the right names.
- [ ] Crate, repository, and self-reference derive from the accepted stem.
- [ ] Manifest reviewed (`description`, `repository`, `keywords`, `include`, `publish`).
- [ ] Sample domain replaced.
- [ ] Provider registrations updated.
- [ ] Tests pass on SQLite.
- [ ] PostgreSQL, MySQL, playground, and template tests run when available.
- [ ] Release path chosen and documented.
- [ ] `just test-template` passes after any name or provider change.
- [ ] Package files follow the taxonomy in section 3; no flat-file dumping in `src/`.
- [ ] If the package owns a record referenced by another package, its typed IDs, reference trait,
      column convention, lookups, and events are exported and tested.
- [ ] The package source names no consumer and re-exports no consumer type.
