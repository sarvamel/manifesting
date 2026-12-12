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
| Move a task between packages | owning state and invariant, callers, transaction boundary, public API, plan or ADR, tests |
| Add or change a consumer integration API | owner trait and constants, consumer impls, reference columns, lookups, events, docs, tests |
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

### 4.1 Moving a task between packages

A task move is an architecture change, not a file move. Before moving a task:

1. Name the package that owns the state and invariants the task mutates. That package is the
   destination. The entry package is the destination only for tasks that span sibling domains or
   produce a cross-domain read model.
2. List every caller and every transaction boundary the task participates in.
3. Keep each step in its owner; move only the composition if composition is what changed.
4. Record the owning state, the rejected alternative, and the affected callers in the plan or ADR.

Never move a task upward to make the entry package "more complete": that separates the invariant from
its state (`03-architecture.md` section 5.2). A layer label (`domain`, `orchestration`) is not
evidence of ownership.

### 4.2 Changing a consumer integration API

An integration surface is public API, not an internal helper (`03-architecture.md` section 5.3).
Before changing it:

1. List every consumer that implements the trait or uses the constants, lookup, or migration fragment.
2. Change the owner first, then update every consumer in the same change or a coordinated release.
3. Treat a removed accessor, a renamed reference column, or a changed lookup signature as a breaking
   change; bump the version and write the migration note.
4. Add or update a contract test in one consumer that imports only the owner's public surface.
5. Never add the consumer's name to the owner to make the change easier; a consumer-implemented trait
   is the extension point.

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
- A task move names the owning state, and every step stays with its owner.
- An integration-surface change lists every consumer and updates the owner before the consumers.
- Risky operations have a backup path.
- Rollout-sensitive changes are ordered safely.
