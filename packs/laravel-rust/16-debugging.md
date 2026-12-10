# 16 — Debugging

Scope: GLOBAL. A disciplined loop for failures, plus the failure classes most common in Laravel for
Rust projects.

## 1. Loop

1. **Reproduce.** Get a failing test, a request, or a command that fails consistently. Write the
   smallest reproduction you can keep.
2. **Isolate.** Narrow to the layer: route, middleware, handler, input, policy, model, database,
   queue, frontend, or build.
3. **Hypothesize.** State one cause and the evidence that would confirm it.
4. **Test the hypothesis.** Change one thing, or add one observation.
5. **Fix minimally.** Change the cause, not the symptom.
6. **Verify.** Re-run the reproduction and the applicable gates.
7. **Record.** Add the regression test and note the cause in the report.

Do not "fix" a failure by disabling a check, skipping a test, widening a type, or catching and
ignoring the error.

## 2. First checks

| Symptom | Check first |
| --- | --- |
| Handler, job, listener, or command never runs | Is the module declared in `lib.rs` or `mod.rs`? |
| Route returns 404 | Is the route registered in the right route file and middleware group? |
| Feature missing at build time | Is the Cargo feature enabled for the installed driver or integration? |
| Migration does not run | Is the file under `database/migrations/` and compiled via `build.rs`? |
| Database behaves differently in CI | Which `TEST_DATABASE_URL` and feature is the test using? |
| Test sees another test's data | Is `refresh_database()` enabled in the test setup? |
| Job did not run in a test | Is the queue faked, or is the test asserting against the sync connection? |
| Workflow behaves differently on replay | Is a side effect or non-deterministic read outside a step? |
| Frontend change not visible | Is the dev server running, or did the manifest build run? |
| Inertia page blank | Does the page name match the component path, and is the middleware active? |
| Auth page link 404 | Is the auth page attribute declared for the route the app uses? |
| Props leak a secret | Is the field skipped during serialization? |

## 3. Docs before guesses

If a framework API behaves unexpectedly:

1. Run the docs-path script.
2. Read the guide for the installed version.
3. Compare the guide's signature and behavior with the call site.
4. Only then change the code.

A bug caused by using an API from another version is a docs problem, not a reason to work around the
framework.

## 4. Database-specific debugging

- Reproduce on the same driver that fails. SQLite passing does not prove PostgreSQL or MySQL.
- Check transaction boundaries and implicit DDL commits on MySQL.
- Check the actual SQL and bind order for raw queries.
- Check whether the migration is transactional and whether the statement allows it.
- For data bugs, query the row directly and compare it with the expected state.

## 5. Async and queue debugging

- Check whether the job is dispatched, queued, and handled.
- Check retry count and backoff.
- Check idempotency: a retried job must not duplicate a side effect.
- Check that a workflow's step boundaries contain every non-deterministic operation.
- Check that scheduled callbacks call a target you can test directly.

## 6. Frontend debugging

- Check the browser console and the network response.
- Check the Inertia page name and the prop names against the Rust payload.
- Check SSR mismatch warnings.
- Check the Vite manifest and asset version.
- Check that validation errors are attached to the expected field.

## 7. Escalation

Stop and ask the operator when:

- the failure is in framework behavior and the docs do not explain it;
- the fix requires a breaking migration on production data;
- two sources conflict and evidence does not decide;
- the reproduction depends on credentials, external services, or data you do not have.

State what you tried, what you observed, and the smallest question that unblocks you.

## 8. Verification

- Reproduction exists and now passes.
- Regression test added.
- Applicable gates pass.
- Report names the cause, the fix, and any check not run.
