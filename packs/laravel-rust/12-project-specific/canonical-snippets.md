# 12 — Canonical Snippets

Verbatim examples for the patterns this pack requires. Copy the structure and signatures, then check
the API against the documented for the installed `laravel-rust` version.

## How to use this bank

- Every snippet is copied from the source named beside it. Do not paraphrase a snippet when matching
  style; the snippet wins over prose.
- These are docs-derived examples (class 2). Confidence is WEAK until the consumer project confirms
  them against its installed version.
- The skeleton was captured at `laravel-rust` 0.3; the package template pins `laravel-rust` 0.1.6.
- If a snippet uses an API the installed version does not have, follow the installed docs and record
  the deviation in a project-specific module.

## A. Model with relationships

Source: https://github.com/laravel/rust/blob/0.x/.agents/skills/database-and-models/SKILL.md

```rust
// src/models/post.rs
use laravel::model::{BelongsTo, HasMany, model};
use laravel::time::Timestamp;

use crate::models::{Comment, User};

#[model]
pub struct Post {
    pub id: u64,
    pub user_id: u64,
    pub title: String,
    pub body: String,
    #[default]
    pub votes: i64,
    pub published_at: Option<Timestamp>,
    pub created_at: Timestamp,
    pub updated_at: Timestamp,

    #[belongs_to]
    pub user: BelongsTo<User>,
    #[has_many]
    pub comments: HasMany<Comment>,
}
```

## B. Forward-only migration

Source: https://github.com/laravel/rust/blob/0.x/.agents/skills/database-and-models/SKILL.md

```rust
// database/migrations/2026_10_27_143000_create_posts_table.rs
use laravel::db::AnyTransaction;

pub async fn migrate(tx: &mut AnyTransaction<'_>) -> laravel::Result<()> {
    tx.schema()
        .create("posts", |table| {
            table.id();
            table.foreign_id("user_id").constrained().cascade_on_delete();
            table.string("title");
            table.text("body");
            table.integer("votes").default(0);
            table.timestamp("published_at").nullable();
            table.timestamps();

            table.index(["user_id", "published_at"]);
        })
        .await
}
```

## C. Policy beside the model

Source: https://github.com/laravel/rust/blob/0.x/.agents/skills/auth-and-authorization/SKILL.md

```rust
// src/models/post.rs (alongside Post and PostFactory)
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

## D. Typed input, query filters, and handler

Source: https://github.com/laravel/rust/blob/0.x/.agents/skills/validation-and-input/SKILL.md

```rust
use laravel::model::create;
use laravel::prelude::*;

use crate::models::{Post, User};

#[laravel::input(fills = Post)]
#[validate(authenticated)]
pub struct StorePost {
    #[validate(required, max_length(255), unique(Post::title))]
    pub title: String,
    #[validate(required)]
    pub body: String,
}

#[laravel::query]
pub struct PostFilters {
    pub search: Option<String>,
    #[default = 1]
    #[validate(min_value(1))]
    pub page: u32,
}

pub async fn store(
    Authenticated(user): Authenticated<User>,
    Valid(form): Valid<StorePost>,
) -> laravel::Result<Redirect> {
    let post = create!(Post { user: &user, ..form }).await?;

    Ok(redirect!(show, &post))
}
```

## E. Thin resource handler

Source: https://github.com/laravel/rust/blob/0.x/.agents/skills/writing-laravel-rust-apps/SKILL.md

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

## F. Action function

Source: https://github.com/laravel/rust/blob/0.x/.agents/skills/writing-laravel-rust-apps/SKILL.md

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

## G. Queued job

Source: https://github.com/laravel/rust/blob/0.x/.agents/skills/queues-and-workflows/SKILL.md

```rust
// src/jobs/process_podcast.rs
use laravel::queue::{Queueable, job};

use crate::models::Podcast;

#[derive(Queueable)]
pub struct ProcessPodcast {
    pub podcast_id: u64,
}

#[job]
impl ProcessPodcast {
    pub async fn handle(self) -> laravel::Result<()> {
        let podcast = Podcast::find_or_fail(self.podcast_id).await?;

        // Process the podcast...
        let _ = podcast;

        Ok(())
    }
}
```

## H. HTTP feature test with fakes

Source: https://github.com/laravel/rust/blob/0.x/.agents/skills/testing-laravel-rust-apps/SKILL.md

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

## I. Package views, assets, and routes

Source: https://github.com/sarvamel/everything-laravel-rust/blob/main/docs/usage.md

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

## J. Package command with container injection

Source: https://github.com/sarvamel/everything-laravel-rust/blob/main/docs/usage.md

```rust
#[command("everything:greet")]
pub async fn greet(
    #[arg(long)]
    name: Option<String>,
    greeting: Inject<Greeting>,
    console: &mut Console,
) -> laravel::Result<()> {
    let message = greeting.for_name(name.as_deref())?;

    console.line(message.as_str());

    Ok(())
}
```

## K. Package configuration and singleton

Source: https://github.com/sarvamel/everything-laravel-rust/blob/main/docs/usage.md

```rust
#[derive(Clone, Debug, Section)]
pub struct EverythingConfig {
    #[env("EVERYTHING_GREETING", default = "Hello from everything")]
    pub greeting: String,
}

#[singleton]
async fn greeting(config: Section<EverythingConfig>) -> laravel::Result<Greeting> {
    Ok(Greeting::new(config.greeting.clone()))
}
```

## Do not copy these patterns

These are forbidden in this pack; they are listed so a reviewer can recognize them.

| Pattern | Why | Canonical alternative |
| --- | --- | --- |
| `Json<T>`, `Form<T>`, or `Query<T>` from Axum for Laravel input | Skips Laravel error handling | `Valid<T>` for bodies, Laravel `Query<T>` for query strings |
| `let _ = mail::fake();` | Drops the guard and disables the fake | `let mail = mail::fake();` |
| `tokio::time::sleep` inside a workflow | Breaks deterministic replay | Workflow sleep or wait |
| Custom `publish`/`archive` verb on a resource handler | Unpredictable handler modules | Sub-resource handler module |
| Lazy-loaded relationship assumption | Relationships are not lazy-loaded | `.with(...)` or an explicit query |
| `f64` for money | Representation error | `laravel::numeric::Decimal` |
| Editing a shipped migration | No rollback path | New forward migration |

Anchors: skills `validation-and-input`, `testing-laravel-rust-apps`, `queues-and-workflows`,
`writing-laravel-rust-apps`, `database-and-models` at
https://github.com/laravel/rust/tree/0.x/.agents/skills
