# NAMING: Conventions for Every Artifact

This file defines naming for Rust code, database artifacts, routes, policies, tests, and the
conditional Inertia frontend. It applies where the technology matches; a project-specific module in
`12-project-specific/` overrides it for that project.

The default is Rust's own convention: `snake_case` for modules, functions, and bindings;
`PascalCase` for types and enum variants; `SCREAMING_SNAKE_CASE` for constants. Do not fight it.

---

## Modules and Files

| Artifact | Rule | Example |
| --- | --- | --- |
| Handler module | Resource name, plural, `snake_case` | `posts.rs`, `blog_posts.rs`, `invoice_exports.rs` |
| Handler submodule | Nested under the parent resource | `src/http/handlers/photos/comments.rs` |
| Action module | Domain folder when the domain grows | `src/actions/billing/charge.rs` |
| Model file | Singular, `snake_case` | `src/models/post.rs` |
| Job file | Singular, `snake_case` | `src/jobs/process_podcast.rs` |
| Workflow file | Singular, `snake_case` | `src/workflows/onboard_user.rs` |
| Event file | Past-tense fact, `snake_case` | `src/events/post_published.rs` |
| Middleware file | What it does, `snake_case` | `src/http/middleware/verify_stripe_signature.rs` |
| Migration file | Generated timestamp plus `snake_case` description | `2026_10_27_143000_create_posts_table.rs` |
| Test file | Mirror the thing under test | `tests/posts.rs`, `tests/auth/login.rs` |

Do not create one file per type by reflex. Rust allows several related items in one file: keep a
model, its enums, its policy, and its factory together.

---

## Handlers

A handler module is a resource, and its public functions use the seven standard action names:

| Function | HTTP | Purpose |
| --- | --- | --- |
| `index` | `GET /posts` | List the resource |
| `create` | `GET /posts/create` | Show the creation form |
| `store` | `POST /posts` | Validate and create |
| `show` | `GET /posts/{post}` | Show one record |
| `edit` | `GET /posts/{post}/edit` | Show the edit form |
| `update` | `PUT/PATCH /posts/{post}` | Validate and update |
| `destroy` | `DELETE /posts/{post}` | Delete |

- A module without `create` or `edit` is an API-style module and registers only the rest.
- A custom operation becomes a new resource module, not a custom verb: publishing a post is
  `src/http/handlers/published_posts.rs` with `store` and `destroy`; exporting an invoice is
  `invoice_exports.rs` with `store` and `show`.
- Never add `publish`, `archive`, or `resend` to an existing module when a sub-resource expresses
  the same operation.
- A file-local helper is `snake_case` and private. A helper used by another module is promoted to
  an action, not exported sideways.

---

## Functions and Actions

- Functions are verbs: `publish_post`, `send_welcome_email`, `calculate_total`.
- Predicates start with `is_`, `has_`, `can_`, or `should_`: `is_expired`, `has_unread_comments`,
  `can_publish`, `should_notify`.
- Keep the name short when the module or receiver supplies the context: `Post::publish` reads
  better than `Post::publish_post`.
- An action is `verb_noun` and lives under its domain: `src/actions/posts/publish.rs` exposes
  `publish`. Do not name an action `handle`, `process`, or `execute`.
- A conversion is `into_*`, `to_*`, or `from_*` following Rust convention.
- Do not encode technical layers in a function name (`process_data`, `handle_request`,
  `manage_user`).

---

## Types

| Kind | Pattern | Example |
| --- | --- | --- |
| Model | Singular domain noun, `PascalCase` | `Post`, `Invoice`, `BlogPost` |
| Policy | `{Model}Policy` | `PostPolicy`, `InvoicePolicy` |
| Factory | `{Model}Factory` or the factory struct generated beside the model | `UserFactory` |
| Job | Imperative event, `PascalCase` | `ProcessPodcast`, `SendInvoice` |
| Workflow | Process name, `PascalCase` | `OnboardUser`, `ApproveExpense` |
| Event | Past-tense fact | `PostPublished`, `OrderShipped` |
| Listener | What it reacts to | `SendPublishedNotification` |
| Form/input struct | Operation or payload name | `NewPost`, `UpdateProfile`, `ProductFilters` |
| Enum | Singular concept | `Status`, `PaymentMethod` |
| Error | Condition or failure | `BookingConflict`, `PaymentFailed` |
| Service | External system or capability | `Stripe`, `Geocoder` |

- Name types with domain nouns. `Data`, `Info`, `Manager`, `Processor`, and `Helper` are not
  names.
- A form struct says what it accepts (`NewPost`, `UpdateProfile`), not which HTTP method it serves.
- An enum variant is `PascalCase`; its stored string is chosen with `#[serde(rename_all = ...)]`
  and stays stable.

---

## Fields and Columns

- Model fields mirror columns in `snake_case`: `user_id`, `published_at`, `email_verified_at`.
- A nullable column is `Option<T>`; a database default is `#[default]`.
- A boolean reads as a state: `published`, `is_admin`, `email_verified`. Do not prefix every
  boolean with `is_` when the column already reads as a fact.
- A secret is `#[serde(skip)]` and a redacting type (`PasswordHash`, `RememberToken`,
  `Encrypted<T>`). Never a plain `String`.
- A timestamp field is `created_at`, `updated_at`, `published_at`, `deleted_at`; all UTC.

---

## Database

### Tables

- Plural, `snake_case`: `posts`, `blog_posts`, `invoice_items`.
- The framework derives the table from the struct: `BlogPost` becomes `blog_posts`, `Category`
  becomes `categories`. Override only for a legacy or irregular name with
  `#[model(table = "people")]`.
- Pivot tables are `{singular}_{singular}` or a domain name; keep them explicit in the migration.

### Columns

- `snake_case`: `birth_date`, `author_id`, `parent_id`.
- Foreign keys are `{related_table_singular}_id`: `user_id`, `category_id`.
- Timestamps: `created_at`, `updated_at`. Soft-delete marker: `deleted_at`.
- Status and other closed sets are stored as text and mapped to a Rust enum; the string values are
  stable and documented once.
- Slugs use `slug`; a model resolved by slug declares `#[model(route_key = "slug")]`.

### Keys

- `id()` for an auto-incrementing big integer primary key, unless the build specification chooses
  a UUID or another key.
- A public-facing identifier that must not reveal volume is a separate column, not the primary
  key's job.

### Migrations

- Create: `create_{table}_table`. Add: `add_{column}_to_{table}_table`. `make:migration` infers the
  table and operation from the name; pass `--create` or `--table` when it cannot.
- Never rename an applied migration. Never edit one that has run in a shared environment.

---

## Routes and URIs

Routes are identified by their handler, not by a name string. Name the handler correctly and the
route follows.

- URIs are plural, `kebab-case`, and resource-shaped: `/blog-posts`, `/invoice-items`,
  `/blog-posts/{blog_post}`.
- The resource macro derives the URI from the handler module name and the parameter from its
  singular: `blog_posts` gives `/blog-posts/{blog_post}`.
- Custom operations become sub-resources: `POST /posts/{post}/publish` is registered from a
  `published_posts` module as `store`, not from a `publish` handler.
- Nested resources keep the parent in the URI while the child needs it:
  `/photos/{photo}/comments`. Call `shallow()` only when the child's own key is enough.
- Link with `route!(photos::show, &photo)` and `redirect!(photos::show, &photo)`. Never build a URL
  from a route-name string, and never hand-concatenate an ID into a path.
- The API prefix is `/api` by default; changing it is a configuration decision, not a per-route
  spelling.

---

## Policies and Abilities

- Policy struct: `{Model}Policy`.
- Ability methods use the standard names: `view_any`, `view`, `create`, `update`, `delete`,
  `restore`, `force_delete`. Add a domain ability only when none of these fits, and name it as a
  verb (`publish`, `approve`).
- An ability without a record takes only the actor: `create(user: &User)`.
- An ability with a record takes the actor first, then the record: `update(user: &User, post: &Post)`.
- A guest-capable ability takes `Option<&User>`.
- A shared helper inside a policy lives in a separate `impl` block without `#[policy]`, because
  every function in an annotated block becomes an ability.

---

## Validation and Input

- Body struct: `#[laravel::input]`, semantic name (`NewPost`, `UpdateProfile`).
- Query struct: `#[laravel::query]`, name it after the filter set (`ProductFilters`, `PostFilters`).
- A validation rule is the framework name in `#[validate(...)]`: `required`, `max_length(255)`,
  `one_of(...)`, `email`, `confirmed`, `current_password`, `image`, `max_kilobytes(...)`.
- A custom rule lives inline in its handler when used once, or in `src/rules/` when reused; name it
  for the rule, not for the field.

---

## Tests

- Test functions are descriptive `snake_case` statements: `user_can_create_a_post`,
  `guest_is_redirected_to_login`, `invalid_title_is_rejected`, `only_the_author_may_update_a_post`.
- Name the behavior, not the function under test: `publishing_sets_published_at`, not
  `test_publish`.
- A test file mirrors its domain: `tests/posts.rs`, `tests/auth/login.rs`, `tests/billing.rs`.
- Test helpers are `snake_case` and live beside the tests that use them.
- A test that pins one behavior does not share mutable fixtures with another test.

---

## Frontend (Conditional)

Apply only when the project has an Inertia frontend.

- Page files are `PascalCase` under `resources/js/pages/`, and the path is the page name:
  `resources/js/pages/Posts/Show.tsx` is rendered as `"Posts/Show"`.
- A page per route outcome: `Index`, `Create`, `Edit`, `Show`.
- Components are `PascalCase` (`PostCard.tsx`, `StatusBadge.tsx`). UI primitives keep the names of
  the component library in use.
- Props stay typed and named exactly as the server sends them (`post`, `posts`, `can`); do not
  rename a prop on one side only.
- Hooks start with `use` (`usePostFilters`, `useUnsavedChanges`) and live beside their feature, not
  in a generic `useHelpers`.
- TypeScript types are `PascalCase`; a type mirrors the server shape, not a wished-for shape.

---

## Configuration and Environment

- Environment variables are `SCREAMING_SNAKE_CASE`: `DATABASE_URL`, `APP_KEY`, `QUEUE_CONNECTION`,
  `CACHE_STORE`.
- Config sections are `snake_case` and named for the section: `#[config::section] fn cors()`.
- A feature flag reads as a capability: `new_billing_flow`, not `flag_1`.
- A queue is named for the work it carries: `emails`, `exports`, `podcasts`.

---

## Prohibited Names

Do not use:

- Technical-layer names for domain concepts: `Manager`, `Processor`, `Handler` (as a type),
  `DataService`, `TypeHelper`.
- Generic modules or files: `helpers`, `common`, `utils`, `misc`.
- Placeholder names: `foo`, `bar`, `temp`, `test1`, `MyStruct`.
- Abbreviations that are not established in the domain: `usr`, `pst`, `cfg` (except an established
  short name such as `id` or `url`).
- A second name for an existing concept. One concept, one name, everywhere.

Correct: `publish_post`, `PostPolicy`, `Post`, `ProcessPodcast`, `ProductFilters`, `pricing`,
`invoice_items`.

---

Cross-references: layer placement `03-architecture.md`; schema details `13-database.md`; route and
authorization rules `07-security.md`; frontend conventions `14-frontend.md`.
