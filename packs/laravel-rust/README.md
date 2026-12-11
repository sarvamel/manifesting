# Pack: laravel-rust

Instruction set and agent skills for projects built with **Laravel for Rust** (`laravel-rust`),
including packages created from the `everything-laravel-rust` template.

The pack routes an agent to the documentation bundled with the installed crate, then applies the
conventions used by the official skeleton and the package template. It does not replace the
framework docs; it tells the agent which docs to read and how to keep the project consistent.

## Evidence and versions

| Source | Reference | Retrieved |
| --- | --- | --- |
| Skeleton repository | https://github.com/laravel/rust, branch `0.x`, commit `fbfe5334914f8dcb3808d6ca4233a80dc5bbc2a2` | 2026-12-10 |
| Skeleton crate | `laravel-rust-skeleton` 0.1.0, lib name `app`, `laravel-rust` 0.3, edition 2024, MSRV 1.99 | 2026-12-10 |
| Official docs index | https://laravel.com/rust/docs (linked from the upstream README) | 2026-12-10 |
| Package template | https://github.com/sarvamel/everything-laravel-rust, commit `39654e51683023eb034df89f88dac457e4de4841`, `everything-laravel` 0.1.1, `laravel-rust` 0.1.6 | 2026-12-10 |

The skeleton and the package template pin different framework versions. Rules derived from the
skeleton are CONFIRMED for the skeleton only. Documentation-derived rules are WEAK until a consumer
project confirms them. Real project code wins over this pack.

## What the pack covers

- Application layout, resource-oriented handlers, action functions, services, jobs, and actions.
- Models, typed queries, relationships, forward-only migrations, and factories.
- Typed request input, validation, authorization policies, and authentication wiring.
- Inertia v3 with React, TypeScript, and Tailwind v4.
- Testing with HTTP feature tests, database isolation, and subsystem fakes.
- Package creation from the everything template: naming, provider wiring, test matrix, playground,
  and release checks.
- Git safety, quality gates, debugging, edge probes, and upgrade discipline.

## Layout

| Path | Content |
| --- | --- |
| `ai-instructions.md` | Constitution and entry point. |
| `01-*.md` … `21-*.md` | Instruction modules (01–11 and 13–21). |
| `12-project-specific/laravel-rust-skeleton.md` | Skeleton invariants. |
| `12-project-specific/everything-laravel-rust.md` | Package template workflow. |
| `12-project-specific/package-names.md` | Canonical ledger and naturalness screen for two-word package stems. |
| `12-project-specific/canonical-snippets.md` | Verbatim snippet bank with anchors. |
| `opencode/skills/` | Eight skills vendored from `laravel/rust` plus one package-creation skill authored here. |

## Adoption in a consumer project

This repository has no CLI. Copy the pack content manually. Example:

```sh
git clone --depth 1 https://github.com/sarvamel/manifesting.git /tmp/manifesting
mkdir -p ai-instructions .agents/skills

cp /tmp/manifesting/packs/laravel-rust/ai-instructions.md AGENTS.md
cp /tmp/manifesting/packs/laravel-rust/[0-9]*.md ai-instructions/
cp -r /tmp/manifesting/packs/laravel-rust/12-project-specific ai-instructions/
cp -r /tmp/manifesting/packs/laravel-rust/opencode/skills/. .agents/skills/
rm -f .agents/skills/README.md .agents/skills/PROVENANCE.md

rm -rf /tmp/manifesting
```

`.agents/skills/` is an OpenCode project compatibility source, so no config change is required. The
vendored skills hard-code `.agents/skills/...` paths for the docs-discovery script; installing them
elsewhere requires rewriting that command.

If the project already has `AGENTS.md`, merge the constitution instead of overwriting it. If it
already has `.agents/skills/`, check for ID collisions (`writing-laravel-rust-apps`,
`database-and-models`, and the rest) before copying.

## Creating packages with the everything template

The template is a working package plus its development environment:

```sh
cp -r everything-laravel-rust nanasmuda-laravel-rust
cd nanasmuda-laravel-rust
scripts/init-package.sh nanasmuda-laravel nanasmuda
```

Read `12-project-specific/everything-laravel-rust.md` and load the
`creating-laravel-rust-packages` skill before changing the provider or tests. A package stem is two
concatenated words that read as a fruit, tree, flower, food, or drink name, and it must pass the
naturalness screen (absurd in combination, natural in grammar; `kopisusu` passes, `durianterbang`
fails). Read `05-naming.md` section 5.1 and check `12-project-specific/package-names.md` before
proposing a name. The template test (`just test-template`) proves that renaming still builds; run it
after name changes.

## Limits

- The pack is class 2: most rules are grounded in the skeleton repository and its skills, not in the
  consumer project's code. Re-check every API against the installed crate's docs.
- The official docs site was not available to this authoring run; the docs-index anchor is the
  upstream README link. Version-matched bundled docs are the operational source.
- The pack does not cover deployment targets, cloud providers, or application-specific domain rules.
  Those belong in the consumer project's `MASTER_BUILD_SPECIFICATION.md` and `12-project-specific/`.

## Maintaining the vendored skills

Re-copy from `laravel/rust` at the branch or tag matching the consumer's `laravel-rust` version,
then update `opencode/skills/PROVENANCE.md`. Do not edit vendored text; record deliberate deviations
in a `12-project-specific/` module.
