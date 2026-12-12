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
| Models, factories, policies | `src/models/` — one model per file; an enum that types a model column lives in that model's file, an input or value type lives in `src/support/` |
| Reusable domain actions | `src/actions/` — one public function per file, grouped by domain as it grows |
| Queued jobs and job middleware | `src/jobs/` |
| Workflows | `src/workflows/` |
| Mailables | `src/mail/` |
| Notifications | `src/notifications.rs` or `src/notifications/` |
| Events and listeners | `src/events/` and `src/listeners/` |
| Feature flags | `src/features.rs` |
| Console commands and schedule | `src/console/` — one command per file; `src/console/mod.rs` for the schedule |
| Container services and API clients | `src/services/` — one public method per file |
| Small pure functions | `src/support/` — one function per file, grouped by concern when there is more than one |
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
        providers.add(nanasmuda_laravel::NanasmudaServiceProvider);
    })
```

A package MUST NOT select the application's database driver. The application enables the driver on
its own `laravel-rust` dependency.

### 5.1 Dependency direction between packages

Package dependencies form a one-way graph: higher-level packages depend on lower-level packages,
never the reverse. A package's source, docs, tests, comments, and configuration MUST NOT name,
import, or link to any package that depends on it. That includes relative links to a consumer's
plan, agent file, or repository, and prose such as "used by `<consumer>`".

When a new abstraction is extracted while working on a higher-level package, the new package is
created below the caller and MUST NOT learn about that caller. The abstraction owns only its own
types and behavior; the consumer wires them together. If the lower-level package seems to need
knowledge of the consumer, the abstraction boundary is wrong: move that knowledge into the consumer
or introduce a neutral parameter, do not add a reverse reference.

Only the consumer names its dependencies. The consumer MAY list, import, and document the packages
it depends on; the dependency MUST stay silent about the consumer. This applies to single
repositories and to multi-repository package sets.

Packages follow the placement rules in section 1 and section 10. The template sample keeps one file
per capability; promote `src/http.rs` to `src/http/handlers/` and `src/http/middleware/` at the
second handler, and do the same for actions, services, and models. Promotion is not only a directory
move: split the source to the file granularity in section 10. A promoted directory holding one file
with several types keeps the original defect under a new path. In `src/models/` that means one model
per file; the enums that type a model's columns stay in the model's file instead of becoming files of
their own. Declare every new module in `src/lib.rs` and its parent `mod.rs`.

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

### 5.2 Task ownership and package orchestration

A dependency graph says who may call whom. It does not say where a task lives. Deriving a task's home
from a package's layer label (`domain`, `service`, `orchestration`) is a defect: two packages at
different depths can both orchestrate lower packages, and the task belongs to whichever one owns the
state it writes.

Source: operator decision 2026-12-12, recorded after a plan assigned order tasks to the top package
because that package "connects everything". This rule is organizational, not a `laravel-rust` API
contract.

Rules:

1. **Owner by invariant.** A task MUST live in the package that owns the state and invariants it
   mutates. A package MAY call any lower package it depends on to finish a task in its own domain: a
   checkout that charges cash, consumes stock, and grants points still belongs to the order package
   when the order state is what the task transitions.
2. **Composition, not absorption.** The single package that consumers depend on (the entry package)
   MUST own:
   - the public contract: DTOs, IDs, enums, error taxonomy, events, and read models;
   - tasks that span two or more sibling domains and belong to no single owner: onboarding, day
     close, cross-domain reports, reconciliation, and stocktake or adjustment;
   - the state those cross-domain tasks create, in tables prefixed with the entry package name: a
     day-close record, a stocktake session, a reconciliation run, a report snapshot, an onboarding
     run. The tables hold operational state and aggregates, never copies of a lower package's records;
   - composition of owner tasks into a longer flow, where each step calls the owner's API;
   - the transaction boundary, provider registration, configuration, migrations, and after-commit
     dispatch for those cross-domain tasks.
   It MUST NOT copy, wrap, or relocate a task whose state lives in a lower package, and MUST NOT
   duplicate that state in its own tables.
3. **No passthrough API.** The entry package MUST NOT expose a dependency's modules, types, or errors
   as its public API: no `pub use dependency::*`, no dependency type in a public field, parameter, or
   return type, and no public error variant that wraps a dependency error. Consumers see only the
   entry package's own contract; the entry package maps inputs and errors at the boundary.
4. **No god object.** If adding a task to the entry package would detach an invariant from the state
   that enforces it, the task stays below. An entry package that accumulates per-domain logic is a
   defect even when every call works.

Decision test for a task, applied in order:

| Question | If yes |
| --- | --- |
| Which package owns the state and invariants this task mutates? | Put the task there; every other package calls it. |
| Does the task need two or more sibling domains, with no single owner? | It belongs to the entry package. |
| Is it a read-only report or reconciliation across domains? | It belongs to the entry package. |
| Would moving it up separate the invariant from its state? | Do not move it; compose from above instead. |
| Is the only argument "the top package already connects everything"? | Not a reason. Reject it. |

Record the decision, with the owning state and the rejected alternative, in the project spec, plan, or
an ADR. A plan that assigns a task to a package by layer label is wrong until the owner question is
answered.

Prices, stock, recipes, shifts, and points stay with their packages. The entry package reports on
them and may keep its own operational records, such as a day-close status or a report snapshot, but
those tables never become a second source of truth for a lower domain. Its public API stays stable
while the packages below move, which is the reason for rule 3.

### 5.3 Consumer integration surface

A lower-level package often owns a record that a higher-level package must reference: a contact on an
order, a member on a loyalty entry, an outlet on a shift. Downward-only knowledge forbids the owner
from knowing the consumer, but silence is not integration: the consumer still needs a natural way to
attach its model to the owner's record.

The owner therefore publishes a consumer integration surface. The shape follows the permission-package
pattern: the owner ships a trait, and any consumer model opts in by implementing it. The trait refers
only to owner-owned types and conventions, never to a consumer type.

| Part | Purpose |
| --- | --- |
| Typed identifier | `ContactId`, `MemberId`, `OutletId`, and so on, so one consumer column cannot be confused with another ID. |
| Names | Table name, key column, and reference column exported as constants and documented once. |
| Reference trait | `HasContact`, `HasMembership`, `HasOutlet`, `HasLedgerAccount`, and so on, with the accessors the consumer implements. |
| Lookup helpers | Service methods such as `Contacts::for_owner`, `Loyalty::member_for`, and `Ledger::balance_for` that accept the trait. |
| Column fragment | An optional migration helper that adds the indexed reference column; it never adds a cross-package foreign-key constraint. |
| Events and batch reads | After-commit events the consumer listens to, plus `by_ids` or `for_owners` lookups for reports. |

Owner side:

```rust
pub struct ContactId(i64);

impl ContactId {
    pub fn new(value: i64) -> Self { Self(value) }
    pub fn get(self) -> i64 { self.0 }
}

pub trait HasContact {
    fn contact_id(&self) -> Option<ContactId>;
}

impl Contacts {
    pub async fn for_owner(&self, owner: &impl HasContact) -> SalakResult<Option<Contact>> {
        match owner.contact_id() {
            Some(id) => self.find(id.get()).await,
            None => Ok(None),
        }
    }
}
```

Consumer side:

```rust
use laravel::model::{BelongsTo, model};
use salakbali_laravel::{Contact, ContactId, HasContact};

#[model]
pub struct Order {
    pub id: i64,
    pub contact_id: Option<i64>,
    // ...
    #[belongs_to(foreign_key = "contact_id")]
    pub contact: BelongsTo<Option<Contact>>,
}

impl HasContact for Order {
    fn contact_id(&self) -> Option<ContactId> {
        self.contact_id.map(ContactId::new)
    }
}
```

Rules:

1. **Opt-in by the consumer.** The owner MUST NOT require a consumer to inherit from an owner type or
   to read the owner's tables. The consumer implements the trait on its own model and declares the
   relation with the owner's public model.
2. **Owner stays authoritative.** A lookup helper MUST call the owner's service. It MUST NOT copy the
   record or keep a second source of truth in the consumer.
3. **No reverse reference.** The trait, constants, docs, and tests MUST NOT mention a consumer package
   or model (section 5.1). A consumer-implemented trait is the allowed extension point; a concrete
   consumer name is a violation.
4. **One column convention.** The owner exports the reference column name and type; the consumer uses
   it verbatim. A cross-package reference is an opaque ID or stable key, never a database foreign key.
5. **Small surface.** Publish only the accessors, lookups, and events the consumer needs. Do not add a
   callback registry, observer object, or speculative hook; an after-commit event is the hook.
6. **Entry package composes.** The entry package may call the trait helpers while composing a flow,
   but it MUST NOT re-export the owner trait or expose the owner type in its own public API
   (section 5.2, rule 3).

Decision test: if a consumer cannot attach its model without importing the owner's table module or
knowing the owner's schema, the owner is missing an integration surface.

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
- Several models in one file under `src/models/`.
- A standalone file under `src/models/` for an enum, input DTO, or value object; the enum belongs in
  the model's file and the value type belongs in `src/support/`.
- Several unrelated functions in one `src/support/` file, or a `helpers.rs` that collects them.
- A module root (`lib.rs`, `mod.rs`) that accumulates domain operations instead of declaring modules
  and re-exporting.
- A passthrough module that republishes a dependency's API (`pub use dependency::*`) as the entry
  package's public surface.
- A task in the entry package that re-implements a state transition owned by a lower package.
- A new "orchestration" layer that pulls domain tasks upward because the top package connects the
  rest; orchestration is a relationship between packages, not a layer (section 5.2).
- A consumer type, consumer package name, or consumer test fixture inside a lower package's
  integration trait, constants, documentation, or tests (section 5.3).
- A cross-package database foreign key, cascade, or join that reads another package's table; use an
  opaque typed ID or stable key resolved through the owner's service (`13-database.md` section 5.1).
- A callback, observer, or hook registry in a dependency package in place of an after-commit event.
- A dependency integration trait or owner model re-exported from the entry package's public API.
- A second way to do a job that a sibling file already does one way.
- Unsolicited documentation files in the consumer repository.

## 9. Verification

- Can every new file be located from the table in section 1?
- Is every new module declared?
- Does `src/models/` hold one model per file, with no enum, input DTO, or value object as a file of
  its own?
- Does every other file hold exactly one implementation, per section 10.2?
- Does the handler stay within the four-step shape?
- Do dependencies point in the allowed direction?
- Does every task live in the package that owns the state it mutates (section 5.2)?
- Does the entry package's public API stay free of dependency modules, types, and errors?
- Does every record a consumer references have a typed identifier, an exported reference column
  convention, a `Has*` trait, and a lookup on the owner service (section 5.3)?
- Does the owner package stay free of consumer names and copied consumer state?
- Is the owner's integration trait kept out of the entry package's public API?
- Do cross-domain reports aggregate without writing another package's state?

## 10. Directory DNA (placement by purpose and file granularity)

Placement is part of the architecture, not a preference: every file lives in the directory that
matches its responsibility from section 1. Paths that do not exist yet are created with the first
file that belongs there.

### 10.1 Directory rules

- One responsibility per directory. Do not put mixed modules in the `src/` root or in a generic
  `common`, `misc`, or `tmp` module.
- Group by domain inside a layer once a second domain exists (`src/actions/publishing/…`,
  `src/http/handlers/billing/…`).
- A new directory is allowed only when a real responsibility has no existing home; add it to the
  table in section 1 in the same change.
- `src/support/` and `src/helpers/` hold small pure functions, split per file, plus the input and
  value types the application accepts. They are not collected into one module. Catch-all modules that
  mix unrelated helpers, common utilities, or utils remain forbidden.
- A file that fits no row is a design question, not a reason to create `common/`.

### 10.2 File granularity

One implementation per file. A growing file is a misplaced directory, not a style choice.

| Directory | One file holds | File name |
| --- | --- | --- |
| `src/models/` | one model, plus the enums that type its columns and its inherent `impl` blocks | the model in snake_case (`stock_movement.rs`) |
| `src/actions/` | one public function | the function (`publish_post.rs`) |
| `src/console/` | one `#[command]` function | the command verb (`expire.rs`) |
| `src/support/` | one small pure function, or one input/value type under `types/` | the function (`normalize_sku.rs`) |
| `src/services/` | one public method | the method (`charge.rs`) |
| module roots | declarations, re-exports, and at most one type with its constructor | `mod.rs`, `lib.rs` |

- Only a model stands alone as a file in `src/models/`. A second model starts a new file. An enum
  that types a model column lives in that model's file; an input DTO or value object belongs in
  `src/support/`, not `src/models/`.
- A second public function in `actions/` or `support/`, or a second command in `console/`, starts a
  new file. Do not append to a growing file.
- A private helper used by one caller stays in that caller's file. A helper shared by several
  callers gets its own file, named after the helper.
- `mod.rs` and `lib.rs` declare modules and re-export. They hold no domain operations.
- Group by concern at the directory level, not inside a file: `src/support/stock/normalize_sku.rs`
  and `src/support/stock/normalize_location.rs` are two files in one concern directory.
- Declare every new module in `lib.rs` and its parent `mod.rs`; an undeclared module is not
  compiled and its attributes never run.

### 10.3 Canonical package tree

```text
src/
├── lib.rs                 module declarations and re-exports
├── provider.rs
├── config.rs
├── error.rs
├── models/
│   ├── mod.rs             declarations and re-exports
│   ├── <model>.rs         one model each, with the enums that type its columns
│   └── ...
├── actions/
│   └── <domain>/
│       └── <verb_noun>.rs one public function each
├── console/
│   ├── mod.rs             schedule and command registration
│   └── <command>.rs       one command each
├── services/
│   └── <service>/
│       ├── mod.rs         type and constructor
│       └── <method>.rs    one public method each
└── support/
    ├── <concern>/
    │   └── <function>.rs  one pure function each
    └── types/
        └── <type>.rs      input and value types, never models
```

Record the realised tree in the package's own `docs/` directory (one architecture page) once the
package ships more than the sample domain, and update it in the same change that moves a file.
