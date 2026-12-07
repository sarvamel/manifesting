# ARCHITECTURE: Layers, Boundaries, Patterns

This file defines the architectural patterns, layer responsibilities, and dependency rules of a
Laravel for Rust application. The stack is Rust with `laravel-rust` 0.1.6 (Axum underneath),
typed models and queries, and an optional Inertia + React + TypeScript + Tailwind frontend.

> [!IMPORTANT]
> Version anchor: `laravel-rust` 0.1.6. Every API named below comes from the guides bundled with
> that crate version. Load the relevant skill in `.agents/skills/` and read the installed guide
> before using an API (see `01-governance.md`, Version-Matched Framework Evidence). Do not infer a
> Laravel for Rust API from another framework or from a language port.

---

## Layer Architecture

```
HTTP Request
    ↓
Route + middleware (web/api group, auth, throttle, limits)
    ↓
Handler (thin: extract, authorize, delegate, respond)
    ↓
Action function (domain orchestration) / model operation / job / service
    ↓
Typed query, relationship, transaction
```

There is no repository layer. The model layer exposes typed queries, scopes, and relationships;
an action is a plain function, not a base class. A service is reserved for a real external
boundary, not for wrapping model access.

### Handler Layer

- **Responsibility:** handle one HTTP exchange, then return a response.
- **Rules:**
  - Handlers MUST be thin: receive typed input, authorize, delegate, return.
  - Handlers receive extractors (`Valid<T>`, `Query<T>`, a model, `Authenticated<User>`,
    `Auth<User>`, `Request`, `Session`, `Params<T>`, `Inject<T>`, `Inertia`) instead of reading
    the request by hand.
  - `Valid<T>` and `Request` both read the body. A handler takes at most one of them, as its last
    argument; `Query<T>` may appear anywhere because it reads only the query string.
  - Handlers MUST NOT build multi-step domain logic, run raw SQL for domain writes, or swallow an
    error. Return `laravel::Result<T>` and propagate with `?`.
  - Handlers MAY perform authentication and authorization checks for the request's records.
- **Canonical shape:** a resource module in `src/http/handlers/` with `index`, `create`, `store`,
  `show`, `edit`, `update`, `destroy`. A custom operation becomes a sub-resource module
  (`published_posts`, `invoice_exports`), not a custom verb on an existing module.
- Example `src/http/handlers/posts.rs`:

```rust
use laravel::inertia::{self, Page, props};
use laravel::model::create;
use laravel::prelude::*;

use crate::models::Post;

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

pub async fn store(Valid(input): Valid<NewPost>) -> laravel::Result<Redirect> {
    let post = create!(Post { ..input }).await?;

    Ok(redirect!(show, &post))
}
```

### Action Layer

- **Responsibility:** express one domain operation that spans several steps or several callers.
- **Rules:**
  - An action is a plain `async fn` under `src/actions/`, grouped by domain as it grows
    (`src/actions/billing/`). No action struct, no action trait, no base class.
  - Extract an action when the operation is multi-step, is reused by a handler, job, workflow, or
    console command, or hides a domain rule behind one name. A single model write stays in the
    handler.
  - An action takes the values it needs (ids, a validated struct, a slice, a service reference)
    and returns a domain type or `laravel::Result<T>`. It MUST NOT take `Request`, `Page`,
    `Redirect`, or return an HTTP response.
  - An action MUST NOT perform authentication or authorization. The caller authorizes before it
    invokes the action; the action still enforces its own domain invariants.
  - An action may call models, services, and other actions. It MUST NOT call a handler.
- Example `src/actions/posts/publish.rs`:

```rust
use laravel::prelude::*;
use laravel::time::Timestamp;

use crate::models::Post;

pub async fn publish(post: &mut Post) -> laravel::Result<()> {
    if post.published_at.is_some() {
        return Ok(());
    }

    post.published_at = Some(Timestamp::now());

    post.update().await
}
```

### Model Layer

- **Responsibility:** define the table shape, relationships, constraints, and typed query surface.
- **Rules:**
  - A model is a `#[model]` struct. Fields declare the columns; typed column constants come from
    the macro (`Post::user_id`, `Post::published_at`).
  - Reusable filters are associated functions returning `db::Condition`, composed with `&`, `|`,
    and `!` (see `13-database.md`, Scopes).
  - Relationships are declared once and loaded explicitly with `with`.
  - A model's policy and factory MAY live beside it in `src/models/{model}.rs`, ordered model,
    policy, factory. Re-export them from `src/models/mod.rs`.
  - Models MUST NOT contain request handling, authorization, response construction, or a
    multi-step workflow.

### Service Layer (optional)

A service is legitimate when there is a real boundary or a shared long-lived collaborator: an
external API client, a payment gateway, a storage adapter, a clock. It is not a repository in
disguise.

- Put services in `src/services/`, named for the system they represent (`Stripe`, `Geocoder`).
- Register a long-lived service as a container singleton and inject it with `Inject<T>`.
- A service MAY expose a trait when more than one implementation genuinely exists (live and fake,
  two providers). A trait per model, or a generic manager wrapper, is forbidden.
- A service MUST NOT become the only place that talks to the database. Models and typed queries
  remain the data surface.

### Background and Durable Work

- A queued job lives in `src/jobs/` and derives `Queueable`; a `#[job]` impl holds `handle`.
- A workflow lives in `src/workflows/` when a process spans sleeps, waits, webhooks, or worker
  restarts; each step is recorded once and replayed with its stored result.
- Events and listeners live in `src/events/` and `src/listeners/`.
- A handler dispatches this work. It does not run a slow external call inline, and it does not
  execute a multi-day flow in the request.
- Reliability rules for jobs, workflows, and transactions live in `19-data-reliability.md`.

---

## File Structure

Follow the skeleton and organize by domain. Do not create a folder with no concrete occupant.

| Thing | Location |
| --- | --- |
| Routes and rate limiters | `src/routes/` (`web.rs`, `api.rs`, `channels.rs`), or `src/app.rs` for global limiters |
| Resource handlers | `src/http/handlers/` |
| Reusable HTTP middleware | `src/http/middleware/` |
| Custom validation rules | Inline in the handler file if used once; `src/rules.rs` or `src/rules/` if reused |
| Models, factories, policies | `src/models/` (policy and factory in the model's file) |
| Reusable domain actions | `src/actions/` (group by domain as it grows) |
| Queued jobs and job middleware | `src/jobs/` |
| Workflows | `src/workflows/` |
| Mailables | `src/mail/` |
| Notifications | `src/notifications.rs`, or `src/notifications/` when many |
| Events and listeners | `src/events/` and `src/listeners/` |
| Feature flags | `src/features.rs` |
| Console commands and schedule | `src/console/` (`src/console/mod.rs` for the schedule) |
| Container services and API clients | `src/services/` |
| Shared value objects, enums, custom errors, custom drivers | `src/support/` (by domain when needed) |
| Migrations | `database/migrations/` |
| Seeders | `database/seeders/` |
| Integration tests | `tests/` |
| Inertia pages | `resources/js/pages/` |

---

## Dependency Direction Rules

```
Route → Handler → Action → Model / typed query
Handler → Job / Workflow / Event / Mail (dispatch)
Job → Action / Model
Workflow step → Action / Model / Service
Action → Model / Service / Action
Model → (no application layer)
Service → Model / external system
```

Allowed:

- A handler delegates to an action, a model operation, a job dispatch, or a service call.
- An action composes models, services, and other actions.
- A job or workflow step reuses the same action the handler uses.
- A service owns an external system and may use models for its own persistence.

FORBIDDEN:

- Handler → raw SQL for a domain write that a model query can express.
- Model → handler, action, job, or response type.
- Action → `Request`, `Page`, `Redirect`, or `Response`.
- Action → handler.
- Service → handler.
- Any circular dependency between modules.
- Runtime lookup of a model, policy, handler, or action by string name. Everything is a concrete
  type or a `match`.

---

## Domain Organization

Organize by domain, not by technical type. A `posts` domain owns its handlers, model, policy,
factory, actions, and pages; a `billing` domain owns its own. Do not create `Controllers/`,
`Repositories/`, or `Managers/` folders.

- Start flat. Add a domain folder when a domain has several files, not in advance.
- Stop at the first name that says what the code does. `publish_post` is an action;
  `PostPublisher` is a wrapper.
- Generic `helpers`, `common`, and `utils` modules are forbidden. Shared behavior belongs to the
  type that owns it, or to a named module in `src/support/`.
- Cross-domain shared types (ids, money, pagination) live in `src/support/`, named for the concept.

---

## Routing Organization

- `src/routes/web.rs` holds browser routes: sessions, encrypted cookies, CSRF protection.
- `src/routes/api.rs` holds stateless routes under the `/api` prefix (configurable with
  `api_prefix`). No session, no CSRF check.
- `src/routes/` may split further (webhooks, admin) and register extra files in `src/app.rs`.
- Use `resource!(posts)` for the seven standard actions and list only the needed ones
  (`resource!(invoices::{index, show})`). Nest a resource in its parent's module when it only
  exists under that parent; call `shallow()` for shorter single-record URIs.
- A route is identified by its handler. Link with `route!` and `redirect!`, never with a route-name
  string. Renaming a handler then breaks every stale link at compile time.
- Apply shared middleware on the group, the specific action, or exclude one route with
  `without_middleware`. Details in `07-security.md` and `09-tools.md` (`route:list`).

---

## Middleware

- Middleware handles a request-wide concern: authentication, guest-only pages, throttling, body
  and upload limits, timeouts, CORS, CSRF, security headers, trusted proxies and hosts.
- Middleware MUST NOT decide whether the current user may modify a specific record. That decision
  belongs to the handler or form authorization via a policy, because it needs the record.
- Apply `Authenticate` to a group, not to every route by hand. Use `Authenticate::via::<Guard>()`
  for a stateless request guard.
- Keep middleware small. A middleware that grows domain logic is an action in disguise.

---

## Frontend Organization

The frontend is conditional: apply this section only when the project has an Inertia frontend.

- Pages live in `resources/js/pages/`, and the page name passed to `inertia::render` is the path
  without the extension: `inertia::render("Posts/Show", ...)` renders
  `resources/js/pages/Posts/Show.tsx`.
- A handler passes exactly the props the page declares. Shared props come from the Inertia
  middleware, not from every handler.
- Page components do not call the database, invent API shapes, or duplicate server rules. Details:
  `14-frontend.md` and `20-frontend-and-contracts.md`.

---

## Canonical Snippets

`12-project-specific/canonical-snippets.md` is the authoritative verbatim snippet bank. Copy the
nearest snippet and change identifiers and values. If a snippet and a rule disagree, the snippet
wins.

- Every snippet carries its evidence class: `[repo]`, `[docs 0.1.6]`, or `[declared]`.
- A shape that is absent from the installed guides is not invented. Read the crate source, or ask
  the operator, and record the outcome.
- The retired patterns section lists runtime shapes that have no counterpart and must not be
  reintroduced.

---

## Architectural Decisions

1. **Handlers are thin and resource-oriented.** A handler summarizes one HTTP exchange; steps live
   in actions.
2. **Actions are functions.** A multi-step or reused domain operation is a plain `async fn` under
   `src/actions/`, not a class hierarchy.
3. **No repository layer.** Typed model queries and scopes are the data surface. A repository trait
   that only forwards to a model is forbidden.
4. **Authorization is compile-checked.** Policies are structs with methods; checks pass the method
   itself, so a typo or a wrong model type fails at compile time.
5. **Validation happens before the handler body.** `Valid<T>` and `Query<T>` decode and validate
   input; an invalid request never reaches domain code.
6. **No runtime resolution.** No model, policy, handler, or action is looked up by a string.
   Concrete types and `match` replace name-based resolution.
7. **Forward-only migrations.** Schema changes are new migrations; applied migrations are never
   edited (see `13-database.md` and `19-data-reliability.md`).
8. **Container for collaborators, not for data.** Services and long-lived clients are injected.
   Models and queries are used directly.
9. **Domain-first folders.** New code goes where its domain lives; a new technical layer folder is
   not created.
10. **Frontend mirrors the backend contract.** Page names, props, and error shapes are derived from
    the handler, not guessed (`20-frontend-and-contracts.md`).

---

## Anti-Patterns

| Anti-pattern | Replace with |
| --- | --- |
| Fat handler with five model writes and an email | An action plus a dispatched job |
| `PostRepository` that forwards to `Post::query()` | A typed query or a scope |
| `Manager`/`Helper`/`Utils` module | A named module that owns the concept |
| Raw SQL assembled from user input | Typed query, or `db::query!` with bindings |
| Policy logic repeated as `if user.id == ...` in handlers | `#[policy]` and `authorize` |
| Business status stored as a loose string | A Rust enum with explicit transitions (`21-state-delivery-environment.md`) |
| Response type returned from an action | Domain type; the handler builds the response |
| A caught error silently discarded | Propagate, or report deliberately and record why |

---

Cross-references: data and schema `13-database.md`; naming `05-naming.md`; tests `06-testing.md`;
security and authorization `07-security.md`; toolchain `09-tools.md`; local reliability
`19-data-reliability.md`; frontend contract `20-frontend-and-contracts.md`.
