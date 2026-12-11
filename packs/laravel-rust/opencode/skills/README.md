# Laravel Rust Agent Skills

Nine skills that route an agent to the version-matched Laravel for Rust documentation and to the
conventions used by the `laravel/rust` skeleton and the `everything-laravel-rust` package template.

Eight skills are vendored verbatim from `laravel/rust` (MIT). One skill is authored here for package
creation. See `PROVENANCE.md` for commits, date, and license.

## Skills

| ID | Use when |
| --- | --- |
| `writing-laravel-rust-apps` | Any backend work: routes, handlers, actions, models, migrations, validation, jobs, mail, events, scheduling. Also locates the installed framework docs. |
| `database-and-models` | Models, typed queries, relationships, migrations, schema builder, factories. |
| `validation-and-input` | Typed request bodies (`Valid<T>`), query structs (`Query<T>`), authorization hooks, custom rules. |
| `auth-and-authorization` | Login, registration, guards, auth pages, `#[policy]` structs, permission checks. |
| `queues-and-workflows` | Jobs, durable workflows, events, listeners, scheduled tasks. |
| `testing-laravel-rust-apps` | HTTP feature tests, database/factory setup, subsystem fakes, direct job and schedule tests. |
| `inertia-frontend` | Inertia v3 + React + TypeScript pages, forms, shared props, Vite assets. |
| `upgrading-laravel-rust` | Bumping `laravel-rust` and applying the bundled upgrade guide. |
| `creating-laravel-rust-packages` | Creating or maintaining a package from the `everything-laravel-rust` template. |

## Install in a consumer project

The vendored skills hard-code `.agents/skills/...` paths (for example the docs-path script), so
install them at that path. OpenCode discovers `.agents/skills` as a project compatibility source;
no config file change is needed.

```sh
mkdir -p .agents/skills
cp -r <pack>/opencode/skills/* .agents/skills/
rm .agents/skills/README.md .agents/skills/PROVENANCE.md
```

`<pack>` is the folder you copied from this repository, for example
`/tmp/manifesting/packs/laravel-rust`.

If you install to `.opencode/skills/` instead, rewrite the `docs-path.mjs` command in the copied
skills from `.agents/skills/...` to `.opencode/skills/...`; otherwise the docs-discovery command
fails.

## Use with the everything template

Start the package from the template, then load `creating-laravel-rust-packages`:

```sh
cp -r everything-laravel-rust nanasmuda-laravel-rust
cd nanasmuda-laravel-rust
scripts/init-package.sh nanasmuda-laravel nanasmuda
```

A package stem is two concatenated words that read as a fruit, tree, flower, food, or drink name;
it must also pass the naturalness screen (absurd in combination, natural in grammar). Check
`05-naming.md` section 5.1 and `12-project-specific/package-names.md` before proposing a name.

The template pins `laravel-rust` 0.1.6. The skeleton skills in this folder were captured against
`laravel-rust` 0.3. Before applying an API from a skill to the template, run the docs-path script
and read the guide for the version actually installed:

```sh
node .agents/skills/writing-laravel-rust-apps/scripts/docs-path.mjs
```
