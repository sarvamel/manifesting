# 03 — Architecture

Scope: UNIVERSAL. Where application and package code belongs, and which way dependencies point.

Evidence base: `laravel/rust` skeleton (`AGENTS.md`, `.agents/skills/writing-laravel-rust-apps`)
and `everything-laravel-rust` (`src/provider.rs`, `README.md`).

## 1. Application layout

| Thing | Location |
| --- | --- |
| Application configuration, providers, migrations, auth, routing, middleware | `src/app.rs` |
| Route definitions | `src/routes/web.rs`, `src/routes/api.rs`, `src/routes/channels.rs` |
| Resource handlers | `src/http/handlers/` |
| Reusable HTTP middleware | `src/http/middleware/` |
| Models, factories, policies | `src/models/` |
| Reusable domain actions | `src/actions/` (group by domain as it grows) |
| Queued jobs and job middleware | `src/jobs/` |
| Workflows | `src/workflows/` |
| Mailables | `src/mail/` |
| Notifications | `src/notifications.rs` or `src/notifications/` |
| Events and listeners | `src/events/` and `src/listeners/` |
| Feature flags | `src/features.rs` |
| Console commands and schedule | `src/console/` (`src/console/mod.rs` for the schedule) |
| Container services and API clients | `src/services/` |
| Custom validation rules | one-off inline in the handler; reusable in `src/rules.rs` or `src/rules/` |
| Inertia pages | `resources/js/pages/` |
| Package wiring | `src/provider.rs` |

Keep `[lib] name = "app"` in `Cargo.toml`; tests import application types from `app::*`.

## 2. Request flow

```text
route -> middleware -> handler -> typed input + authorization -> model / action / job -> response
```

- Routes only declare method, path, middleware, and handler.
- Middleware handles cross-cutting concerns (sessions, Inertia shared props, rate limits).
- Handlers orchestrate one HTTP exchange.
- Models own persistence and queries.
- Actions own reusable multi-step domain operations.
- Jobs own slow or retryable side effects.
- Services own external clients and container-bound integrations.

Dependency direction: handlers may depend on models, actions, jobs, and services. Actions may depend
on models and events. Models MUST NOT depend on handlers, actions, or HTTP types. Jobs and services
MUST NOT depend on handlers.

## 3. Handlers are thin and resource-oriented

Use the seven standard actions: `index`, `show`, `create`, `store`, `edit`, `update`, `destroy`.
When an operation does not fit, create a focused sub-resource handler module instead of adding custom
verbs to an existing resource:

| Operation | Module | Actions |
| --- | --- | --- |
| Publish a post | `src/http/handlers/published_posts.rs` | `store`, `destroy` |
| Archive a project | `src/http/handlers/project_archives.rs` | `store`, `destroy` |
| Resend an invitation | `src/http/handlers/invitation_resends.rs` | `store` |
| Export an invoice | `src/http/handlers/invoice_exports.rs` | `store`, `show` |

Canonical handler shape (verbatim from the upstream skill, anchor:
https://github.com/laravel/rust/blob/0.x/.agents/skills/writing-laravel-rust-apps/SKILL.md):

```rust
use laravel::inertia::{self, Page, props};
use laravel::model::create;
use laravel::prelude::*;

use crate::models::{Post, User};

#[laravel::input(fills = Post)]
#[validate(authenticated)]
pub struct NewPost {
    #[validate(required, max_length(255))]
    pub title: String,
    #[validate(required)]
    pub body: String,
}

pub async fn index() -> laravel::Result<Page> {
    let posts = Post::query().latest(Post::created_at).get().await?;

    Ok(inertia::render("Posts/Index", props! { posts }))
}

pub async fn show(post: Post) -> Page {
    inertia::render("Posts/Show", props! { post })
}

pub async fn store(
    Authenticated(user): Authenticated<User>,
    Valid(input): Valid<NewPost>,
) -> laravel::Result<Redirect> {
    let post = create!(Post { user: &user, ..input }).await?;

    Ok(redirect!(show, &post))
}
```

A handler MUST read as: receive typed inputs, authorize, perform one action, return a response. When
the body grows into several domain steps, extract an action.

## 4. Action functions

Use a plain async function under `src/actions/` when a multi-step operation is reused or makes the
handler noisy. Do not wrap it in an empty struct. Group by domain and drop the repeated noun:

```rust
// src/actions/publish_post.rs
use laravel::model::update;
use laravel::prelude::*;

use crate::events::PostPublished;
use crate::models::Post;

pub async fn publish_post(mut post: Post) -> laravel::Result<Post> {
    update!(post { published_at: laravel::now() }).await?;

    PostPublished { post_id: post.id }.dispatch().await?;

    Ok(post)
}
```

Call site: `actions::publish_post(post).await?`.

## 5. Package architecture

A package is a library crate that depends on `laravel-rust` and integrates through a service
provider. The provider registers:

- typed configuration sections;
- singleton or bound services;
- discovered commands;
- migrations;
- routes and middleware;
- namespaced views and assets;
- scheduled tasks;
- typed error handling.

Applications install the crate and add the provider in their `src/app.rs`:

```rust
use laravel::Application;

Application::configure()
    .with_providers(|providers| {
        providers.add(acme_laravel::AcmeServiceProvider);
    })
```

A package MUST NOT select the application's database driver. The application enables the driver on
its own `laravel-rust` dependency.

Packages follow the placement rules in section 1 and section 10. The template sample keeps one file
per capability; promote `src/http.rs` to `src/http/handlers/` and `src/http/middleware/` at the
second handler, and do the same for actions, services, and models. Declare every new module in
`src/lib.rs` and its parent `mod.rs`.

Canonical package registrations (verbatim from the template, anchor:
https://github.com/sarvamel/everything-laravel-rust/blob/main/docs/usage.md):

```rust
app.views()
    .namespace("everything", laravel::embed!("resources/views"));

app.routing()
    .assets("everything", laravel::embed!("public"))
    .web(|route| {
        route.get("/everything", crate::http::greet);
        route.get("/everything/{name}", crate::http::greet_name);
    });
```

## 6. Module registration is part of the architecture

Laravel discovers `#[job]`, `#[workflow]`, `#[listener]`, `#[command]`, and `#[schedule::tasks]`
across your crate **only in modules that Rust compiles**. Declare every new module in `src/lib.rs`
and every submodule in the relevant `mod.rs`. An undeclared file is skipped silently and its
attributes never run.

## 7. Extension points

| Need | Register in |
| --- | --- |
| New route group | `src/routes/` or `src/app.rs` for global rate limiters |
| New middleware on a group | `src/app.rs` |
| New service in the container | `src/services/` plus provider/`src/app.rs` binding |
| New schedule | `src/console/mod.rs` |
| New package capability | `src/provider.rs` |
| New auth page | `src/app.rs` and the auth page attribute |
| New event listener | `src/events/`, `src/listeners/`, and the parent `mod.rs` |

## 8. What not to add

- Speculative repository traits or manager wrappers around direct model queries.
- Custom verb functions on an existing resource handler.
- Catch-all `helpers`, `common`, or `utils` modules that mix unrelated concerns (section 10 defines
  the allowed narrow `support/`/`helpers/` case).
- A second way to do a job that a sibling file already does one way.
- Unsolicited documentation files in the consumer repository.

## 9. Verification

- Can every new file be located from the table in section 1?
- Is every new module declared?
- Does the handler stay within the four-step shape?
- Do dependencies point in the allowed direction?

## 10. Directory DNA (placement by purpose)

Placement is part of the architecture, not a preference: every file lives in the directory that
matches its responsibility from section 1. Paths that do not exist yet are created with the first
file that belongs there.

- One responsibility per directory. Do not put mixed modules in the `src/` root or in a generic
  `common`, `misc`, or `tmp` module.
- Group by domain inside a layer once a second domain exists (`src/actions/publishing/…`,
  `src/http/handlers/billing/…`).
- A new directory is allowed only when a real responsibility has no existing home; add it to the
  table in section 1 in the same change.
- `src/support/` and `src/helpers/` hold small pure functions grouped per concern. Catch-all
  modules that mix unrelated helpers, common utilities, or utils remain forbidden.
- A file that fits no row is a design question, not a reason to create `common/`.
