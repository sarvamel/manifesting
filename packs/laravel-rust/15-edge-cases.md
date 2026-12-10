# 15 — Edge Cases

Scope: GLOBAL. Boundary probes that must run before a change is called complete.

## 1. Input and validation

| Probe | Expected |
| --- | --- |
| Missing required field | Validation error on that field; no partial write |
| Wrong type in a JSON body | Framework validation error, not a plain-text Axum rejection |
| Empty string where nullable is allowed | Trimmed to `null` by default middleware |
| PATCH without a field | Current value preserved |
| PATCH with explicit `null` | Field cleared |
| Oversized or wrong-type upload | Validation error; no orphan file |
| Query string with a bad or blank value | Falls back for lenient fields; fails for required ones |
| Extra fields in a form | Ignored by `fills = Model` |

## 2. Authentication and authorization

| Probe | Expected |
| --- | --- |
| Guest on a web route | Redirect to login |
| Guest on an API route | `401` |
| Authenticated but not owner | `403`, or `404` when existence must be hidden |
| Cross-tenant access | Data from another tenant is never returned |
| Role check | Policy or gate denies; not a hand-rolled session check |
| Auth page link | Password reset and verification links resolve to the right route |
| Secret field | Password hash and remember token never appear in props or JSON |

## 3. Data

| Probe | Expected |
| --- | --- |
| Migration on a fresh database | Applies cleanly |
| Migration on a database with existing rows | No data loss; backfill is explicit |
| Relationship in a list response | Eager loaded; no missing relation |
| Count-only need | `with_count`; full relation not loaded |
| Pagination | Deterministic order with a tie-breaker |
| Concurrent update | Invariant protected by transaction or conditional update |
| Delete with children | Cascade is intentional; history preserved where required |
| MySQL DDL | One table change per migration |
| PostgreSQL index build | Non-transactional path only when required |

## 4. Jobs, events, and workflows

| Probe | Expected |
| --- | --- |
| Module not declared | Caught before merge; handler/job never silently skipped |
| Queue faked | Dispatch asserted; nothing runs on the sync connection |
| Job retried | Idempotent; no duplicate side effect |
| Workflow replay | Side effects inside steps; non-deterministic reads inside steps |
| Schedule callback | Thin; target callable directly in a test |
| Failed job | Visible and retryable; no swallowed error |

## 5. Frontend

| Probe | Expected |
| --- | --- |
| Direct visit to an Inertia page | Renders through the root template |
| Deferred prop on first render | Loading state, not a crash |
| Validation failure | Errors shown on the form; input preserved |
| Internal link | Client-side navigation via `<Link>` |
| SSR enabled | Server and client markup match |
| Vite manifest missing | Build or dev server started; error explained |
| Keyboard-only use | Focus visible; all controls reachable |

## 6. Upgrade

| Probe | Expected |
| --- | --- |
| Locked version | Read the matching upgrade guide, not the latest blog post |
| Local patch | Detect `[patch.crates-io]`; do not overwrite without instruction |
| Multi-version jump | Apply upgrade sections oldest to newest |
| Behavioral default change | Reported for deployment review |
| After upgrade | Format, clippy, tests, and `route:list` pass |

## 7. Package

| Probe | Expected |
| --- | --- |
| Template initialization on the pristine copy | Refuses to run |
| Template initialization on a copy | Renames crate, provider, config, command, env prefix, routes, views, assets |
| Template test | Copied and initialized package builds and passes |
| Driver selection | Package does not force a database driver |
| Publish dry run | Passes before a tag |
| Package archive | Contains the include list; excludes `target/`, `.env`, `playground/` |

## 8. How to use this file

- Before finishing, pick the rows that match the change.
- Run the probe; record the result.
- If a probe is not applicable, say why in the report.
- A failed probe is a defect, not a note for later.
