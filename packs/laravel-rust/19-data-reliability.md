# 19 — Data Reliability

Scope: UNIVERSAL. Transactions, retries, workflows, migrations, backfills, and uploads.

## 1. Transactions

- Wrap multi-step writes that must be atomic in a transaction.
- Keep the transaction short. Do not hold it open across an HTTP call, a mail send, or a long job
  dispatch.
- Do not swallow a failed statement and continue inside the same transaction.
- Choose the isolation level deliberately when the default does not protect the invariant.
- Test the rollback path, not only the happy path.

## 2. Concurrent updates

- Read, compute, and write under one protection when the invariant depends on the previous value.
- Use a conditional update or the framework's locking where available.
- Do not rely on a read-then-write sequence that another request can interleave.
- Add a test that simulates the competing update when the invariant is critical.

## 3. Idempotency

- A retried job must not duplicate its side effect.
- Use a natural key, a unique constraint, or an idempotency record to detect a repeated run.
- Make external calls safe to repeat, or record that they completed before retrying.
- Test the duplicate-run case, not only the first run.

## 4. Queues

- Derive `Queueable` on jobs and workflows.
- Use database-backed queues only after adding the queue tables with `laravel::queue::tables!()`.
- Choose retry count and backoff deliberately; a job that always fails should surface, not loop
  silently.
- Keep job payloads to owned values or IDs; load fresh state inside the job.
- Make failed jobs visible and document how they are retried or inspected.

## 5. Workflows

- Use a workflow for long-running multi-step processes that sleep, wait for a callback, or must
  resume after a crash.
- Keep `handle` deterministic across replays. Wrap every side effect and non-deterministic read in a
  step.
- Suspend with the workflow's sleep or wait, never `tokio::time::sleep`.
- Add workflow tables with `laravel::workflow::tables!()` when the project uses database-backed
  workflows; new applications do not include them by default.
- Test replay and resume, not only the straight path.

## 6. Migrations and backfills

- Migrations are forward-only. Never edit or rename one that has run in a shared or production
  environment.
- Keep each MySQL DDL change in its own migration.
- Separate a heavy backfill from the schema change; make it resumable and idempotent.
- Use a non-transactional connection only for statements that require it, such as a concurrent
  PostgreSQL index build.
- Verify the migration on a fresh database and on a database with existing rows.

## 7. Uploads and files

- Store uploads through the framework's storage API.
- Validate type and size through input rules.
- Delete or schedule deletion of files when the owning record is deleted.
- Do not leave orphaned files after a failed transaction; compensate explicitly.
- Serve private files through authorization.

## 8. Scheduled work

- Keep scheduled callbacks thin: dispatch a job or call a function you can test directly.
- Prevent overlapping runs when the task must not run concurrently.
- Make the task safe to run late or twice.
- Do not test scheduled code by running the scheduler; test the target.

## 9. Test-data reliability

- Keep `refresh_database()` enabled.
- Do not write manual cleanup or create tables inside tests.
- Do not hardcode IDs; transaction rollbacks do not reset sequences.
- Run the database-specific suites when the change can differ per driver.

## 10. Verification

- Atomic writes are inside a transaction.
- Retried and duplicate runs are safe.
- Workflow steps contain every side effect.
- Migrations are forward-only and driver-safe.
- Uploads are validated and cleaned up.
- Scheduled targets are directly testable.
