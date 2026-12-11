# 08 — Git

Scope: GLOBAL. Branching, commits, PR flow, and repository initialization.

## 1. Initialize before working

If the project is not yet a git repository, run `git init` as the first step, before any edit,
branch, or commit. Then create the working branch.

## 2. Never work on `main`

`main` is protected. It is **DILARANG** (forbidden) untuk bekerja, commit, push, atau merge langsung
di branch `main`. All changes reach `main` only through a pull request that the operator reviews and
merges.

Flow:

```sh
git checkout main
git pull origin main
git checkout -b <type>/<short-description>
```

Allowed types: `feat`, `fix`, `docs`, `chore`, `refactor`, `test`, `style`.

Examples:

- `feat/posts-publishing`
- `fix/queue-retry-idempotency`
- `docs/upgrade-notes`
- `refactor/handler-subresources`

Do not push to `main`, force-push a shared branch, or merge your own PR without operator approval.
If the repository uses a different protected branch name, apply the same rule to that branch.

## 3. Commit messages

Commit messages MUST be ringkas (concise), clear, and follow Conventional Commits:

```text
<type>(<scope>): <summary>
```

- Summary in the imperative mood, lowercase, no trailing period.
- One logical change per commit.
- Use the body only to explain *why* when the summary is not enough.
- Reference a migration or breaking change in the body when relevant.

Examples:

- `feat(posts): add publish and unpublish endpoints`
- `fix(auth): skip remember token during serialization`
- `test(packages): cover template initialization`
- `chore(deps): bump laravel-rust to 0.3`

## 4. What belongs in a commit

Include:

- source, tests, migrations, and configuration changes required by the task;
- updated docs when a public behavior changes;
- the module declaration for any new file.

Exclude:

- `.env`, credentials, tokens, or generated secrets;
- `target/`, build artifacts, `node_modules/`, Vite output;
- `playground/.env` or a temporary `[patch.crates-io]` block;
- unrelated formatting or refactors (split them into their own commit);
- vendored skill edits without a provenance update.

## 5. Migrations and commit order

- Commit the migration before or together with the model change that needs it, in one logical change.
- Never rewrite a migration that has been merged or deployed; add a new forward migration.
- Keep a schema change and its backfill separate when the backfill is heavy or needs a job.
- Do not reorder or squash commits that other branches depend on after review has started.

## 6. Review and merge

- Open a PR with: what changed, why, how it was verified, and what was not run.
- Keep the PR scoped; move drive-by fixes to another branch.
- Rebase or merge from the base branch according to the repository policy; never force-push after
  review without warning the reviewer.
- The operator merges. The agent does not merge to `main`.

## 7. Tags and releases

- Package releases follow `12-project-specific/everything-laravel-rust.md` and the template's
  release guide.
- Tag a version only after the dry run passes; a crates.io version cannot be replaced.
- Publishing to a registry is a separate, operator-gated step. Do not run `cargo publish`, set
  `PUBLISH_CRATE=true`, or push a tag that starts a publish workflow until the operator confirms
  that exact crate and version. Detail: `21-state-delivery-environment.md` section 6.
- Keep `CHANGELOG.md`, `Cargo.toml`, and the tag in sync.

## 8. Verification

- `git status` reviewed before commit; no secret or generated file staged.
- Branch is not `main`.
- Commit message follows the format and is concise.
- PR description names the verification performed.
