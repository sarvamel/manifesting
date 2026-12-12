# 13 — Database

Scope: UNIVERSAL. Models, queries, relationships, migrations, and factories.

Evidence base: skill `database-and-models` (upstream commit `fbfe533`) and the template's test
harness.

## 1. Models

- Annotate model structs with `#[model]`. The macro derives `Clone`, `Debug`, and `Serialize`; do not
  derive them again.
- Mark columns with database defaults using `#[default]` so `create!` can omit them and return the
  assigned values.
- Wrap nullable columns in `Option<T>`.
- Keep each model, its model-specific enums, its policy, and its factory in the same
  `src/models/<model>.rs` file, ordered model, policy, factory. Re-export from `src/models/mod.rs`.
- Model structs carry owned values, not borrowed references.

Canonical model (verbatim, anchor:
https://github.com/laravel/rust/blob/0.x/.agents/skills/database-and-models/SKILL.md):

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

## 2. Queries

- Filter and order with typed model columns so names and types are checked at compile time:
  `Post::votes.gt(100) & Post::published_at.is_not_null()`, `Post::published_at.desc()`.
- Use `with_count` instead of loading a full relationship to count it.
- Chunk large datasets; do not load everything into memory.
- Pair pagination with a deterministic order, including a unique tie-breaker such as `Post::id.desc()`
  when order matters.
- Use `latest(...)` with an explicit column rather than relying on an implicit default.
- Never interpolate untrusted input into raw SQL; bind parameters and allow-list sort columns.

## 3. Writes and mass assignment

- Use `create!` and `update!` for writes.
- Use `#[laravel::input(fills = Post)]` fill structs so untrusted fields cannot be mass-assigned.
- Use `Sometimes<T>` for partial updates where a missing field means "keep current value".
- Do not build a model from an untyped map.

## 4. Relationships

- Relationships are never lazy-loaded in Laravel for Rust.
- Eager load what the response needs with `.with(...)`, for example `.with((Post::user, Post::comments))`.
- Query a relationship explicitly with `post.comments()` when eager loading is not appropriate.
- Do not return a relationship object you did not load.

## 5. Migrations

- Generate with `laravel make:migration create_posts_table` (or `cargo run -- make:migration ...`).
- Migrations are Rust files in `database/migrations/` compiled into the binary via `build.rs`.
- Migrations are forward-only. There is no `down` function or rollback command.
- Never edit or rename a migration that has run in a shared or production environment. Add a new
  forward migration.
- During local development before deploy, an unshipped migration may be edited and rebuilt with
  `laravel migrate:fresh`.
- Accept `&mut AnyTransaction<'_>` by default so the migration runs inside a transaction. Accept
  `&AnyConnection` only when a statement cannot run in a transaction, such as a concurrent
  PostgreSQL index build or a batched backfill.
- On MySQL and MariaDB, DDL commits implicitly. Keep each table change in its own migration when
  targeting MySQL.
- Use framework table macros instead of hand-writing framework tables:
  `laravel::cache::tables!()`, `laravel::feature::table!()`, `laravel::queue::tables!()`,
  `laravel::session::table!()`, `laravel::workflow::tables!()`.

Canonical migration (verbatim, same anchor):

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

### 5.1 Cross-package reference columns

Packages do not share a database foreign key. A higher package stores an opaque typed identifier for
a record owned by a lower package, and resolves it through the owner's integration surface
(`03-architecture.md` section 5.3).

- Use the owner's exported column name and type, for example `contact_id` as a nullable big integer
  when `Contact::id` is `i64`. Do not rename the column in the consumer.
- Add an index on the reference column; do not call `.references()`, `.constrained()`, or
  `.cascade_on_delete()` on another package's table.
- Store the ID or stable key exactly as the owner defines it; do not re-encode it.
- Read the referenced record through the owner's service or integration lookup, never with a join
  across package tables.
- A consumer model MAY declare `#[belongs_to(foreign_key = "contact_id")]` against the owner's public
  model. The relation is a convenience over the opaque ID, not a second source of truth.
- The owner package MAY export a migration fragment, such as `contact_column`, so every consumer adds
  the same column and index. The fragment never creates a cross-package foreign key.

## 6. Indexing and constraints

- Index foreign keys and the columns used by frequent filters and ordering.
- Add a composite index when a list query filters and orders on the same columns.
- Use a unique constraint for values the domain requires to be unique; do not enforce uniqueness
  only in application code.
- Cascade deletes deliberately; do not cascade a table whose history must survive.

## 7. Factories and seeders

- Keep each model's factory in the model file.
- Use named factory states for meaningful variants, for example `User::factory().unverified()`.
- Create per-test records inline; use seeders only for larger fixture graphs or shared baseline data.
- Do not hardcode IDs; reference the created record's `id`.

## 8. Transactions and concurrency

- Wrap multi-step writes that must be atomic in a transaction.
- Keep transactions short; do not hold one open across an HTTP call or a job dispatch that can wait.
- For concurrent updates, use the framework's locking or a conditional update; do not read, compute,
  and write without protecting the invariant.
- Make backfills resumable and idempotent.

## 9. Verification

- Model file contains model, policy, and factory in order.
- Queries use typed columns; no raw interpolation.
- Relationships used in the response are eager loaded.
- Pagination has a deterministic order.
- Migration is forward-only and safe on every supported driver.
- Cross-package references use an indexed opaque ID or stable key, not a foreign key, and are resolved
  through the owner's integration lookup.
- The consumer column name and type come from the owner package, not from a local guess.
- Indexes cover the query patterns the change introduces.
