# 08 — Git

Scope: GLOBAL. Git rules for the target repository.

## 1. Initialize before editing

If the operator asks you to start versioning a project that is not a git repository, run `git init`
as the first step, before any edit or commit. Then create a working branch.

## 2. Never work on `main`

`main` is protected. DILARANG bekerja, commit, push, atau merge langsung di branch `main`; changes
reach `main` only through a pull request that the operator reviews and merges.

Flow:

```sh
git checkout main
git pull origin main
git checkout -b <type>/<short-description>
```

Allowed types: `feat`, `fix`, `docs`, `chore`, `refactor`, `test`, `style`.

Do not push to `main`, force-push a shared branch, or merge your own pull request.

## 3. Commits

Commit messages MUST be ringkas (concise) and follow Conventional Commits:

```text
<type>(<scope>): <summary>
```

- Imperative mood, lowercase summary, no trailing period.
- One logical change per commit.

Examples:

- `docs(brand): add logo and typography brief`
- `feat(preview): add wordmark preview page`

## 4. What belongs in a commit

Include the brief and any asset the operator asked you to add. Exclude secrets, private repository
data the operator did not clear for storage, generated output, and unrequested previews.

## 5. Previews

If you create preview artifacts inside the target repository, ask whether they should be committed,
ignored, or removed before finishing. Do not commit or push a preview unless the operator allows it.

## 6. Destructive commands

Do not run destructive git commands in the target repository. Archive the working state to `/tmp`
first when an operation could discard work, and record the backup path.

## 7. Verification

- Branch is not `main`.
- `git status` reviewed; no secret or unrequested file staged.
- Commit message is concise and conventional.
- Preview decision is recorded.
