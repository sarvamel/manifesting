# 18 — Planning and Safe Change

Scope: GLOBAL. How to decompose work, measure blast radius, and refactor without breaking the
project.

## 1. Phase decomposition

Split a non-trivial task into phases that each leave the project building and tested:

1. schema and model;
2. backend behavior and routes;
3. authorization and validation;
4. frontend;
5. tests and edge probes;
6. cleanup.

Verify each phase before starting the next. Do not stack three unverified phases and debug them
together.

## 2. Change impact analysis

Before editing, list what depends on the thing you are changing.

| Change | Search and update |
| --- | --- |
| Rename a module or file | `mod` declarations, imports, route references, tests, docs, skills |
| Rename a model field or column | model, migration, factory, input `fills`, queries, props, tests |
| Change a route or route name | handlers, redirects, `route!` helpers, frontend links, tests |
| Change a policy ability | policy block, authorize calls, input authorize hooks, tests |
| Change a provider registration | provider, application bootstrap, playground, package tests |
| Change a config key or env prefix | config struct, `.env.example`, deployment docs, tests |
| Rename a package identity | `Cargo.toml`, provider, config, command, env prefix, routes, views, assets, docs, CI |
| Update a vendored skill | provenance table, pack module that references it |

A rename is not complete until every reference is updated in the same change.

## 3. Search discipline

- Search the whole repository, not only `src/`.
- Include tests, migrations, templates, frontend files, CI, docs, and skills.
- Search old and new names; a partial rename often leaves one spelling behind.
- Check generated or embedded assets that reference a namespace.

## 4. Safe refactors

- Refactor without changing behavior in one commit; change behavior in another.
- Keep a test green through the refactor, or add the missing test first.
- Prefer a series of small mechanical changes over one large rewrite.
- Do not combine a rename with a logic change.
- When a refactor touches persistence, run the migration tests on every supported driver.

## 5. Backups before risky operations

Before an operation that can discard work (`git stash`, `git reset --hard`, `git clean`, a
checkout that overwrites files, or a large refactor):

```sh
tar -czf /tmp/<project>-backup-$(date +%s).tar.gz <relevant paths>
```

Record the backup path in the task report. A backup is not a substitute for committing on a working
branch.

## 6. Test-to-break

For a critical invariant, add a test that fails if the invariant is violated, then make it pass. This
is especially useful for authorization, idempotency, and migration safety.

## 7. Rollout-sensitive changes

- Additive schema first, code second, cleanup last.
- Backfill in a separate, resumable step.
- Keep the old path readable until the new path is verified when both must coexist.
- Report behavioral or default changes that deployment environments must review.

## 8. Verification

- Each phase builds and passes its gates.
- Every reference to a renamed artifact is updated.
- Refactor and behavior change are separate commits.
- Risky operations have a backup path.
- Rollout-sensitive changes are ordered safely.
