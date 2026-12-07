# SECURITY: Rules, Auth, Validation

This file defines security rules, authentication/authorization patterns, and validation
requirements. Rules are universal unless marked project-specific where security patterns diverge.
The stack is `laravel-rust` 0.1.6 with a session guard, policies, typed validation, and an optional
Inertia frontend.

> [!IMPORTANT]
> Version anchor: `laravel-rust` 0.1.6. Load the `auth-and-authorization` and
> `validation-and-input` skills in `.agents/skills/` and read their guides before using an API (see
> `01-governance.md`, Version-Matched Framework Evidence).

---

## Authentication

- Session guard registered in `src/app.rs` with `auth.session::<model::Users<User>>()`.
- Login by email by default; mark a different column with `#[auth(username)]`.
- The `users` table needs a `password` column and a nullable `remember_token` column.
- Password, remember token, and encrypted fields are never serialized: `PasswordHash`,
  `RememberToken`, and `Encrypted<T>` do not implement `Serialize`, so the model does not compile
  unless each field is `#[serde(skip)]`.
- Core auth pages are annotated with `#[laravel::auth::page(login)]` (or `register`,
  `password_reset`, `verify_email`, `verification_notice`) so guests redirect correctly. Annotate
  only the pages the application uses.

### Logging in

- Use `Auth::attempt` in a handler. It checks the password and takes the same time whether or not
  the account exists, which resists user enumeration.
- When you need custom failure handling, call `auth.validate(..)` (returns `Option<User>` without
  signing in), branch, then `auth.login(&user).remember(..)`.
- Declare password fields as `Password`, which redacts debug output and enforces bcrypt's 72-byte
  limit as a field error instead of a server error.
- Reject suspended or unverified accounts explicitly. `attempt` returning `Ok` is not permission.

```rust
use laravel::auth::Auth;
use laravel::prelude::*;

pub async fn login(auth: Auth<User>, form: Valid<Login>) -> laravel::Result<Redirect> {
    let Some(user) = auth.validate(&form.email, &form.password).await? else {
        invalid!(email => "These credentials do not match our records.");
    };

    if user.suspended_at.is_some() {
        invalid!(email => "This account has been suspended.");
    }

    auth.login(&user).remember(form.remember).await?;

    Ok(Redirect::intended(dashboard::show, ()))
}
```

### Retrieving the user

- `Authenticated<User>` requires a signed-in user and rejects a guest the same way `Authenticate`
  does.
- `Auth<User>` exposes the optional user via `auth.user().await?` for a handler that works for both
  guests and users.

### Logging out

- Use `auth.logout().await?`. It clears the session, regenerates the session ID and CSRF token, and
  invalidates remember-me cookies across all devices.
- With Inertia, also call `inertia.clear_history()` and enable history encryption, so the back
  button cannot restore authenticated pages.
- Sensitive account changes confirm the current password with the `current_password` rule and
  `auth.update_password(..)`, which signs out other devices.

---

## Authorization

### Middleware

- `Authenticate` middleware on a group for protected routes. It redirects a guest to the login page,
  or returns `401` for JSON requests.
- `RedirectIfAuthenticated` on guest-only pages (`/login`, `/register`).
- `ValidateSignature` on signed links (see Signed URLs).
- `Throttle` on rate-limited routes (see Rate Limiting).
- `Authenticate::via::<Guard>()` for a stateless request guard. It authenticates inside the
  middleware, so a `Throttle` placed after it counts by user instead of IP.
- Middleware guards access to a group or page. It does not decide access to a specific record.

### Policy-Based

Every model with per-record actions has a policy. Place it in `src/policies/{model}.rs` or beside
the model in `src/models/{model}.rs`, and re-export it from `src/models/mod.rs`.

```rust
use laravel::auth::policy;

use crate::models::{Post, User};

pub struct PostPolicy;

#[policy]
impl PostPolicy {
    pub fn view_any(_user: &User) -> bool {
        true
    }

    pub fn create(_user: &User) -> bool {
        true
    }

    pub fn update(user: &User, post: &Post) -> bool {
        user.id == post.user_id
    }

    pub fn delete(user: &User, post: &Post) -> bool {
        user.id == post.user_id
    }
}
```

- Every function inside a `#[policy]` block becomes an ability, so a shared helper goes in a
  separate `impl` block without the attribute.
- Check with `user.authorize(PostPolicy::update, &post).await?` to abort on denial, or
  `user.can(PostPolicy::update, &post).await?` to branch on a `bool`.
- An ability without a record takes only the actor. An ability with a record takes the actor first,
  then the record.
- A form can delegate to a policy:
  `#[validate(authorize(PostPolicy::update, route("post")))]` runs the policy before validation.
- Do not ship a placeholder policy that returns `false` for everything. Write the real rule or do
  not create the policy.

### Route-Level Checks in Handlers

- Authorize before any read or mutation of a specific record.
- Authorization failure is a deliberate response (`403` or a policy message), never a silent
  filter that hides rows without explaining why.
- Scope list queries by the actor: a user's query filters by their own id or their team, rather
  than fetching all rows and filtering in the template.

### Roles

- Store the role on the `User` model (an enum field is preferred) and check it inside the policy.
- Enforce the permission server-side. Hiding a UI control is not authorization.
- Record changes to roles and permissions in an audit trail (`19-data-reliability.md`).

---

## Validation

Validation happens before the handler body. `Valid<T>` decodes and validates the request; an
invalid request never reaches domain code.

### Declaring Input

```rust
#[laravel::input(fills = Post)]
#[validate(authenticated)]
pub struct NewPost {
    #[validate(required, max_length(255))]
    pub title: String,
    #[validate(required)]
    pub body: String,
}
```

- A request type states who may submit it: `#[validate(anyone)]`, `#[validate(authenticated)]`, or
  `#[validate(authorize(...))]`. A type without one does not compile.
- A query filter type uses `#[laravel::query]` and validates each filter.
- Business-level invariants that span records belong in the action or handler, not only in the
  field rules.

### Rules

- Use the framework rule names in `#[validate(...)]`: `required`, `max_length(255)`, `email`,
  `confirmed`, `current_password`, `one_of(...)`, `unique(Model::column)`, `exists(Model::column)`,
  `image`, `mimes(...)`, `max_kilobytes(...)`, `decimal(2)`, `min_value(0)`, date rules.
- `unique`/`exists` query the model's table; the field type must match the column type. Add
  `ignore = user` or `ignore = route("team")` when updating an existing record.
- Add `#[transform(lowercase)]` for email addresses so validation and storage compare consistently.
- Use `laravel::numeric::Decimal` for money, not `f64`.
- A custom rule lives inline when used once, or in `src/rules/` when reused; name it for the rule.

### Authorization and Validation Order

- `authorize` (attribute or `ValidatesRequest::authorize`) runs before validation. A denial returns
  `403` and input is not validated.
- `rules` depend on the request when a limit depends on the actor (for example, a plan-based max
  length). Implement `ValidatesRequest` and extend rules with `rules.field("name", ..)` rather than
  replacing the declared ones.

---

## Rate Limiting

Rate limiting protects auth-adjacent endpoints, uploads, exports, and any route that triggers an
external side effect.

### Per-Route

```rust
use laravel::http::middleware::Throttle;

route
    .post("/messages", messages::store)
    .middleware(Throttle::per_minute(60));
```

- Variants: `per_second`, `per_minute`, `per_hour`, `per_day`, and `per(n, span)`.
- Routes with the same limit share a per-client counter. Isolate a route with `.bucket("uploads")`.
- `global()` shares one counter across all clients, for limits like total sign-ups per minute.
- `.by(key)` chooses the counter key instead of the authenticated user or IP, such as a team or
  API key.
- Education defaults: login/register `Throttle::per_minute(5)`; general authenticated API
  `Throttle::per_minute(60)`; uploads `Throttle::per_minute(10)`.
- Attach `Throttle` after `Authenticate`/`Authenticate::via`, so the counter keys by user, not IP.

### Inside a Handler

```rust
rate_limit::attempt(&format!("messages:{}", user.id), Limit::per_minute(5)).await??;
```

- On a login form, count only failures: `check` before the attempt, `hit` on failure, `clear` on
  success. A successful login must not consume the quota.
- The `429` response comes from `TooManyAttempts`; render a custom page/JSON by registering an
  error renderer, not by catching it in the handler.

### Anti-Automation

- Add a honeypot field and rate limiting before considering CAPTCHA. CAPTCHA is a last resort.

---

## File Upload Security

- Declare uploads as `UploadedFile` fields and validate with `file`/`image`, an explicit `mimes`
  allowlist, and `max_kilobytes`. Never allow `*` or arbitrary extensions.
- `image` and `mimes` inspect file contents, not the client's filename. SVG fails `image` on
  purpose because it can carry scripts; allow it only with an explicit sanitizing pipeline.
- Store with `store(directory)` or `store_as(directory, name)`. The stored extension is derived
  from the contents.
- Never pass a client-supplied name (`client_name`) to `store_as`; a user could overwrite another
  user's file.
- Store sensitive documents on a private disk. The public disk is for non-sensitive assets only.
- Let `LimitUploads` reject an oversized body before validation; set its limit above the largest
  `max_kilobytes`.
- Delete replaced and orphaned files deliberately (`19-data-reliability.md`).

```rust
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

---

## CORS

- Enable cross-origin access only when a real cross-origin client exists. A same-origin Inertia app
  needs none. Do not enable CORS "just in case".
- Configure `src/config/cors.rs`: restrict `paths`, `origins`, `methods`, and `headers`. Do not use
  `Allowed::Any` for origins on a credentialed setup.
- Set `credentials: true` only when cookies must cross origins, and then pair it with CSRF
  handling on the client. `*` origins plus credentials is invalid.

---

## Sensitive Data Handling

### Personal and Sensitive Data

Some domains hold personal data (identity numbers, addresses, health, financial records). Treat it
as sensitive by default:

- Never log, dump, or expose identity fields in responses, errors, or debug output.
- Select only the columns a feature needs; avoid returning a full record where a subset is enough.
- Mask or exclude identity attributes in audit logs where feasible.

### Hidden and Redacted Fields

- `PasswordHash`, `RememberToken`, and `Encrypted<T>` do not implement `Serialize`; mark each field
  `#[serde(skip)]`. This is enforced by the compiler, not by convention.
- `Password` and `Encrypted<T>` redact their `Debug` output, so plaintext does not reach logs.
- `Encrypted<T>` stores ciphertext in a `text` column and decrypts on load. Rotate keys with
  `APP_PREVIOUS_KEYS`; never lose the current key.

### Audit Trails

- Record important mutations (user, permissions, settings) in an audit table or event log so history
  is not lost.
- Never delete audit records as part of a normal feature.

### Password Hashing

- Store hashes in `PasswordHash`; `create!` and `update!` hash a plain password automatically on
  assignment. Call `hash::make` only outside a model write.
- Verify with `hash::check` or, preferably, `Auth::attempt`.
- Rehash on login when `hash::needs_rehash` is true. Raise `BCRYPT_ROUNDS` in production; keep it low
  in tests (`4`) for speed.

---

## Session Security

- `auth.logout()` clears the session, regenerates the session ID and CSRF token, and invalidates
  remember-me cookies across devices. Do not hand-roll logout.
- A password change calls `auth.update_password(..)`, which invalidates other sessions.
- Cookies are encrypted and signed by the `web` group's middleware. Do not store secrets in a plain
  cookie.
- Set `SESSION_SECURE_COOKIE` (or the equivalent config) when serving over HTTPS.

---

## CSRF Protection

- The `web` group includes `PreventRequestForgery`; it checks every method except `GET`, `HEAD`, and
  `OPTIONS`. Routes that answer those methods must not change data.
- HTML forms use `csrf_field()`. JavaScript and Inertia read the `XSRF-TOKEN` cookie and send
  `X-XSRF-TOKEN`; a raw `fetch` reads the token from a `<meta name="csrf-token">` tag.
- Webhooks and provider callbacks belong in `src/routes/api.rs`, which has no CSRF check, and must
  verify the provider's signature.
- To keep a webhook in `web`, exclude it explicitly with `PreventRequestForgery::except([...])` or
  `without_middleware`, and verify its signature.
- Never disable CSRF middleware for the whole application.

---

## Signed URLs

- Use `url::signed_route(handler, params)` for links that act on a user's behalf without a login,
  and `url::temporary_signed_route(handler, span, params)` when the link must expire.
- Protect the route with `ValidateSignature`, which returns `403` for a missing, invalid, or
  expired signature.
- The signature covers the URL, not the body. Read signed values from route parameters or the query
  string, never from `Valid<T>` or `parse()`.
- Ignore provider tracking parameters deliberately with `ValidateSignature::ignore([...])` or
  `APP_SIGNED_URL_IGNORE`; ignored parameters are not trusted.
- Trust the TLS-terminating proxy, or every request looks like `http` and a signed `https` URL fails.

---

## Key Security Rules

1. **NEVER** store plaintext passwords. Use `PasswordHash`.
2. **ALWAYS** hash via `create!`/`update!` or `hash::make`; verify with `Auth::attempt`.
3. **ALWAYS** validate input with `Valid<T>`/`Query<T>` before domain logic.
4. **ALWAYS** register `Authenticate` for protected routes and authorize specific records with a
   policy.
5. **ALWAYS** use `unique(...)`/`exists(...)` rules for uniqueness and foreign keys, not raw SQL.
6. **ALWAYS** scope list queries to the actor.
7. **NEVER** expose sensitive or personal data in responses, logs, or errors.
8. **NEVER** trust user input, including filenames and headers.
9. Use constrained foreign keys in migrations (`13-database.md`).
10. **NEVER** commit secrets or API keys. Read them from the environment.
11. **ALWAYS** whitelist upload MIME types and enforce a size limit server-side.
12. **ALWAYS** rate-limit auth-adjacent and side-effect endpoints.
13. **NEVER** enable CORS for a same-origin app, or `Any` origins with credentials.
14. **NEVER** disable CSRF for the whole application, and never trust an unverified webhook.
15. **ALWAYS** mark secrets and encrypted fields `#[serde(skip)]` and keep keys out of source.

---

## Prohibited in Committed Code

The authoritative forbidden list is `11-forbidden-behavior.md` (single source of truth). The
security-specific highlights below MUST NOT diverge from it: if a rule belongs in the master list,
update it there, not here:

- Logging passwords, tokens, or sensitive personal data.
- Returning a raw database error or driver message to a user.
- Storing secrets in a committed config file or source constant.
- A handler that mutates a record without an authorization check.
- A policy that returns `false` for everything as a placeholder.
- Disabling CSRF, auth middleware, or CORS restrictions "temporarily" in committed code.

---

Cross-references: authentication and policies in the request lifecycle `03-architecture.md`;
validation in models and migrations `13-database.md`; tests for auth and authorization
`06-testing.md`; production reliability `19-data-reliability.md`.
