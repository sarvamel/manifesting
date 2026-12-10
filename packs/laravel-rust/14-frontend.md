# 14 — Frontend

Scope: CONDITIONAL. Inertia v3 + React + TypeScript + Tailwind v4 in a Laravel for Rust project.

Evidence base: skill `inertia-frontend` (upstream commit `fbfe533`).

## 1. Layout

| Thing | Location |
| --- | --- |
| Inertia client entry | `resources/js/app.tsx` |
| Pages | `resources/js/pages/` matching `inertia::render("Posts/Index", ...)` → `resources/js/pages/Posts/Index.tsx` |
| Error page | `resources/js/pages/Error.tsx` |
| Root HTML template | `resources/views/app.html` |
| Tailwind entry | `resources/css/app.css` |
| Shared props, root view, error page, asset versioning | `src/http/middleware/handle_inertia_requests.rs` |
| Reusable components | `resources/js/components/` |
| Layouts | `resources/js/layouts/` |
| Shared types | `resources/js/types/` |

Keep types used by only one page in that page file.

## 2. Backend conventions

- Render pages from `web` routes with `inertia::render("Resource/Page", props! { ... })`.
- Inertia routes must run `HandleInertiaRequests`, registered on the `web` middleware group in
  `src/app.rs`.
- Pass only the props the page needs. Do not dump sensitive columns into props.
- Use `HandleInertiaRequests::share` for shared props such as an authenticated user summary or the
  app name.
- For a one-time message after a form submission, call `inertia::flash` before the redirect and read
  it from `usePage().flash`. Check the type before rendering.
- Return `redirect!(...)` or `Redirect::to(...)` after `POST`, `PUT`, `PATCH`, or `DELETE` so Inertia
  follows the redirect. Validation errors redirect back automatically.
- A page name in `inertia::render` and its file path must match.

## 3. React and Inertia v3

- Type every page component's props explicitly to match the Rust `props!` payload.
- Use Inertia's `<Link>` for internal navigation, not `<a>`.
- Prefer Inertia's `<Form>` from `@inertiajs/react`; it handles CSRF, validation errors, processing
  state, and reset. Use `useForm` only for programmatic control.
- Do not submit raw `<form>` elements when Inertia is in use.
- Render a loading or skeleton state for deferred props while the initial value is `undefined`.
- Keep initial SSR and client renders identical. Pass timestamps, locale, and random values from
  Rust props, or initialize browser-only state in `useEffect`.
- Keep shared state small; pass it through props or a focused context, not a global store without a
  demonstrated need.

## 4. Tailwind v4

- Configure tokens in `resources/css/app.css` with `@import "tailwindcss";` and `@theme`.
- Do not create `tailwind.config.js` for Tailwind v4.
- Avoid deprecated v3 utilities: `bg-opacity-*` → `bg-blue-500/50`, `flex-shrink-*` → `shrink-*`,
  `flex-grow-*` → `grow-*`.
- Prefer `gap-*` over margins for spacing between siblings.
- Match existing `dark:` variants when the app supports dark mode.
- Reuse the project's existing primitives and class patterns before adding a new one.

## 5. Assets and builds

- Vite Plus builds the frontend. Read `package.json` for the exact scripts.
- If changes do not appear or a Vite manifest error occurs, run `npm run build` or ensure the dev
  server is running.

```sh
npm run types:check
npm run check
npm run build
npm run build:ssr
```

## 6. Accessibility and UX

- Every input has a label; do not rely on placeholder text.
- Show validation errors next to the field and keep them associated with the input.
- Disable the submit control while processing and announce success or failure.
- Keep keyboard focus visible and the tab order logical.
- Do not use color alone to convey state.

## 7. Verification

- Props are typed and minimal.
- Internal links use `<Link>`, forms use `<Form>` or `useForm`.
- Deferred props have a loading state.
- Tailwind v4 configuration stays in CSS.
- Typecheck, lint, and build pass.
- No secret or sensitive column reaches a prop.
