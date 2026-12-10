# 06 — Testing

Scope: UNIVERSAL. What to test, where tests live, and how to isolate state.

Evidence base: skill `testing-laravel-rust-apps` (upstream commit `fbfe533`) and the package
template's test harness.

## 1. Philosophy

- Test the application, never the framework. Assume routing, built-in rules, middleware plumbing,
  queue workers, and the scheduler work.
- Lead with HTTP feature tests through `app.get`, `app.post`, `app.put`, `app.patch`, and
  `app.delete`.
- Fake side-effect subsystems, then assert the response, database state, and dispatched work.
- Test jobs, listeners, and scheduled logic directly in their own test files.
- Use the real test database. Never mock the query builder.
- Prefer real tests over throwaway verification scripts.

## 2. Endpoint coverage checklist

For every endpoint added or changed, cover the applicable boundaries:

- unauthenticated request (redirect for web routes, `401` for API routes);
- unauthorized or cross-tenant request (`403`, or `404` when another tenant must not learn the
  record exists);
- invalid input, asserting the error on the expected field;
- valid happy path, asserting the response or redirect, persisted state, and dispatched side effects.

## 3. Feature test shape

Use `laravel::testing::prelude::*` and `#[laravel::test]`. Each test gets an isolated `Application`
and, with `refresh_database()` enabled in `src/testing.rs`, an isolated database that rolls back
automatically.

```rust
use app::jobs::ProcessPost;
use app::mail::PostPublished;
use app::models::{Post, User};
use laravel::{mail, queue};
use laravel::testing::prelude::*;

#[laravel::test]
async fn users_can_create_a_post(app: Application) -> laravel::Result<()> {
    let user = User::factory().create().await?;
    let queue = queue::fake();
    let mail = mail::fake();

    app.post("/posts")
        .acting_as(&user)
        .form([
            ("title", "Hello World"),
            ("body", "First post body."),
        ])
        .await
        .assert_redirect();

    app.assert_database_has("posts", json!({
        "user_id": user.id,
        "title": "Hello World",
    }))
    .await;

    queue.assert_pushed_where::<ProcessPost>(|job| job.post.title == "Hello World");
    mail.assert_queued_where::<PostPublished>(|m| m.has_to(&user.email));

    Ok(())
}
```

Anchor: https://github.com/laravel/rust/blob/0.x/.agents/skills/testing-laravel-rust-apps/SKILL.md

## 4. Request helpers

- Route URLs: `route!(posts::show, &post)?` and `.assert_redirect_to(route!(posts::index)?)`.
- Web and Inertia forms: `.form([("key", "value")])`.
- JSON APIs: `.json(json!({ ... }))`.
- Auth: `.acting_as(&user)` for session auth; `.token("...")` for bearer tokens.
- Inertia assertions: `.assert_inertia().component("Posts/Index").has("posts")`.
- Database assertions: `app.assert_database_has`, `assert_database_missing`,
  `assert_database_count`, `assert_model_exists`, or query the model and assert directly.

## 5. Database and factories

- Keep `refresh_database()` enabled in `src/testing.rs`. Do not write table cleanup code or create
  tables inside tests; schema changes belong in migrations.
- Never hardcode auto-increment IDs; transaction rollbacks do not reset sequences.
- Create per-test records inline with factories and named states, for example
  `User::factory().unverified().create().await?`.
- Keep each model's factory in the same file as the model.
- Use `app.seed(seeders::posts).await` only for a larger fixture graph; use `seed_once` for shared
  baseline reference data.

## 6. Fakes

Always bind the fake handle. `let _ = mail::fake();` drops the guard immediately and disables the
fake.

| Subsystem | Fake |
| --- | --- |
| Queues | `let queue = queue::fake();` |
| Mail | `let mail = mail::fake();` |
| Notifications | `let notifications = notification::fake();` |
| Events | `let events = event::fake();` |
| HTTP client | `let http = client::fake();` |
| File storage | `let disk = storage::fake("public")?;` |
| Broadcasting | `let broadcast = broadcast::fake();` |
| Feature flags | `feature::fake(features::new_api, true);` |
| Processes | `let process = process::fake();` |

For custom application services bound in the container, use `app.swap(MyService::fake())` or
`app.swap_as(...)` before sending requests. Prefer faking notifications as a whole over faking each
channel.

## 7. Jobs, listeners, and schedules

- Test the underlying job or function directly instead of running the scheduler.
- Keep scheduled callbacks thin so the target can be called from a test.
- Remember that tests route jobs to the `sync` connection unless faked; fake the queue when the test
  needs to assert dispatch.
- Assert owned values and IDs stored on the job, not borrowed references.

## 8. Package tests

The everything template ships its own harness:

- `tests/common/mod.rs` builds the test application and selects SQLite, PostgreSQL, or MySQL.
- SQLite in memory is the default and needs no Docker.
- `TEST_DATABASE_URL` selects PostgreSQL or MySQL in CI.
- `refresh_database` gives each test an isolated database copy.
- Host tables needed by the package go under `tests/database/migrations/`.

Commands:

```sh
just test            # SQLite + doctests
just test-pg         # PostgreSQL
just test-mysql      # MySQL
just test-playground # playground smoke tests
just test-template   # copy, init, build, and test
```

The PostgreSQL and MySQL users need permission to create databases; the Docker Compose users are
superusers.

## 9. Test naming and organization

- One file per resource or behavior under `tests/`.
- Test names describe the behavior and the boundary, for example `guests_cannot_create_a_post`.
- Do not test framework behavior or private helpers directly when the behavior is observable through
  HTTP.
- Keep assertions specific: status, database row, dispatched job, queued mail.

## 10. Verification

- New endpoints have the four boundary tests where applicable.
- No hardcoded IDs, manual cleanup, or mocked query builder.
- Fake handles are bound.
- The applicable suite passes on every supported database when the change touches persistence.
