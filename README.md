<p align="center">
  <img src="assets/logo.svg" alt="manifesting" width="520">
</p>

# manifesting

Authoring repository for OpenCode instruction sets ("packs"). Each pack is a self-contained
constitution plus modules, and optionally agent skills, that a consumer project copies into its own
repository. This repository does not ship a CLI; adoption is a manual file copy.

## Packs

| Pack | Purpose |
| --- | --- |
| [`packs/laravel-php`](packs/laravel-php) | Laravel 12 + Inertia/Vue 3 + TypeScript project set; the exemplar for the full module bar. |
| [`packs/vanilla-php`](packs/vanilla-php) | PHP without a framework, derived from the same project evidence. |
| [`packs/laravel-rust`](packs/laravel-rust) | Laravel for Rust applications and the `everything-laravel-rust` package template, with nine agent skills. |
| [`packs/manifesting-logo`](packs/manifesting-logo) | Logo, wordmark, and typography guidance from repository evidence. |
| [`packs/manifesting-logo-from-repo`](packs/manifesting-logo-from-repo) | Repository-derived logo specification aimed at ecosystem consistency. |
| [`packs/manifesting-my-logo`](packs/manifesting-my-logo) | New logo generation that follows the ecosystem visual DNA. |

## Using a pack

Copy the pack's constitution to `AGENTS.md` and its modules to `ai-instructions/` in the consumer
project. The pack README gives the exact commands and any skill installation step. OpenCode reads
`AGENTS.md` as the main instruction file and the copied modules as references.

Do not commit adoption artifacts (`AGENTS.md` copies and `ai-instructions/`) to this repository.
They belong to the consumer project.

## Repository layout

| Path | Contents |
| --- | --- |
| `AGENTS.md` | Self-instructions for work in this repository. |
| `ARCHITECT-GUIDE.md` | Authoring playbook and output classes. |
| `VISION.md` | Two-layer vision: artifacts and the factory that tests them. |
| `packs/` | Instruction sets, one folder per framework or purpose. |
| `scripts/` | `scripts/health-check.sh`, `scripts/antislop-check.sh`, `scripts/install-hooks.sh`. |
| `.opencode/` | Self-hosting agent, team-authoring skill, and anti-slop skills. |
| `.github/workflows/` | Markdown lint, Shellcheck, instruction integrity, shell syntax. |

## Quality gates

```sh
bash scripts/health-check.sh
npx --yes markdownlint-cli2@0.23.2 --config .markdownlint-cli2.yaml '**/*.md'
shellcheck --severity=warning scripts/*.sh .githooks/pre-commit
```

A pack change is complete only when the applicable gates pass locally, matching CI.

## License

MIT. See `LICENSE`.
