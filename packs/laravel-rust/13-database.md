# DATABASE: Migrations, Models, Queries, Factories

This file defines database rules: migrations, model and relationship conventions, query
patterns, transactions, factories, seeders, indexing, and the performance lens every feature
that touches data must pass.

Snippets here are shorthand: they show the shape, and the canonical versions with their evidence
anchors live in `12-project-specific/canonical-snippets.md`.

> [!IMPORTANT]
> Version anchor: `laravel-rust` 0.1.6. Every API named below comes from the guides bundled with
> that crate version. On upgrade, re-read the bundled guides and re-verify this module before
> writing code (see Version Drift at the end). Do not infer an API from another framework or
> from a language port.

---

## Migration Conventions

### Naming

- One migration per schema change, in `database/migrations/`.
- `make:migration` prefixes the file with the current UTC time, so migrations run in the order
  they were created. Leave the generated prefix alone.
- Create a table: `create_{table}_table`. Add a column: `add_{column}_to_{table}_table`.
  `make:migration` derives the operation from the name; for an alter it takes the table name
  from after the final `_to_`, `_from_`, or `_in_`.
- When the name cannot supply the table, pass `--create={table}` for a new table or
  `--table={table}` for an existing one.
- Keep one table change per migration file on MySQL and MariaDB. Those engines commit
  implicitly on DDL such as `CREATE TABLE`, so a failure later in the file leaves the earlier
  statements applied.
- A migration defines one `migrate` function and nothing else, so there is no rollback step. To
  reverse a change, write a new migration that reverses it.
- Never edit or rename a migration that has run in a shared environment. In the migration status,
  `pending, out of order` means an older timestamp was merged later and will still run, while
  `ran, not registered` means a recorded migration file is missing. Resolve the record
  deliberately, and never rewrite the applied file.

### Table structure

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

The migration accepts `&mut AnyTransaction<'_>`, which puts the migration and its entry in the
`migrations` table inside one transaction. PostgreSQL and SQLite roll back a failed migration
cleanly; MySQL and MariaDB do not, which is why the one-table-change rule above exists.

### Column rules

- `id()` for an auto-incrementing big integer primary key named `id`. Reach for the `increments`
  family only when the key size genuinely differs.
- `string()` for text up to 255 characters; change the limit with `.length(n)`. Use the `text`
  family for long content; only MySQL and MariaDB distinguish its sizes.
- `timestamp()` for an instant, stored in UTC. `date_time()` for a wall-clock time without a
  time zone. `date()` for a calendar date.
- `decimal(name, total, places)` for money and rates. Never store money in a float.
- `boolean()` for flags. `json()` or `jsonb()` for structured data.
- `timestamps()` when the model declares `created_at` and `updated_at`.
- `soft_deletes()` only when recovery or an audit trail is a stated requirement (see Soft
  Deletes).
- Columns are `NOT NULL` by default. `.nullable()` makes a column nullable, and the matching
  model field must then be `Option<T>`.
- Every column kind has one Rust type, whatever the database engine. Common pairs:

| Column | Rust type | Import |
| --- | --- | --- |
| `id`, `foreign_id`, integer types | `i64`, or another integer type such as `u64` or `i32` | Prelude |
| `decimal` | `Decimal` | `laravel::numeric::Decimal` |
| `boolean` | `bool` | Prelude |
| `string`, text types, `enumeration` | `String` | Prelude |
| `json`, `jsonb` | `serde_json::Value`, or `Json<T>` | `laravel::db` |
| `date` | `civil::Date` | `laravel::time::civil` |
| `time`, `time_tz` | `civil::Time` | `laravel::time::civil` |
| `date_time` | `civil::DateTime` | `laravel::time::civil` |
| `timestamp`, `timestamps()`, `soft_deletes()` | `Timestamp` | `laravel::time::Timestamp` |
| `uuid`, `foreign_uuid` | `Uuid` | `laravel::str` |
| `ulid`, `foreign_ulid` | `Ulid` | `laravel::str` |
| `ip_address` | `IpAddr` | `std::net` |
| `binary` | `Vec<u8>` | Prelude |

- A column with a database default is marked `#[default]` on the model field, so it may be
  omitted from `create!` and the database-assigned value comes back.
- An enum stored in a text column derives `Enum` and is stored under its Serde name. The stored
  value is that name, so renaming a variant is a data change, not a cosmetic rename: migrate the
  stored values in the same change.

### Foreign keys

- `foreign_id("user_id").constrained()` when the column name infers the table.
- `.references("{table}")` when it does not. Chain `.column(..)` for a key other than `id`.
- `cascade_on_delete()` for a relationship the parent owns; `null_on_delete()` for an optional
  relationship, with the column nullable.
- Modifiers go before the constraint call: `.nullable().references("users").null_on_delete()`.
- Pivot tables carry no `id()`: two `foreign_id` columns plus a unique index on the pair (see
  Database Naming).

```rust
table.foreign_id("user_id").constrained().cascade_on_delete();
table.foreign_id("approver_id").nullable().references("users").null_on_delete();
table.foreign(["order_number"]).references("orders", ["number"]).cascade_on_update();
```

### Indexing

- Index every column used in a filter, join, or sort beyond the primary key.
- Add a unique index on natural keys used for lookup or idempotency (for example a slug or an
  email).
- Add a composite index when a query filters on several columns together, and order the columns
  by selectivity and filter order.
- Do not over-index. Every index slows writes.
- Add the index in the migration that creates the column, not as a later patch.

```rust
table.string("email").unique();
table.index(["team_id", "created_at"]);
table.unique(["team_id", "email"]).name("users_team_email_unique");
```

### Squashing migrations

- When the migration history grows long, `schema:dump` writes the current schema to the schema
  directory and `--prune` deletes the migration files it replaced.
- Register both directories in the application wiring, and watch both in `build.rs`, so a
  schema-only deployment can still build a fresh database.

---

## Models and Relationships

### Declaring a model

A model is a struct with named fields, annotated `#[model]`. Every field maps to a column;
every relationship field is a wrapper type, not a column.

- Convention supplies the table, key, and column names: struct `BlogPost` maps to `blog_posts`,
  the primary key is `id`, and a column takes its field name.
- Override only when the schema deviates: `#[model(table = "people")]`, `#[key]` on a non-`id`
  key, `#[column("is_admin")]` on a renamed column.
- `#[model]` derives `Clone`, `Debug`, and `Serialize`. Do not derive them again.
- `#[model]` also generates `query`, `find`, `create`, `update`, and `delete`, so a field cannot
  use those names. Rename the field and keep the column name with `#[column("query")]`.
- A model holds no business logic. A reusable multi-step domain operation belongs in an action
  function; an invariant that must hold on every write belongs in a hook (see Hooks).

### Write surface

- The write surface is the type system, not a configuration list. `create!` and `update!` take a
  struct literal or a fill struct declared with `#[laravel::input(fills = Model)]`, and every
  named column must exist on the model.
- Never spread a raw request payload into a model. The fill struct is what bounds a request's
  writes, and its fields carry the validation rules.
- `create!` and `update!` check required columns at compile time. A required column supplied
  dynamically by a fill struct, a hook, or a relationship builder is checked at runtime, before
  the insert runs.
- A field's Rust type is its column type. There is no separate cast layer; `Decimal`,
  `Timestamp`, `Uuid`, and `Json<T>` do the work a cast would do elsewhere.
- Sensitive columns are marked `#[serde(skip)]`. `PasswordHash`, `RememberToken`, and
  `Encrypted<T>` do not implement `Serialize`, and `#[model]` rejects them at compile time
  unless they are skipped.

### Relationships

| Attribute | Wrapper | Use |
| --- | --- | --- |
| `#[has_one]` | `HasOne<T>` | Parent to one child |
| `#[has_many]` | `HasMany<T>` | Parent to many children |
| `#[belongs_to]` | `BelongsTo<T>` | Child to parent |
| `#[belongs_to_many]` | `BelongsToMany<T>` | Many to many through a join table |
| `#[morph_to]` | `MorphTo<T>` | Polymorphic parent |
| `#[morph_many]` | `MorphMany<T>` | Polymorphic children |
| `#[morph_to_many]` | `MorphToMany<T>` | Polymorphic many to many |

- Put `Option` inside the wrapper when the row may be absent: `HasOne<Option<Profile>>`,
  `BelongsTo<Option<User>>`. Eager loading a non-optional `BelongsTo<User>` fails when the
  parent row is missing.
- Default foreign key is the related model's snake-case name plus `_id`. Override it with
  `foreign_key` plus `local_key` on a has-relationship, or `foreign_key` plus `owner_key` on a
  belongs-to relationship.
- Name a one-to-one or belongs-to field singular and a to-many field plural.
- Relationship fields are unloaded until `with` requests them. Reading one that was not loaded
  panics with the exact eager load to add, so treat it as a programming error rather than a slow
  path.
- Declare a relationship on the model that needs to navigate it. Do not add an inverse by
  reflex, and keep the join table in a migration rather than in model code.
- Do not put orchestration in a relationship. Reusable filtering belongs in a scope (see Query
  Patterns); write invariants belong in a hook.

### Other relationship shapes

The table covers the core shapes. Three more appear in real schemas and are declared the same
way:

- `#[has_one(latest_of_many)]` or `#[has_one(oldest_of_many)]` when a parent needs one standout
  child, such as a user's most recent order. The field is `HasOne<Option<T>>`.
- `#[has_one_through(..)]` and `#[has_many_through(..)]` when the target is reached through an
  intermediate model, such as a project's deployments through its environments. The attribute
  names the two existing relationships, in order; the fields are `HasOneThrough<T>` and
  `HasManyThrough<T>`.
- `#[morph_one(Child::parent)]` and `#[morphed_by_many(Join::morph)]` for the inverse side of a
  polymorphic relationship. The fields are `MorphOne<T>` and `MorphedByMany<T>`, and their
  non-polymorphic counterparts are `#[has_one]` and `#[has_many]`.

### Hooks

Use `#[model(hooks)]` with an `Hooks` implementation for invariants that must survive every
write path: keeping a slug in sync with a title, refusing edits to a locked record, or blocking
a delete.

```rust
use laravel::model::{Changes, Draft, Hooks, model};
use laravel::str::Str;

#[model(hooks)]
pub struct Article {
    pub id: i64,
    pub title: String,
    pub slug: String,
    pub locked: bool,
}

impl Hooks for Article {
    async fn creating(article: &mut Draft<Self>) -> laravel::Result<()> {
        if let Some(slug) = article.get(Article::title).map(|title| title.slug()) {
            article.set(Article::slug, slug);
        }

        Ok(())
    }

    async fn updating(&mut self, changes: &Changes<Self>) -> laravel::Result<()> {
        if changes.has(Article::title) {
            laravel::abort_if(self.locked, 409)?;

            self.slug = self.title.slug();
        }

        Ok(())
    }

    async fn deleting(&self) -> laravel::Result<()> {
        laravel::abort_if(self.locked, 409)
    }
}
```

Hooks run only for writes that operate on model instances. Bulk query updates, `insert`, and
`upsert` modify rows in SQL and skip them, so an invariant that must always hold does not belong
in a bulk path.

### Soft deletes

- `soft_deletes()` plus a `deleted_at: Option<Timestamp>` field only when recovery or an audit
  trail is a stated requirement.
- The guides describe `soft_deletes()` as a column helper and nothing more. No guide documents a
  query scope that hides deleted rows, so do not assume one exists. Every read filters
  explicitly: declare a scope such as `Article::not_deleted()` and use it at every read site
  that should exclude deleted rows.
- Deleting means writing the timestamp with `update!`, not calling `delete`.
- A read that should include deleted rows uses no filter. The choice is visible at the call
  site, because there is no hidden default in either direction.
- Do not soft-delete system constants such as roles or permissions, and do not add the column to
  a join table.

### Enums

- A Rust enum stored in a text column derives `Enum` alongside `Clone`, `Debug`, `Serialize`,
  and `Deserialize`, with `#[serde(rename_all = "snake_case")]`.
- An enum with data in a variant is a JSON column value, not an `Enum` column. Use `Json<T>`.
- Do not encode a status as an integer. An unknown number has no name, while a text column with a
  named enum fails loudly at the boundary.

---

## Query Patterns

### Typed columns first

`#[model]` generates a typed column constant for every field, and each column compares against
its own type only. A wrong comparison fails at compile time.

```rust
let posts = Post::query()
    .filter(Post::user_id.eq(user.id))
    .filter(Post::votes.ge(10))
    .filter(Post::published_at.is_not_null())
    .order_by(Post::published_at.desc())
    .get()
    .await?;
```

Combine conditions with `&`, `|`, and `!`. Use string column names only at a boundary where no
model exists.

### Scopes instead of a data-access layer

- A reusable filter is an associated function returning `db::Condition`.
- Compose scopes with typed columns and with each other.
- There is no repository trait and no runtime model resolution. Typed queries and scope
  functions are the data-access path; an action function is the place for multi-step access.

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
```

Give a scope a name that cannot collide with a generated column constant.

### Eager loading

- If a view, JSON response, or Inertia prop reads a relationship inside a loop, the parent query
  must eager-load it.
- Pass one relationship, or a tuple for several. Nested relationships chain `with` on the
  descriptor.
- Constrain an eager load with the relationship's `query` method when the page needs a subset.

```rust
let posts = Post::query().with(Post::user).get().await?;

let users = User::query()
    .with(User::posts.with((Post::comments, Post::tags)))
    .get()
    .await?;
```

### Query rules

- Order explicitly. Never rely on insertion order.
- Paginate every listing: `paginate(15)`, `simple_paginate` for previous and next,
  `cursor_paginate` for large ordered sets. A page size that worked in development is not a
  reason to skip pagination.
- Keep the page size a server-side value. If a `per_page` parameter is exposed, validate it and
  clamp it before it reaches the query.
- For a large read that needs one or two columns, use the query builder with a `db::FromRow`
  struct instead of hydrating full models.
- Aggregate instead of reading rows to count them: `with_count(Post::comments)` and read
  `.count()` on the relationship field.
- Replace a per-row lookup with one set-based query: `Post::id.is_in(ids)` and map the result
  once.
- Process tens of thousands of rows with `chunk_by_id`, `lazy_by_id`, or `cursor`. The chunked
  methods eager-load relationships per page; `cursor` cannot eager-load at all.
- Use the query builder for reports, aggregates, and joins that have no model. Use raw SQL only
  for a query the builder cannot express, and bind values rather than interpolating them.

### Forbidden query patterns

- Never feed a page or a JSON list from an unbounded `Model::all()`.
- Never read a relationship in a loop without eager loading it.
- Never build SQL by string interpolation. Take a sort column from an allow-list, never from raw
  input.
- Never `unwrap()` a query result in a request path. Return `laravel::Result` and use `?`.
- Never update or delete row by row when one set-based statement does the job.

---

## Transactions

### When to use

- A mutation that touches several tables or runs several dependent steps.
- Any operation where partial failure would leave inconsistent data.
- A bulk operation that must be atomic.

### Pattern

`db::transaction` runs an async closure, commits when it returns `Ok`, rolls back on `Err`, and
returns the closure's value.

```rust
use laravel::db;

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

The guide snippet uses `.expect` on a value the insert promises. In application code, propagate
with `?` unless the invariant is guaranteed at that point.

- Every query on the transaction's connection joins the transaction, including queries that do
  not take `tx` as an argument.
- Calling `db::transaction` inside another transaction creates a savepoint; a failing inner
  closure rolls back only its own writes.
- `transaction_with_attempts(n, ..)` retries on a deadlock or lock wait timeout.
- Register post-commit work with `db::after_commit`. Jobs and events dispatched inside a
  transaction already wait for the commit.

### Rules

- Do not wrap a single statement in a transaction.
- Keep the transaction short. No external API calls, no heavy processing, and no user
  interaction inside.
- Do not run schema changes inside a transaction. MySQL commits on DDL.
- Do not catch an error, retry blindly, and swallow it. Let the failure roll back and surface.
- A database query made from a task started with `task::spawn` inside a transaction fails,
  because the task can outlive the transaction. Await the work inside the closure or start it
  after the commit.
- A write that must survive a rollback, such as an audit entry, runs outside the transaction
  explicitly.

---

## Factories

- One factory per model, beside the model in the same file, declared `#[factory(Model)]`.
- `definition(fake: &mut Faker) -> impl IntoCreate<Model>` must supply every required column; the
  compiler enforces it.
- A state is a method returning `Self` that calls `self.state(...)`. A state with a value
  captures it before the closure.
- `count(n)` creates many; `for_(Post::user, &user)` sets a belongs-to parent; `has` builds
  children through a has-one, has-many, or many-to-many relationship.
- `create()` hydrates models and runs hooks and events. `insert()` writes rows in bulk and skips
  both, so use it only when those are not required.
- Factory data is realistic and deterministic. Factories contain no business logic.

```rust
use laravel::model::{Faker, IntoCreate, create, factory};
use laravel::time::Timestamp;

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

---

## Seeders

- A seeder is `#[seeder] pub async fn name() -> laravel::Result<()>`. The function name is its
  command-line name.
- Seeders must be idempotent: use `upsert` with the unique columns, or `first_or_create`, so
  re-running does not duplicate rows. PostgreSQL and SQLite require the unique index that
  identifies existing rows.
- `#[seeder(without_events)]` when seeding must not fire model events.
- Production seeders carry system constants, default roles, and reference data only. Development
  fixtures stay out of the production path.
- A seeder is not a schema builder. Schema belongs in migrations.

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

---

## Performance-Conscious Coding

Every feature that touches data gets a performance lens during implementation, not as an
afterthought. The user-visible symptom is a slow page; the reproducible causes are below.

### Per query: no N+1, no over-fetch

- Eager-load every relationship traversed in a loop. If a loop reads `post.user`, `with` is
  mandatory.
- Read only the columns a large read needs: use `db::table(..)` with a `db::FromRow` struct,
  because a model query always selects every column.
- Prefer aggregates over read-then-loop: `with_count`, `db::table(..).count()`, and set-based
  filters, never a count inside a loop.
- Replace a per-row lookup with one set-based query, then map the result once.
- Batch mutations with `insert` or `upsert`, and chunk large sets rather than loading a whole
  table into memory.

### Per migration: make the index part of the schema

- Index every column used in a filter, join, or sort beyond the primary key; add a composite
  index for multi-column filters.
- `foreign_id` pairs with `constrained` for referential integrity. That constraint does not
  promise a fast lookup, so add an index on the referencing column when queries filter or join on
  it.
- Add the index in the migration that creates the column.

### Per list: paginate, always

- Paginate or cursor-paginate every listing. Never emit an unbounded table.
- Cursor pagination for a time-ordered or streaming list, with a server-side page-size cap.
- The page size that worked in development is not a reason to skip pagination in production.

### Verification

- Register `db::listen` in a `booted` callback to record the queries a page runs. If the number
  grows with the row count, that is N+1 and it is a bug.
- In a feature test, assert the rows that should exist with `assert_database_has`,
  `assert_database_missing`, `assert_database_count`, and `assert_database_empty`.
- On the frontend, verify that a list is not refetched on every render.

### Common smell to fix

| Smell | Fix |
| --- | --- |
| relationship read inside a loop | eager-load it with `with` |
| count fetched with a separate query per row | `with_count` on the parent query |
| `find` per row inside a loop | `id.is_in(ids)` and one map |
| filter on a column with no index | add the index in the creating migration |
| unbounded `all()` feeding a page | paginate and read only the needed columns |
| `insert` used where hooks matter | `create!` per model, or accept and document the skip |

---

## Database Naming (Cross-Reference)

See `05-naming.md` for the full conventions. Database quick reference:

- Tables are plural snake_case, derived from the struct name: `BlogPost` maps to `blog_posts`.
- Columns are snake_case. A foreign key is `{related_singular}_id`, such as `user_id`.
- A join table joins both model names in snake_case, alphabetical, with an underscore:
  `post_tag`, with `post_id` and `tag_id` and a unique index on the pair.
- Enums are stored as text through the `Enum` derive, never as integers.
- Override any derived name explicitly when the schema already exists with a different one.

---

## Version Drift

- The anchors in this module and in the snippet bank belong to `laravel-rust` 0.1.6.
- Check the version actually pinned by the project lockfile before trusting an API here.
- When the pin moves, re-read the guides bundled with the new crate version, then update this
  module and the snippet bank in the same change.
- Never leave a rule anchored to a version the project no longer runs, and never mix anchors from
  two versions in one snippet.
