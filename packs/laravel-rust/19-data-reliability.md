# DATA & RUNTIME RELIABILITY: Safe State Changes

Data is the one asset that cannot be recovered by a `git revert`. Every skill in this module keeps
the database, jobs, and files correct even when a process fails halfway.

> [!IMPORTANT]
> These four skills harden the state changes a feature makes: migrations, transactions, background
> jobs, and uploaded files (`13-database.md` defines the schema conventions; this module defines the
> safety procedures around them). Version anchor: `laravel-rust` 0.1.6.

---

## 1. Data Migration Safety

Migrations are the most dangerous code an agent writes: they run once per environment, and a
mistake there is rarely recoverable.

- **Forward-only.** `laravel-rust` migrations have a single `migrate` function and no `down` or
  rollback command. To undo a schema change, write a new forward migration (see the migrations
  guide bundled with the crate, "forward-only").
- **Irreversible operations require operator confirmation** before the migration is written:
  dropping a table or column, dropping an index, truncating, a lossy type change, or deleting
  data. Escalate per `17-agent-discipline.md` and record the decision.
- **Destructive changes are gated, never folded in silently.** A migration that could destroy data
  is named in the PR description and the decision log, not buried in the diff.
- **Backfills are batched and idempotent.** Process in chunks or with a cursor, and use an upsert
  or a guarded update so re-running yields the same result. Never load the whole table into memory.
- **Constraints travel with the column.** Add the foreign key or index in the same migration that
  creates or changes the column (`13-database.md`).
- **Verify on a fresh database.** `laravel migrate` passes from an empty database; `migrate:status`
  shows no unexpected pending files. Never edit a migration that has already run in a shared
  environment.
- **Zero-downtime consideration.** A heavy backfill or long-running DDL is flagged to the operator
  with a maintenance window. Do not assume it is safe on a live table.

---

## 2. Transactions, Locking & Concurrency

Every multi-statement write is a transaction candidate.

- **`db::transaction` for compound writes.** An insert plus a related insert, a status change plus
  an audit row, a write plus a counted side effect: all or nothing.

  ```rust
  db::transaction(async |_| {
      let order = create!(Order { ..form }).await?;
      create!(OrderLine { order_id: order.id, ..line }).await?;
      Ok(())
  })
  .await?;
  ```

- **Retry deadlocks deliberately.** `db::transaction_with_attempts(3, async |tx| { .. })` retries
  when the database aborts the transaction on a deadlock or lock-wait timeout. Use it for writes
  that can contend, not as a blanket wrapper.
- **Keep transactions short.** Do not place a slow external HTTP call or a long computation inside a
  transaction unless the lock cost is justified. Queue the external work with `db::after_commit`.
- **Choose the locking strategy deliberately:**
  - *Optimistic*: a version column or `updated_at` compare, for read-mostly rows with low
    contention and a first-write-wins policy.
  - *Pessimistic*: `lock_for_update()` inside a transaction when the **second** operation depends
    on the result of the first (counter, seat, stock, balance). Use `shared_lock()` when reads may
    proceed but writes must wait.
- **Guard double-submit and races.** A unique constraint or an idempotency key absorbs a retried
  form, a replayed callback, or a webhook retry. The database enforces it, not only the handler.
- **State the loser/winner behavior** before implementing a contended path (`15-edge-cases.md`,
  Concurrency).

---

## 3. Queue / Job Reliability

Jobs run twice or fail halfway: write them as if that is guaranteed.

- **Idempotent jobs.** Re-running yields the same result: guard with a status check, an upsert, or
  a unique constraint on the work key. A job in a chain must be idempotent, because the worker may
  retry a completed job when enqueuing the next one fails.
- **Explicit retry policy.** Set `tries`, `backoff`, `timeout`, and `retry_for` on `#[job]`. The
  default is one attempt; choose more only with a stated reason.
- **Debounce when only the latest dispatch matters.** For rapid edits that each trigger a
  re-index, set `debounce_for` and implement `debounce_id` instead of queueing redundant runs.
- **Serialization-safe payloads.** Pass ids and scalars, not live model graphs. Re-fetch inside the
  job so the payload cannot go stale or fail to deserialize.
- **Failure visibility.** A permanently failed job lands in `failed_jobs` and is treated like a CI
  failure: reproduce, fix the root cause (`16-debugging.md`), then retry. Do not delete failed rows
  to hide the symptom.
- **Cleanup on failure.** Implement the `failed` hook to log deliberately and clean up partial
  state. Never leave a half-written side effect behind.
- **Dispatch after commit.** Dispatch from inside a transaction and let it push after commit, or
  use `db::after_commit`. Do not enqueue a job that can run before the row it needs is visible.

---

## 4. Media / Upload Lifecycle

Files are slower than the requests that upload them: handle the full lifecycle, not only the happy
upload.

- **Validate content, not just the extension.** Use `image`/`mimes` (they inspect bytes) and enforce
  `max_kilobytes` per route. Reject empty or wrapper files (`07-security.md`, File Upload Security).
- **Safe storage.** Store on the intended disk with a name the system derives (`store`/`store_as`
  with an extension from contents). Never place a user-supplied filename or a user-supplied path
  into storage, and never serve a storage path the user supplied.
- **Ownership and cleanup.** The record owns its file. Deleting the record, or replacing its upload,
  removes the orphan file (or schedules a delete job). A failed save deletes the file it already
  persisted.
- **Orphan risk is an edge probe.** Surface empty file, huge file, wrong MIME, duplicate name, and
  missing delete in the `15-edge-cases.md` probe output, with the observed behavior.

---

Cross-references: schema conventions `13-database.md`; upload security `07-security.md`; edge
probes for every state and scale boundary `15-edge-cases.md`; failure diagnosis `16-debugging.md`.
