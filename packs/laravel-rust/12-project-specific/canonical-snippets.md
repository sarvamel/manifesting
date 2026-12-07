# CANONICAL SNIPPETS: LARAVEL FOR RUST

Full pack bank. Target version: `laravel-rust` 0.1.6. Guides accessed 2026-12-07.

This bank holds verbatim Rust snippets that define the code shape of a Laravel for Rust
application. Prose yields to the snippet when the two disagree.

## Usage Rules

1. Read the guides bundled with the installed `laravel-rust` version before using an API. Never
   infer a Laravel for Rust API from another framework or from a language port.
2. Copy and adapt, never paraphrase: copy the nearest snippet and change only identifiers and
   values.
3. Every entry names its evidence and its confidence:
   - `[repo]` verbatim from a real application file. Highest confidence.
   - `[docs 0.1.6]` verbatim from the guides bundled with `laravel-rust` 0.1.6. Evidence of the
     framework contract, not of a project convention.
   - `[declared]` operator convention with no framework support and no implementation anchor yet.
     Treat it as a rule only after the project accepts it.
4. If a snippet and a rule disagree, the snippet wins.
5. If an API is absent from the installed guides, stop and read the crate source. Do not guess.
6. Truncated snippets carry `// …`, and the omission is deliberate.
7. Version drift invalidates anchors. When the lockfile moves past 0.1.6, re-ground every
   `[docs]` snippet before trusting it.
8. A `[repo]` anchor from an application that pins an older version is used only when the
   construct is confirmed identical in the pinned guides, and the older version is named.

## 1. Migration

`[docs 0.1.6]` Migrations guide, "Migration structure".

```rust
// database/migrations/2026_10_27_143000_create_posts_table.rs
use laravel::db::AnyTransaction;

pub async fn migrate(tx: &mut AnyTransaction<'_>) -> laravel::Result<()> {
    tx.schema()
        .create("posts", |table| {
            table.id();
            table.foreign_id("user_id").constrained().cascade_on_delete();
            table.string("title");
            table.timestamp("published_at").nullable();
            table.timestamps();

            table.index(["user_id", "published_at"]);
        })
        .await
}
```

`[repo]` `halo database/migrations/0001_01_01_000000_create_users_table.rs:1`
(pins 0.1.5; the schema builder API is unchanged in 0.1.6):

```rust
use laravel::db::AnyTransaction;

pub async fn migrate(tx: &mut AnyTransaction<'_>) -> laravel::Result<()> {
    tx.schema()
        .create("users", |table| {
            table.id();
            table.string("name");
            table.string("email").unique();
            table.timestamp("email_verified_at").nullable();
            table.string("password");
            table.remember_token();
            table.timestamps();
        })
        .await?;

    tx.schema()
        .create("sessions", |table| {
            table.string("id").primary();
            table.big_integer("user_id").nullable().index();
            table.string("ip_address").length(45).nullable();
            table.text("user_agent").nullable();
            table.long_text("payload");
            table.timestamp("last_activity").index();
        })
        .await
}
```

Rules that follow from the shape:

- `migrate` takes `&mut AnyTransaction<'_>` so the migration and its bookkeeping share one
  transaction.
- The function name is fixed. There is no `up` and no `down`.
- `create` takes a table name and a blueprint closure; the closure returns nothing.
- Indexes that belong to the column are declared inside the same `create` call.

## 2. Model and Factory

`[repo]` `halo src/models/user.rs:1` (pins 0.1.5; the model and factory API is unchanged in
0.1.6):

```rust
use laravel::auth::{Authenticatable, RememberToken};
use laravel::hash::PasswordHash;
use laravel::model::{Faker, IntoCreate, create, factory, model};
use laravel::time::Timestamp;

#[model]
#[derive(Authenticatable)]
pub struct User {
    pub id: u64,
    pub name: String,
    pub email: String,
    pub email_verified_at: Option<Timestamp>,
    #[serde(skip)]
    pub password: PasswordHash,
    #[serde(skip)]
    pub remember_token: Option<RememberToken>,
    pub created_at: Timestamp,
    pub updated_at: Timestamp,
}

#[factory(User)]
pub struct UserFactory;

impl UserFactory {
    fn definition(fake: &mut Faker) -> impl IntoCreate<User> {
        create!(User {
            name: fake.name(),
            email: fake.unique().email(),
            email_verified_at: laravel::now(),
            password: "password",
        })
    }

    pub fn unverified(self) -> Self {
        self.state(|user, _| user.email_verified_at(None::<Timestamp>))
    }
}
```

`[docs 0.1.6]` Models guide, "Defining fields":

```rust
use std::net::IpAddr;

use laravel::model::model;
use laravel::numeric::Decimal;
use laravel::str::Uuid;
use laravel::time::{Timestamp, civil::Date};

#[model]
pub struct Invoice {
    pub id: Uuid,
    pub number: String,
    pub subtotal: Decimal,
    #[default]
    pub paid: bool,
    pub due_on: Option<Date>,
    pub billed_from: Option<IpAddr>,
    pub created_at: Timestamp,
    pub updated_at: Timestamp,
}
```

Rules that follow from the shape:

- `#[model]` supplies `Clone`, `Debug`, and `Serialize`; deriving them again is redundant.
- A nullable column is `Option<T>`; a database default is `#[default]`.
- A secret is `#[serde(skip)]`. `PasswordHash`, `RememberToken`, and `Encrypted<T>` are rejected
  at compile time without it.
- A factory lives beside its model, and `definition` must supply every required column.

## 3. Typed Query and Scope

`[docs 0.1.6]` Models guide, "Filtering with typed columns".

```rust
let posts = Post::query()
    .filter(Post::user_id.eq(user.id))
    .filter(Post::votes.ge(10))
    .filter(Post::published_at.is_not_null())
    .get()
    .await?;
```

`[docs 0.1.6]` Models guide, "Scopes".

```rust
use laravel::db::Condition;

impl Post {
    pub fn popular() -> Condition {
        Post::votes.gt(100)
    }

    pub fn is_published() -> Condition {
        Post::published_at.is_not_null()
    }
}

let posts = Post::query()
    .filter(Post::popular() & Post::is_published())
    .get()
    .await?;
```

Rules that follow from the shape:

- A `#[model]` field produces a typed column constant. Compare a column against its own type only
  and let the compiler reject the rest.
- A reusable filter is an associated function returning `db::Condition`, not a repository method.
- Conditions compose with `&`, `|`, and `!`.

## 4. Eager Loading

`[docs 0.1.6]` Model Relationships guide, "Eager loading" and "Nested eager loading".

```rust
let posts = Post::query().with(Post::user).get().await?;

let users = User::query()
    .with(User::posts.with((Post::comments, Post::tags)))
    .get()
    .await?;
```

Rules that follow from the shape:

- A relationship field is unloaded until `with` asks for it.
- A tuple loads several relationships; each one costs one query, not one per row.
- Nested relationships chain `with` on the relationship descriptor.

## 5. Transaction

`[docs 0.1.6]` Database guide, "Transactions".

```rust
let order_id: i64 = db::transaction(async |tx| {
    let order_id = db::query!(
        tx,
        "INSERT INTO orders (user_id, total) VALUES ({user_id}, {total}) RETURNING id"
    )
        .insert_returning_id()
        .await?
        .expect("inserted order ID");

    db::query!(tx, "INSERT INTO order_items (order_id, sku) VALUES ({order_id}, {sku})")
        .insert()
        .await?;

    Ok(order_id)
})
.await?;
```

Rules that follow from the shape:

- The closure returns `Ok` to commit and `Err` to roll back.
- The closure may return a value, and `db::transaction` returns it after the commit.
- Every query on the connection joins the transaction, whether or not it receives `tx`.
- Work that must happen after the commit is registered with `db::after_commit`.

## 6. Seeder

`[docs 0.1.6]` Seeding guide, "Writing seeders".

```rust
use laravel::db::seeder;
use laravel::model::row;

use crate::models::Role;

#[seeder]
pub async fn roles() -> laravel::Result<()> {
    let roles = ["admin", "editor", "viewer"].map(|name| row!(Role { name }));

    Role::upsert(roles, [Role::name], [Role::name]).await?;

    Ok(())
}
```

Rules that follow from the shape:

- A seeder is an annotated async function returning `laravel::Result<()>`; its name is the
  command name.
- `upsert` matches on the unique columns and updates only the listed columns, so a second run
  changes nothing.
- A seeder writes rows. Schema belongs in a migration.

## 7. Resource Handler

`[docs 0.1.6]` Handlers and Routing guides, "Resource routes".

```rust
// src/http/handlers/posts.rs
use laravel::inertia::{self, Page, props};
use laravel::model::create;
use laravel::prelude::*;

use crate::models::Post;

pub async fn index() -> laravel::Result<Page> {
    let posts = Post::query().latest(Post::created_at).get().await?;

    Ok(inertia::render("Posts/Index", props! { posts }))
}

pub async fn show(post: Post) -> laravel::Result<Page> {
    Ok(inertia::render("Posts/Show", props! { post }))
}

pub async fn store(Valid(input): Valid<NewPost>) -> laravel::Result<Redirect> {
    let post = create!(Post { ..input }).await?;

    Ok(redirect!(show, &post))
}
```

```rust
// src/routes/web.rs
use laravel::routing::resource;

use crate::http::handlers::posts;

pub fn routes(route: &mut Router) {
    resource!(posts);
}
```

Rules that follow from the shape:

- A handler is an async function returning `laravel::Result<T>`. It receives extractors as
  arguments, not a request object it reads by hand.
- `resource!(posts)` maps the seven standard action names to the seven REST routes. A module
  without `create` or `edit` registers the rest only.
- A model argument is resolved from the route parameter and responds `404` when absent.
- A handler links with `redirect!`/`route!` by handler, never by a route-name string.

## 8. Validated Input and Query Filters

`[docs 0.1.6]` Validation and Requests guides, "Typed validated input" and "Query string input".

```rust
use laravel::prelude::*;

#[laravel::input(fills = Post)]
#[validate(authenticated)]
pub struct NewPost {
    #[validate(required, max_length(255))]
    pub title: String,
    #[validate(required)]
    pub body: String,
}
```

```rust
#[laravel::query]
pub struct PostFilters {
    #[default]
    q: String,
    #[default = 1]
    #[validate(min_value(1))]
    page: u32,
    status: Option<Status>,
}
```

Rules that follow from the shape:

- A request type states who may submit it: `anyone`, `authenticated`, or `authorize(...)`. A type
  without one does not compile.
- `Valid<T>` and `Request` both read the body; a handler takes at most one of them, last.
  `Query<T>` reads only the query string and may appear anywhere.
- `fills = Model` binds the validated struct to the model's write surface.
- `#[laravel::query]` is lenient for fields with a fallback; a required field (no `Option`, no
  `#[default]`) rejects a missing value with `400`.

## 9. Policy and Authorization

`[docs 0.1.6]` Authorization guide, "Writing policies" and "Checking abilities".

```rust
use laravel::auth::policy;

use crate::models::{Post, User};

pub struct PostPolicy;

#[policy]
impl PostPolicy {
    pub fn update(user: &User, post: &Post) -> bool {
        user.id == post.user_id
    }

    pub fn delete(user: &User, post: &Post) -> bool {
        user.id == post.user_id
    }
}
```

```rust
use laravel::auth::Authenticated;
use laravel::inertia::{self, Page, props};
use laravel::prelude::*;

pub async fn edit(user: Authenticated<User>, post: Post) -> laravel::Result<Page> {
    user.authorize(PostPolicy::update, &post).await?;

    Ok(inertia::render("Posts/Edit", props! { post }))
}

pub async fn show(user: Authenticated<User>, post: Post) -> laravel::Result<Page> {
    let can_delete = user.can(PostPolicy::delete, &post).await?;

    Ok(inertia::render("Posts/Show", props! { post, canDelete: can_delete }))
}
```

Rules that follow from the shape:

- Every function in a `#[policy]` block becomes an ability. Put a shared helper in a separate
  `impl` block without the attribute.
- `authorize` returns an error that `?` propagates; `can` returns a `bool`.
- A form can delegate to a policy with
  `#[validate(authorize(PostPolicy::update, route("post")))]`.

## 10. Testing

`[docs 0.1.6]` Testing guide, "Writing tests" and "Acting as a user".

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

    app.assert_database_has("posts", json!({ "title": "Hello" })).await;

    Ok(())
}
```

```rust
use laravel::testing::prelude::*;

#[laravel::test]
fn titles_become_slugs() {
    assert_eq!("Laravel Is Here!".slug(), "laravel-is-here");
}
```

Rules that follow from the shape:

- `#[laravel::test]` marks a test. An `Application` parameter boots a fresh application that runs
  inside the test; no parameter makes it a unit test.
- `refresh_database()` in `src/testing.rs` gives each test an isolated database copy.
- Use `form` for web/Inertia routes and `json` for API routes.
- A fake guard stays active only while bound: `let mail = mail::fake();`.
- Assert Inertia pages with
  `.assert_inertia().component("Posts/Show").has("post").missing("post.password")`.

## 11. Job and Queue

`[docs 0.1.6]` Queues guide, "Creating jobs", "Dispatching jobs", and "Retries and timeouts".

```rust
// src/jobs/process_podcast.rs
use laravel::prelude::*;
use laravel::queue::{Queueable, job};

use crate::models::Podcast;

#[derive(Queueable)]
pub struct ProcessPodcast {
    pub podcast_id: i64,
}

#[job(tries = 3, backoff = 30.seconds())]
impl ProcessPodcast {
    async fn handle(self) -> laravel::Result<()> {
        let podcast = Podcast::find_or_fail(self.podcast_id).await?;

        // Process the uploaded podcast...

        Ok(())
    }

    async fn failed(self, error: &laravel::Error) -> laravel::Result<()> {
        tracing::error!(podcast_id = self.podcast_id, %error, "podcast processing failed");

        Ok(())
    }
}
```

```rust
ProcessPodcast { podcast_id }.dispatch().await?;
```

Rules that follow from the shape:

- A job is a `Queueable` struct plus a `#[job]` impl with `handle(self)`. It is discovered
  automatically; there is no registry.
- `tries`, `backoff`, `timeout`, and `retry_for` set the retry contract. The default is one
  attempt.
- A permanently failed job is written to `failed_jobs`. The `failed` hook cleans up partial work.
- A job inside `db::transaction` is pushed after commit. Jobs in a chain must be idempotent.

## 12. Workflow

`[docs 0.1.6]` Workflows guide, "Defining workflows" and "Starting runs".

```rust
// src/workflows/onboard_user.rs
use laravel::queue::Queueable;
use laravel::workflow::{Run, workflow};

#[derive(Queueable)]
pub struct OnboardUser {
    pub user_id: i64,
}

#[workflow(name = "users.onboard")]
impl OnboardUser {
    async fn handle(self, run: &Run) -> laravel::Result<()> {
        run.step("create workspace", self.create_workspace()).await?;
        run.step("send welcome email", self.send_welcome()).await?;

        Ok(())
    }
}
```

```rust
OnboardUser { user_id: user.id }.start().await?;
```

Rules that follow from the shape:

- A workflow is a `Queueable` struct plus a `#[workflow]` impl. `start` replaces a job's
  `dispatch`.
- Each `run.step(name, work)` runs once per run and replays its stored result. Step names are
  unique within a run.
- Assign an explicit `name` before deploying, or renaming the struct orphans in-flight runs.
- `.unique(key)` returns the existing run instead of starting a duplicate.

## 13. Mail and Notifications

`[docs 0.1.6]` Mail guide, "Writing mailables" and "Sending mail".

```rust
use laravel::mail;
use laravel::mail::Mailable;

#[derive(Mailable)]
#[mail(subject = "Your order has shipped")]
pub struct OrderShipped {
    pub order: Order,
    pub url: String,
}

mail::to(&order.user).queue(OrderShipped::new(order)?).await?;
```

`[docs 0.1.6]` Notifications guide, "Writing notifications" and "Sending notifications".

```rust
use laravel::mail::Mailable;
use laravel::notification;

pub struct InvoicePaid {
    pub invoice: Invoice,
}

#[notification]
impl InvoicePaid {
    fn mail(&self, user: &User) -> impl Mailable {
        InvoicePaidEmail { name: user.name.clone(), invoice_id: self.invoice.id }
    }
}

notification::to(&invoice.user)
    .queue(InvoicePaid { invoice: invoice.clone() })
    .await?;
```

Rules that follow from the shape:

- A mailable derives `Mailable`; its view name is the struct name in kebab case. `queue` is the
  default from a handler.
- A notification struct pairs with `#[notification]`; each channel method is synchronous and takes
  the notifiable.
- Both take ownership. Clone a value you still need after sending.

## 14. Events and Listeners

`[docs 0.1.6]` Events guide, "Defining events", "Defining listeners", and "Dispatching events".

```rust
use laravel::event::Event;

#[derive(Event)]
pub struct OrderPlaced {
    pub order_id: i64,
    pub email: String,
    pub total: i64,
}
```

```rust
use laravel::event::{Event, listener};
use laravel::mail;

use crate::events::OrderPlaced;
use crate::mail::OrderReceipt;

#[listener]
pub async fn send_receipt(event: Event<OrderPlaced>) -> laravel::Result<()> {
    mail::to(&event.email)
        .send(OrderReceipt { order_id: event.order_id })
        .await?;

    Ok(())
}
```

```rust
OrderPlaced { order_id: order.id, email: user.email.clone(), total }
    .dispatch()
    .await?;
```

Rules that follow from the shape:

- An event derives `Event` and stores owned values.
- A listener is a `#[listener]` async function whose first parameter is `Event<T>`.
- Do not also pass a `#[listener]` function to `events.listen`, or it runs twice.

## 15. Errors

`[docs 0.1.6]` Errors guide, "Aborting" and "Defining your own errors".

```rust
pub async fn show(Params(id): Params<i64>) -> laravel::Result<Json<User>> {
    let user = User::find_or_fail(id).await?;

    Ok(Json(user))
}
```

```rust
laravel::abort!(404);
laravel::abort!(409, "The name `{}` is taken.", user.name);
```

```rust
use laravel::errors::Status;

#[derive(Debug, thiserror::Error, Status)]
#[status(409)]
#[error("This time slot is already booked")]
pub struct BookingConflict;
```

Rules that follow from the shape:

- A handler returns `laravel::Result<T>` and propagates with `?`.
- `abort!` returns immediately with a status. `or_abort(404)` turns `Option::None` into a `404`.
- A custom error implements `std::error::Error`; derive `Status` to attach an HTTP status.
- `abort_with` returns its message to the client. A plain failure shows `"Server Error"` outside
  debug mode.

## 16. Rate Limiting and Signed URLs

`[docs 0.1.6]` Rate Limiting guide, "Throttling routes" and "Limiting your own code".

```rust
use laravel::http::middleware::Throttle;

route
    .post("/messages", messages::store)
    .middleware(Throttle::per_minute(60).bucket("messages"));
```

```rust
use laravel::rate_limit::{self, Limit};

rate_limit::attempt(&format!("messages:{}", user.id), Limit::per_minute(5)).await??;
```

`[docs 0.1.6]` URLs guide, "Signed URLs" and "Validating signed route requests".

```rust
use laravel::http::middleware::ValidateSignature;
use laravel::prelude::*;
use laravel::url;

let url = url::temporary_signed_route(invoices::download, 30.minutes(), 42)?;

route
    .get("/unsubscribe/{user}", newsletter::unsubscribe)
    .middleware(ValidateSignature);
```

Rules that follow from the shape:

- `Throttle` counts per client (user id or IP). `bucket` isolates a counter; `global` shares one.
- Attach `Throttle` after `Authenticate`, so it keys by user.
- A signed URL is verified by `ValidateSignature`; the signature covers the URL, not the body.

## 17. File Uploads

`[docs 0.1.6]` Filesystem guide, "File uploads" and Validation guide, "Files".

```rust
use laravel::http::UploadedFile;
use laravel::prelude::*;

#[laravel::input]
#[validate(authenticated)]
pub struct UpdateAvatar {
    #[validate(required, image, max_kilobytes(2048))]
    avatar: UploadedFile,
}

pub async fn update(Valid(form): Valid<UpdateAvatar>) -> laravel::Result<Redirect> {
    form.avatar.store("avatars").disk("public").await?;

    Ok(Redirect::back())
}
```

Rules that follow from the shape:

- `image` and `mimes` inspect contents, not the client filename. Enforce `max_kilobytes`.
- `store` derives a random name and a content-based extension.
- Never pass `client_name` to `store_as`; a user could overwrite another user's file.

## 18. Console Command

`[docs 0.1.6]` Console guide, "Writing commands".

```rust
use laravel::console::{Console, command};
use laravel::model::update;

use crate::models::Post;

/// Publish a draft post.
#[command("posts:publish")]
pub async fn publish_post(
    /// The ID of the post to publish.
    id: i64,
    /// Publish the post again if it's already published.
    #[arg(long)]
    force: bool,
    console: &mut Console,
) -> laravel::Result<()> {
    let mut post = Post::find_or_fail(id).await?;

    if post.published_at.is_some() && !force {
        console.info(format!("Post `{id}` is already published."));

        return Ok(());
    }

    update!(post { published_at: laravel::now() }).await?;

    console.success(format!("Post `{id}` published."));

    Ok(())
}
```

Rules that follow from the shape:

- A command is a `#[command("name")]` async function; its parameters are parsed by clap.
- Doc comments become the command and argument help.
- Run it as `laravel posts:publish 42 --force`.

## 19. Frontend Page (Inertia React)

`[docs 0.1.6]` Inertia guide, "Forms" and "Links and prefetching".

```tsx
import { useForm } from "@inertiajs/react";

export default function CreatePost() {
    const { data, setData, post, processing, errors } = useForm({
        title: "",
        body: "",
    });

    function submit(event: React.FormEvent) {
        event.preventDefault();
        post("/posts");
    }

    return (
        <form onSubmit={submit}>
            <label htmlFor="title">Title</label>
            <input
                id="title"
                type="text"
                value={data.title}
                onChange={(event) => setData("title", event.target.value)}
            />
            {errors.title && <p role="alert">{errors.title}</p>}

            <button type="submit" disabled={processing}>
                Publish
            </button>
        </form>
    );
}
```

```tsx
import { Link } from "@inertiajs/react";

<Link href="/posts/1">View post</Link>
<Link href="/logout" method="post" as="button">Log out</Link>
```

Rules that follow from the shape:

- A page lives in `resources/js/pages/`; `"Posts/Show"` renders `Posts/Show.tsx`.
- Submit through Inertia, not raw `fetch`, so redirects and validation errors are handled.
- Disable the submit button while `processing`; show `errors` next to the field.
- Use `<Link>` for internal navigation and `as="button"` for a non-`GET` link.

## 20. Shared Inertia Data

`[docs 0.1.6]` Inertia guide, "Shared data".

```rust
use laravel::inertia::{self, Props, props};
use laravel::prelude::*;
use serde_json::json;

use crate::models::User;

impl inertia::Middleware for HandleInertiaRequests {
    async fn share(&self, request: &Request) -> laravel::Result<Props> {
        let user: Option<User> = request.user().await?;

        Ok(props! {
            auth => json!({ "user": user }),
        })
    }
}
```

Rules that follow from the shape:

- Data needed on every page is shared once, not passed from each handler.
- `share` runs before the handler, so redirect after login or logout so the next page sees the
  updated user.
- Keep shared props lean; every response carries them.

## 21. Retired Patterns

These runtime shapes have no place in a Laravel for Rust application:

- **Model lookup by name.** No resolving a model, repository, or handler from a string. Use a
  concrete type, an enum, or a `match`.
- **Repository shell.** A struct that works because a base class infers its model from its name
  has no counterpart. Use typed queries or an action function.
- **Mocking internals by name.** No swapping a collaborator by class name. Use a fake subsystem,
  a trait seam, or an HTTP feature test.
- **Dynamic attributes.** No attribute bag and no magic accessor. Every field is declared on the
  struct, and an unknown field fails at compile time.
- **Unchecked payload spread.** No spreading a raw request map into a model. A fill struct bounds
  the write.
- **`unwrap()` in a request path.** Return `laravel::Result` and use `?`.
- **String-built SQL.** No interpolated user input. Bind values and allow-list sort columns.
- **Recovering a deleted row from a hidden default.** No global soft-delete scope exists; if the
  project filters deleted rows, the filter is named at the call site.
- **Client-side route helper.** No bundled client route function. The handler passes URLs or IDs
  as typed props.
