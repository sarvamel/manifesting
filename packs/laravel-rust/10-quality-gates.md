# 10 — Quality Gates

Scope: GLOBAL. What must pass before work is called complete, and how to report it honestly.

## 1. Spec gate

- `MASTER_BUILD_SPECIFICATION.md` exists and matches the work, or the task is not greenfield.
- If the spec is missing for a greenfield project, stop before implementation.
- If the task changes the spec, update the file in the same change.

## 2. Baseline gates for any change

```sh
cargo fmt --all -- --check
cargo clippy --all-targets -- -D warnings
cargo test
```

A change is not complete when any of these fail. Fix the cause; do not weaken the lint, skip the
test, or silence a warning with `allow`, `expect`, or a compiler flag. Warning suppression is a
fatal error (`01-governance.md` invariant 14).

## 3. Frontend gates

When the change touches `resources/js/`, `resources/css/`, `resources/views/`, or the Vite config:

```sh
npm run types:check
npm run check
npm run build
```

Add `npm run build:ssr` when SSR is enabled.

## 4. Database gates

When the change adds or alters a migration, model, query, or factory:

- run `cargo test` against the default SQLite target;
- run the project's PostgreSQL and MySQL suites when the change can behave differently per driver;
- verify the migration on a fresh database;
- verify existing data survives when the change is not additive.

## 5. Package gates

For a package created from the everything template, verify the identity before the matrix:

- the stem matches `^[a-z]+$`, holds exactly two concatenated words that read as a fruit, tree,
  flower, food, or drink name, passes the naturalness screen, and was not `active` or `retired` in
  `12-project-specific/package-names.md` before acceptance;
- the crate, repository, and self-reference derive from the same accepted stem;
- the accepted stem is recorded in the registry.

Then run:

```sh
just test
just test-pg
just test-mysql
just test-playground
just test-template
just lint
just docs
just publish-dry-run
```

Run `just ci` for the pull-request set and `just ci-full` when Docker is available. `just
test-template` is mandatory after changing names, provider wiring, or the initialization script.

A dry run is not publish authorization. Publishing to a registry is a separate step that requires
explicit manual confirmation from the operator for the exact crate and version; see
`21-state-delivery-environment.md` section 6.

## 6. Upgrade gates

After a framework upgrade:

```sh
cargo fmt
cargo clippy --all-targets
cargo test
cargo run -- route:list
```

Also read the new version's upgrade guide and apply every applicable section. Report behavioral or
default changes that deployment environments must review.

## 7. Re-grounding gate

This pack is class 2. When the consumer project has real code:

- confirm each pack rule against the project's implementation and tests;
- update or drop a rule the project disproves;
- record the re-grounding in the decision log;
- move confirmed project-specific rules into `12-project-specific/`.

Do not leave a docs-derived rule marked CONFIRMED after the project contradicts it.

## 8. Senior self-review

Read the diff as a reviewer, not as the author:

- scope: only the requested change;
- architecture: handlers thin, actions reusable, no speculative abstraction;
- naming: matches siblings and the naming module;
- tests: behavior and boundaries, not framework internals;
- security: explicit authorization, validation, mass assignment, secret handling;
- data: forward-only migration, safe transaction, driver differences;
- docs: public behavior change documented;
- vendor: no vendored skill edited without a provenance update.

## 9. Honesty about verification

The report MUST state:

- commands run and their result;
- checks not run and why (missing Docker, no database, no frontend tooling);
- any failing check that predates the task;
- any assumption or decision logged.

Do not say "all tests pass" when only a subset ran.

## 10. Final checklist

- [ ] Spec read and updated if needed.
- [ ] Version-matched docs read for every framework API used.
- [ ] Applicable gates pass.
- [ ] Registry publish confirmed by the operator for the exact crate and version (when publishing).
- [ ] Boundary tests exist.
- [ ] Diff reviewed.
- [ ] Report names what was not run.
- [ ] No direct work on `main`.
