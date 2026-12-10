# 08 — Git

Scope: GLOBAL. Git rules for the project that holds the new logo work.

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

- `feat(logo): add acme wordmark specification`
- `docs(logo): document dot color choice`
- `fix(svg): correct viewBox height`

## 4. What belongs in a commit

Include the specification, the SVG source, and the reference notes the task requires. Exclude
unrequested previews, generated screenshots, secrets, and build output.

## 5. Previews and assets

If you create preview artifacts, ask whether they should be committed, ignored, or removed. Do not
commit a preview unless the operator allows it. Do not commit non-ecosystem reference marks.

## 6. Destructive commands

Do not run destructive git commands. Archive the working state to `/tmp` first when an operation
could discard work, and record the backup path.

## 7. Verification

- Branch is not `main`.
- `git status` reviewed before commit.
- Commit message is concise and conventional.
- Preview and asset decisions are recorded.
