# EDGE CASES & BOUNDARY THINKING: Probe Before Done

The happy path is a start, never the finish. Every feature MUST be probed for boundary
conditions, failure modes, and unintended input **before** it is marked complete. This module
is the probe sheet; run its categories against every code path you touch.

> [!IMPORTANT]
> These probes are part of completing a task, not optional hardening. A feature shipped
> without edge-case probing is unfinished (see `10-quality-gates.md`, Mandatory Quality
> Gates and the Senior Self-Review Rubric; `11-forbidden-behavior.md`).

---

## 1. Input & Type Boundaries

- **Missing vs null vs empty**: does the input struct distinguish an absent field from an explicit
  `null`? Is a missing field `Option<T>` with a default, or a required field? Empty array `[]` vs
  absent? Empty string `""` vs `None`? Which does validation allow, and which does the handler
  tolerate?
- **Wrong types**: a number where a string is expected, a string where an integer is expected, a
  JSON body sent as form data. Rust's type system and serde reject some of this at the boundary;
  state what is rejected and what is coerced.
- **Unknown fields**: does the input struct ignore unknown JSON keys or reject them? A silently
  ignored field is a contract decision, not an accident.
- **Boundary values**: `0` vs negative; max-length string vs the database column limit; page `0`,
  page beyond the last page, `per_page` above your cap.
- **Unique collisions**: duplicate `slug`/`email` on create **and** on update (self-collision!);
  duplicate keys under race; the constraint violation surfaced cleanly or handled.
- **Invalid formats**: date/number shape, phone digit counts, email shape, oversized pagination
  params, malformed UUIDs.

## 2. State & Lifecycle

- **Record missing vs soft-deleted**: a missing row and a soft-deleted row are different states.
  Because the framework has no global soft-delete scope, state which query filter each handler
  applies, and whether the outcome is a different response (40x vs 404).
- **Orphaned relations**: related record absent (company deleted but child exists), foreign key
  left dangling, `Option<T>` vs forced access.
- **Concurrency**: two users update the same record; double submit; retries; optimistic locking
  (`updated_at` compare) or queue idempotency.
- **Transitions**: status machines (draft→published→archived); an operation valid in one state but
  not another; re-running a transition twice.
- **Idempotency**: can a seeder/job/command run twice with the same result? Every seed and every
  side-effecting action should be idempotent or statefully guarded.

## 3. Permission & Ownership

- **Owner vs non-owner**: does the policy distinguish editing your own record vs someone else's,
  and is that decided on the **server**?
- **Partial role**: a role that grants 9 of 10 permissions; the missing one must NOT slip through
  an implicit allowance.
- **Tenant/scope leakage**: an id in the URL reaching a record the caller must not see (no implicit
  cross-tenant reads).
- **Route-model binding failure**: record not found → your 404 convention; unauthorized → 403.
  Never fall back to a successful empty result for an authorization failure.

## 4. Integration & Scale

- **Empty collections**: zero rows, zero related items, `first()` returning `None` and the
  `Option` chain that follows.
- **Large collections**: N+1 risk appears exactly here (expect eager loading and verify with the
  query log: see `13-database.md`); unbounded `all()` on a big table.
- **Nested/recursive data**, comment threads, category trees: depth limits, cycle protection,
  accidental infinite loops.
- **Files**: empty file, huge file, wrong MIME, duplicate filename, missing file on delete, failed
  upload leaves no orphan.
- **Cache/queue**: stale cache after mutation, job payload serialization, retries with side
  effects (see idempotency above).

---

## Mandatory Probe Output

Before finalizing any feature, **state concisely** which probes apply and their outcome, e.g.:

> `empty list → empty page by design; duplicate slug → unique validation + rendered error; soft-deleted → excluded by explicit scope, handler 404; concurrency → last-write-wins accepted per spec;` …

Any probe that reveals a defect **must be fixed, covered by a test (see `06-testing.md`), or
flagged to the operator** via the review protocol, never silently shipped.

---

## If a Probe Cannot Be Answered

If you cannot determine the intended behavior at a boundary (the spec is silent and no analogue
exists), **stop and ask the operator** instead of assuming a default. Boundary behavior is a
specification decision, not an implementation detail.
