# 07 — Security

Scope: UNIVERSAL. Authentication, authorization, input validation, secrets, and data exposure.

Evidence base: skills `auth-and-authorization` and `validation-and-input` (upstream commit
`fbfe533`).

## 1. Authentication

- The user model derives `Authenticatable` and is wired to the session guard in `src/app.rs` with
  `auth.session::<model::Users<User>>()`.
- Neither `PasswordHash` nor `RememberToken` implements `Serialize`. Annotate both with
  `#[serde(skip)]` on the user model so secrets never reach Inertia props or JSON responses.
- Mark the auth pages the app actually uses with `#[laravel::auth::page(...)]` so guest redirects,
  password resets, and verification links resolve.
- Extract the signed-in user with `Authenticated(user): Authenticated<User>`; use `Auth<User>` and
  `auth.user().await?` only when guests are allowed.
- Protect route groups with auth middleware. Do not hand-roll session checks inside handlers.
- Register one session guard for one user type. Represent roles on the user and check them in
  policies instead of adding guards.
- Apply rate limiting to login, password reset, and verification endpoints.

## 2. Authorization

- Authentication is not authorization, and validation is not authorization. Check permission
  explicitly on every protected action.
- Prefer `404` over `403` when cross-tenant isolation must not reveal that a record exists.
- Define policies with `#[policy]` on an `impl PostPolicy` block on a unit struct, kept beside the
  model. Every function inside the `#[policy]` block is an ability; put private helpers in a separate
  `impl` block without the attribute.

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

- Check abilities with `user.authorize(PostPolicy::update, &post).await?`, passing the method so
  names and types are verified at compile time.
- Return `bool` for standard checks, or `Access::allow()` / `Access::deny("...")` when a custom
  denial message is needed.
- Input structs may authorize directly through a `ValidatesRequest::authorize` hook.

## 3. Input validation

- Never use Axum's `Form<T>`, `Json<T>`, or `Query<T>` extractors. They skip Laravel's error handling.
  Use `Valid<T>` for bodies and Laravel's `Query<T>` for query strings.
- Body input and query strings are separate. `Valid<T>` and `request.parse()` read the body; `Query<T>`
  and `request.query()` read the query string.
- `Valid<T>` consumes the body and MUST be the handler's last argument. Take `ValidRequest<T>` when
  the handler also needs `Request`.
- Every request-validated `#[laravel::input]` struct MUST declare who may submit it:
  `#[validate(anyone)]`, `#[validate(authenticated)]`, or an authorize hook. Omitting it fails to
  compile.
- Use parenthesized rule arguments: `max_length(255)`, `min_value(1)`, `unique(Post::title)`,
  `exists(Post::id)`. Type rules are unnecessary because the Rust field type enforces them.
- Use `Option<T>` for nullable fields and `Sometimes<T>` for PATCH or partial updates.
- Use `laravel::numeric::Decimal` for money, never `f64`.
- Mark filter and search structs with `#[laravel::query]` and extract with `Query<T>`.
- Keep one-off rules in the handler; put reusable `ValidationRule` implementations in `src/rules.rs`
  or `src/rules/`.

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

## 4. Mass assignment

Attach `fills = Model` to the input struct so `create!(Model { ..form })` only fills declared fields
and ignores extra submitted fields. Do not build a model from an untyped map.

## 5. SQL and query safety

- Never interpolate untrusted input into raw SQL. Bind parameters.
- Allow-list user-chosen sort columns; do not pass a column name directly from a request.
- Use typed model columns for filters and ordering so names and types are checked at compile time.
- Chunk large datasets and paginate with a deterministic order, including a unique tie-breaker when
  order matters.

## 6. Secrets and configuration

- Read secrets and environment values through typed configuration in `src/config/`.
- Do not log secrets, tokens, password hashes, or full request bodies containing them.
- Do not put secrets in Inertia shared props.
- Keep `.env` out of version control; commit `.env.example` with placeholder values.
- A package uses a package-specific environment prefix and never reads another package's variables.

## 7. Files and uploads

- Store uploads through the framework's storage API, not by ad-hoc filesystem paths.
- Validate type and size through the input rules.
- Delete orphaned files when the owning record is deleted, or schedule a cleanup job.
- Serve private files through authorization, not a public URL.

## 8. Verification

- Protected action has an explicit policy or gate.
- Input uses `Valid<T>` with an authorization mode.
- Secret fields are skipped during serialization.
- No raw SQL interpolation or user-controlled column name.
- Rate limits exist on auth-sensitive endpoints.
