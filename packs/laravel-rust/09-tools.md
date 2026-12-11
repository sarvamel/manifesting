# 09 — Tools

Scope: UNIVERSAL. The commands and tools a Laravel for Rust project uses, and how to verify they
exist before relying on them.

## 1. Toolchain

| Tool | Purpose | Notes |
| --- | --- | --- |
| `cargo` | Build, test, lint, docs, package | MSRV 1.99 for the skeleton and template |
| `rustc` | Compiler; used by the docs-path script to detect the host target | Must be on `PATH` |
| `laravel` CLI | Application commands (`migrate`, `route:list`, `list`) | Use `cargo run -- <command>` when the CLI is not installed |
| `node` / `npm` | Frontend toolchain and the docs-path script | Read `package.json` before choosing a runner |
| `just` | Task recipes in the package template | Recipes are listed in the template's justfile |
| Docker | PostgreSQL, MySQL, Redis, and the playground database | Ports 5433, 3307, 6380 in the template |

Do not assume a tool exists. Check `Cargo.toml`, `package.json`, the justfile, and the CI workflow
before using a command that the project may not have.

## 2. Rust commands

```sh
cargo fmt --all -- --check
cargo clippy --all-targets -- -D warnings
cargo test
cargo test posts            # filter by name
cargo doc --no-deps         # docs build
cargo pkgid laravel-rust    # resolved framework version
cargo info laravel-rust     # published versions
```

For the upstream skeleton's lint command, `cargo clippy --all-targets` is the documented form; the
template uses `-D warnings`. Use the project's CI form when available.

## 3. Application commands

```sh
laravel migrate
laravel migrate:fresh      # local development only
laravel route:list
laravel list
laravel make:migration create_posts_table
cargo run -- <command>     # fallback when the CLI is not installed
```

Do not run `migrate:fresh` against a database that holds data you need.

## 4. Docs discovery

The framework bundles Markdown docs for the exact installed version. Locate them with the vendored
script:

```sh
node .agents/skills/writing-laravel-rust-apps/scripts/docs-path.mjs
```

The script runs `cargo metadata` for the current host target and prints the `laravel-rust` docs
directory. If the skills are installed elsewhere, use that path. If the command fails, check
`rustc -vV`, `cargo metadata`, and whether `laravel-rust` is a dependency of the current package.

## 5. Frontend commands

```sh
npm run types:check   # tsc --noEmit
npm run check         # Vite Plus lint/format check
npm run check:fix     # apply safe fixes
npm run build         # production build
npm run build:ssr     # production client + SSR build
npm run dev           # development server
```

Use the package manager the repository locks (npm, pnpm, or bun) and do not introduce a second
lockfile.

## 6. Package recipe commands

```sh
just test
just test-pg
just test-mysql
just test-playground
just test-template
just lint
just fmt
just docs
just package
just publish-dry-run
just ci
just ci-full
just db-up
just db-down
```

`just ci-full` needs Docker for PostgreSQL, MySQL, and the template test.

`just publish-dry-run` builds and checks the package without publishing. It is not authorization to
publish; an actual registry publish needs the operator's manual confirmation for the exact crate and
version (`21-state-delivery-environment.md` section 6).

## 7. Version control

```sh
git status
git diff
git log --oneline -10
git checkout -b <type>/<description>
```

Never use `git reset --hard`, `git clean`, or a checkout that overwrites work without backing up the
working state first (archive the relevant files to `/tmp` and record the path).

## 8. Evidence and version checks

- `cargo pkgid laravel-rust` before reading docs or upgrading.
- `cargo tree -e features -i laravel-rust` when a feature flag is in doubt.
- `node --version`, `cargo --version`, `rustc --version` when a toolchain requirement fails.
- Do not claim a command works because a different version documented it.

## 9. Verification

- Every command used exists in the project.
- Docs were located for the installed version, not assumed.
- Database commands targeted the right environment.
- Version-control operations preserved working state.
