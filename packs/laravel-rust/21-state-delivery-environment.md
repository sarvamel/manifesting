# 21 — State, Delivery, and Environment

Scope: UNIVERSAL. Version pinning, reproducible environments, CI parity, upgrades, and releases.

## 1. Version pinning

- Commit `Cargo.lock` for applications and for the package workspace. Reproducible resolution is part
  of delivery.
- Read `Cargo.toml` before using an optional capability. Database drivers and integrations are Cargo
  features on `laravel-rust`.
- Keep `[lib] name = "app"` in application manifests so tests import `app::*`.
- Do not raise the `laravel-rust` floor or MSRV without testing the project against the new version.
- Record the framework version in the task report when behavior depends on it.

## 2. Environment configuration

- Read environment values through typed configuration in `src/config/`.
- Use a project-specific prefix and provide defaults.
- Commit `.env.example` with placeholder values; never commit `.env`.
- Keep deployment-only values documented where the project already documents configuration.
- Do not let a package read another package's variables.

## 3. Reproducible test environments

- Default package tests to SQLite in memory; no Docker required.
- Use `TEST_DATABASE_URL` for PostgreSQL and MySQL.
- The template exposes PostgreSQL on 5433, MySQL on 3307, and Redis on 6380 to avoid collisions.
- The PostgreSQL and MySQL users need permission to create databases for isolated test copies.
- Do not point a test at a shared or production database.
- Run the same suite the CI runs before pushing.

## 4. CI parity

The pull-request set for a package template:

```sh
cargo fmt --all -- --check
cargo clippy --workspace --all-targets -- -D warnings
cargo test -p <crate> --all-targets --features sqlite
cargo test -p <crate> --doc --features sqlite
cargo test -p playground
RUSTDOCFLAGS="-D warnings" cargo doc --no-deps -p <crate> --features sqlite
cargo publish -p <crate> --dry-run --features sqlite
```

Plus `just test-template`; plus PostgreSQL and MySQL jobs when Docker is available. A local result
that differs from CI is not a pass.

## 5. Upgrade discipline

Follow the `upgrading-laravel-rust` skill:

1. Record the current resolved version.
2. Update the requirement and lockfile; detect a local patch.
3. Read the new version's upgrade guide after the bump.
4. Apply sections oldest to newest, searching for each changed API.
5. Update skills or examples that reference changed APIs.
6. Run format, clippy, tests, and a CLI smoke check.
7. Report behavioral and default changes for deployment review.

## 6. Release discipline

> [!CRITICAL]
> **REGISTRY PUBLISH IS MANUAL AND IRREVERSIBLE.** Publishing to crates.io or any other package
> registry MUST be confirmed manually by the operator for the exact crate and version. An agent
> MUST NOT run `cargo publish`, set `PUBLISH_CRATE=true`, push a release tag that triggers a
> publish workflow, or merge a publish PR without that confirmation. A passing dry run is a gate,
> never authorization. When confirmation is missing, STOP and ask; confirmation for one version
> does not authorize the next. Detail: `11-forbidden-behavior.md` section 9.

- Choose template-only or published-crate before the first release.
- Raise the framework floor only after testing against the new release.
- Run the dry run before tagging. A crates.io version cannot be replaced.
- Inspect `cargo package --list` against the include list.
- Keep `CHANGELOG.md`, the manifest version, and the tag in sync.
- Publish only after the operator confirms the exact crate and version, then check the registry
  page and docs build.

## 7. State transitions

For records with a lifecycle:

- Define the allowed transitions explicitly.
- Guard every transition on the current state.
- Reject an invalid transition with a clear error.
- Make repeated transitions idempotent where the domain allows it.
- Test each transition and at least one invalid transition.

## 8. Delivery

- Build frontend assets before serving a production build.
- Run migrations before the new code depends on them; use the additive-first order from
  `18-planning-and-safe-change.md`.
- Run queue workers and the scheduler where the application relies on them.
- Confirm the environment has the database driver feature the code expects.
- Report any operational step the change requires.

## 9. Dependency hygiene

- Inspect the tree before blaming a dependency: `cargo tree -e features -i laravel-rust`.
- Update one dependency at a time and run the gates.
- Do not add a second lockfile or package manager.
- Do not add a dependency for something the framework or standard library already provides.
- Review an upgrade's default changes before merging.

## 10. Re-grounding

This pack is class 2. When real project code exists, confirm the pack's rules against it, update or
drop what the project disproves, and move stable project-specific decisions into
`12-project-specific/`. Record the re-grounding in the decision log.

## 11. Verification

- Lockfile committed; versions and features known.
- Environment values flow through config.
- The test suite matches the CI commands.
- Upgrade and release steps followed in order.
- Registry publish confirmed by the operator for the exact crate and version before any publish
  step.
- Lifecycle transitions are guarded and tested.
- Delivery steps are reported.
