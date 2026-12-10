# Skill Provenance

## Upstream skills (8)

| Field | Value |
| --- | --- |
| Source repository | https://github.com/laravel/rust |
| Branch | `0.x` |
| Commit | `fbfe5334914f8dcb3808d6ca4233a80dc5bbc2a2` |
| Commit date | 2026-12-08 |
| Retrieved | 2026-12-10 |
| License | MIT, Copyright (c) Laravel Holdings Inc. (see `LICENSE` beside this file) |
| Crate under test | `laravel-rust` 0.3 (upstream skeleton `Cargo.toml`) |

Copied **verbatim** from `.agents/skills/<id>/SKILL.md` (plus the one supporting script
`writing-laravel-rust-apps/scripts/docs-path.mjs`). No wording, rule, or path inside the upstream
skills was changed.

Files copied:

- `auth-and-authorization/SKILL.md`
- `database-and-models/SKILL.md`
- `inertia-frontend/SKILL.md`
- `queues-and-workflows/SKILL.md`
- `testing-laravel-rust-apps/SKILL.md`
- `upgrading-laravel-rust/SKILL.md`
- `validation-and-input/SKILL.md`
- `writing-laravel-rust-apps/SKILL.md`
- `writing-laravel-rust-apps/scripts/docs-path.mjs`

Upstream updates: re-copy from the same paths at the branch or tag matching the consumer's
installed `laravel-rust` version, then update this table. Do not hand-edit vendored text; if a rule
must differ, record the deviation in the pack's `12-project-specific/` module and keep the vendored
skill unchanged.

## Pack-authored skill (1)

`creating-laravel-rust-packages/SKILL.md` is authored in this repository, not copied from upstream.
It is grounded in the `everything-laravel-rust` package template:

| Field | Value |
| --- | --- |
| Source repository | https://github.com/sarvamel/everything-laravel-rust |
| Commit | `39654e51683023eb034df89f88dac457e4de4841` |
| Release | `everything-laravel` 0.1.1 |
| Retrieved | 2026-12-10 |
| Pinned framework | `laravel-rust` 0.1.6 (the template's `Cargo.toml`) |

The template pins an older `laravel-rust` than the upstream skeleton skills assume. The package
skill therefore tells the agent to read the version-matched bundled docs before using an API.
