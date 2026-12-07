# TESTING: Strategy, Patterns, Conventions

This file defines testing conventions for a Laravel for Rust application (`laravel-rust` 0.1.6).
Apply them where the technology matches; a project-specific module in `12-project-specific/`
overrides them for that project.

> [!IMPORTANT]
> Version anchor: `laravel-rust` 0.1.6. Every test API below comes from the guides bundled with
> that crate version. Load the `testing-laravel-rust-apps` skill in `.agents/skills/` and read its
> guide before using an API (see `01-governance.md`, Version-Matched Framework Evidence).

---

## Framework & Configuration

- Tests are ordinary Cargo tests annotated with `#[laravel::test]`, using
  `laravel::testing::prelude::*`.
- Integration tests live in `tests/`; a unit test that needs no application can live beside the
  code or in `tests/`.
- The test application is built in `src/testing.rs` by `app::testing::create`.
- Test environment overrides (in-memory cache/session, sync queue, log mail, low bcrypt rounds)
  live in `src/testing.rs`, not in each test.
- Runner: `cargo test`. Filter with a name substring: `cargo test posts`. `cargo nextest run`
  works too.
- Never bind a network port for a test. `app.get`, `app.post`, and friends dispatch through the
  full middleware, routing, and error pipeline in-process.

---

## Test Attribute Convention

Annotate every test function with `#[laravel::test]`:

```rust
use laravel::testing::prelude::*;

#[laravel::test]
async fn the_application_returns_a_successful_response(app: Application) {
    app.get("/").await.assert_ok();
}
```

- A test whose parameters include `Application` boots a fresh, isolated application.
- A test with no parameters runs as a lightweight unit test without booting one.
- A test may be `async` and return `laravel::Result<()>` so it can use `?`.
- Test function names are descriptive `snake_case` statements of behavior
  (`user_can_create_a_post`), not `test_*` wrappers.

**Do not** boot an `Application` in a test that does not touch the framework. A pure function test
stays a plain synchronous test.

---

## Test Naming Convention

- Test functions: descriptive `snake_case` behavior statements.
- Name the behavior, not the function under test (`publishing_sets_published_at`, not
  `test_publish`).
- A test file mirrors its domain: `tests/posts.rs`, `tests/auth/login.rs`, `tests/billing.rs`.
- Test helpers are `snake_case` and live beside the tests that use them.

```rust
// Good
async fn user_can_create_a_post(app: Application) { /* ... */ }
async fn publishing_sets_published_at(app: Application) { /* ... */ }
async fn invalid_title_is_rejected(app: Application) { /* ... */ }

// Avoid
async fn test_create(app: Application) { /* ... */ }
async fn create_post(app: Application) { /* ... */ }
```

---

## Test Organization

### Unit Tests

- Pure functions: slugging, totals, state transitions, validation rules with no I/O.
- Model behavior that needs no database, such as a computed method or a domain conversion.
- No `Application` parameter, no network, no database.
- Place beside the code (`#[cfg(test)] mod tests`) or in `tests/` when it needs the crate's public
  surface.

### Feature Tests

- HTTP endpoints through the full stack: routing, middleware, handler, database.
- Mirror the domain: `tests/posts.rs`, `tests/auth.rs`, `tests/settings.rs`.
- Assert status, redirect target, database state, and rendered page in one test when they describe
  one behavior.
- Authorization: cover the guest redirect and the authenticated-but-forbidden case.

---

## Test Setup

`src/testing.rs` builds the test application once and every `Application` test uses it:

```rust
use laravel::Application;
use laravel::foundation::ApplicationBuilder;

pub fn create() -> Application {
    configure().create()
}

pub fn configure() -> ApplicationBuilder {
    crate::configure()
        .for_testing(env!("CARGO_MANIFEST_DIR"))
        .with_envs([
            ("APP_ENV", "testing"),
            ("APP_DEBUG", "true"),
            ("BCRYPT_ROUNDS", "4"),
            ("CACHE_STORE", "memory"),
            ("QUEUE_CONNECTION", "sync"),
            ("SESSION_DRIVER", "memory"),
            ("MAIL_MAILER", "log"),
        ])
        .refresh_database()
}
```

- `refresh_database()` gives each test an isolated database copy built from migrations and rolls
  its writes back when the test ends. It is required for any test that writes data.
- `seed_once(seeders::roles)` (in `configure()`) runs a seeder once per test database copy for
  rows that nearly every test needs, such as roles. It requires `refresh_database()`.
- Do not create tables in a test. Schema belongs in migrations.
- Assert the IDs your code returns, not fixed values like `1`; auto-increment counters do not
  reset between tests.

---

## Test Data

### Factories (preferred)

```rust
let user = User::factory().create().await?;
let posts = Post::factory().for_(Post::user, &user).count(3).create().await?;
```

### Direct Creation

```rust
let user = create!(User {
    name: "Taylor",
    email: "taylor@laravel.com",
    password: "password",
})
.await?;
```

- Build only the rows the test asserts on. A test that seeds the whole database hides its
  dependencies and slows the suite.
- Override factory attributes explicitly (`User::factory().admin().create()`) rather than mutating
  a row afterwards.

---

## Mocking and Fakes

- **Database and internal orchestration run for real.** Use `refresh_database()` and assert the
  resulting rows. Do not stub models, queries, or actions.
- **Boundary outbound effects use fakes.** Mail, notifications, queues, events, broadcasting,
  HTTP client, processes, SMS, file storage, and feature flags each have a `fake()` that records
  calls instead of performing them.
- A fake guard stays active only while bound. Bind it to a variable
  (`let mail = mail::fake();`). Discarding it with `let _ = mail::fake();` deactivates the fake
  immediately.
- **External services are swapped, not mocked by name.** Give the service a `fake` constructor and
  replace it with `app.swap(Stripe::fake())`; for a trait contract, `app.swap_as(fake as Arc<dyn
  Trait>)`. Swap before sending any request that resolves the service.
- Prefer real listeners for local, in-process events; fake an event only when its listener would
  touch an external system.

---

## Feature Test Pattern

```rust
use laravel::model::create;
use laravel::testing::prelude::*;

#[laravel::test]
async fn user_can_create_a_post(app: Application) -> laravel::Result<()> {
    let user = User::factory().create().await?;

    app.post("/posts")
        .acting_as(&user)
        .form([("title", "Hello"), ("body", "World")])
        .await
        .assert_redirect_to("/posts");

    app.assert_database_has(
        "posts",
        json!({ "title": "Hello", "user_id": user.id }),
    )
    .await;

    Ok(())
}
```

- Use `form` for web and Inertia routes (validation failures redirect back) and `json` for API
  routes (`Accept: application/json`, validation failures return `422`).
- Use `acting_as(&user)` to act as a signed-in user.
- Use `follow_redirects()` when the assertion is about the page the form redirects to.

---

## Unit Test Pattern

```rust
use laravel::testing::prelude::*;

#[laravel::test]
fn titles_become_slugs() {
    assert_eq!("Laravel Is Here!".slug(), "laravel-is-here");
}
```

Test a domain function directly. If the function needs the container (a clock, a service, config),
give the test an `Application` and resolve with `app.resolve::<T>().await`.

---

## Assertion Patterns

```rust
// Status
app.get("/posts").await.assert_ok();
app.post("/api/posts").json(json!({ "title": "Hi" })).await.assert_created();
app.get("/admin").await.assert_forbidden();

// Redirect
app.post("/posts").await.assert_redirect();
app.post("/posts").await.assert_redirect_to("/posts");
app.post("/login").await.assert_guest();

// Content
app.get("/posts").await.assert_see("Posts");
app.get("/posts/999").await.assert_not_found();

// Validation
app.post("/posts").form([("title", "")]).await.assert_invalid(&["title"]);
app.post("/sign-up").from("/sign-up").form([...]).await
    .assert_redirect_back_with_errors(&["email"]);

// Database
app.assert_database_has("posts", json!({ "title": "Hello" })).await;
app.assert_database_missing("posts", json!({ "id": 999 })).await;

// Inertia
app.get("/users/1").await
    .assert_inertia()
    .component("Users/Show")
    .has("user")
    .equals("user.name", "Taylor")
    .missing("user.password");

// Errors
app.post("/checkout").await.assert_error::<PaymentFailed>();
app.post("/checkout").await.assert_error_where(|e: &PaymentFailed| e.reason == "declined");
app.post("/checkout").await.assert_reported::<PaymentFailed>();

// Plain Rust
assert!(user.is_admin);
assert_eq!(invoice.total, 12_000);
assert_ne!(user.email, "other@example.com");
```

Every `TestResponse` assertion borrows and returns the response, so assertions chain.

---

## Time and Determinism

- Advance the application clock with `app.travel(25.hours())`; go to a specific instant with
  `app.travel_to(time)`. Never `sleep` in a test.
- Read time through `laravel::now()` in application code, not `ZonedDateTime::now()` or
  `SystemTime::now()`, so tests can control it.
- Call `freeze_second()` when comparing against a timestamp the database stored to the second.
- Each test application has an isolated clock, so parallel tests do not shift each other's time.

---

## Fake-Based Testing

```rust
// Mail: assert a mailable was queued, without sending it
let mail = mail::fake();
app.post("/invite").form([("email", "a@b.test")]).await.assert_redirect();
mail.assert_queued::<InvitationMail>(/* predicate */);

// Queue: assert a job was pushed, without running it
let queue = queue::fake();
app.post("/report").await.assert_redirect();
queue.assert_pushed::<SendReport>(/* predicate */);

// Events: assert a domain event fired
let events = event::fake();
app.post("/posts").form([...]).await.assert_redirect();
events.assert_dispatched::<PostPublished>();

// Storage: assert a file was stored
let disk = storage::fake("public");
app.post("/avatar").attach("avatar", /* ... */).await.assert_ok();
disk.assert_exists("avatars/1.png");
```

**Rule:** fakes are for boundary outbound effects. The database and internal orchestration run
for real under `refresh_database()`.

---

## Test Coverage Guidance

- Cover each route's behavior: `index` lists, `store` creates and redirects, `update` changes the
  record, `destroy` removes it.
- Cover a domain action's happy path and at least one failure path (a rejected transition, a
  missing record, an invariant violation).
- Cover authorization: guest redirect and forbidden access for a user who lacks the ability.
- Cover validation: a rejected field returns the expected redirect/`422` and an error key.
- Do not chase a percentage. A suite that asserts behavior beats a green number with no coverage.

---

## When to Run Tests

- While iterating, run only the affected tests: `cargo test posts`.
- Before opening a PR, run the full suite plus the other gates in `10-quality-gates.md`
  (`cargo fmt`, `cargo clippy --all-targets`, `npm run types:check`, `npm run check`).
- If a test fails, fix the code for the current change. Do not "fix" an unrelated failure by
  weakening its assertion.

---

## Broken Test Patterns (Never Reproduce)

- Mocking a model, query, or action instead of using the real test database.
- Discarding a fake guard (`let _ = mail::fake();`): it goes out of scope and the fake stops
  intercepting.
- `sleep` in a test instead of `app.travel(..)`.
- `SystemTime::now()` or `ZonedDateTime::now()` in application code, which defeats time travel.
- Asserting a fixed auto-increment ID such as `1`.
- Creating tables or fixtures with raw DDL in a test instead of a migration, factory, or seeder.
- Booting `Application` in a unit test that needs none of it.
- A test that passes only because it shares mutable state with another test.

---

Cross-references: data and factories `13-database.md`; architecture and actions
`03-architecture.md`; quality gates and the required command set `10-quality-gates.md`; debugging a
failing test `16-debugging.md`.
