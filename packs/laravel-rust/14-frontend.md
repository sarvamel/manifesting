# FRONTEND: React, TypeScript, Inertia, Tailwind

This file defines frontend conventions for the Inertia + React + TypeScript + Tailwind stack that
`laravel-rust` 0.1.6 ships by default. It consolidates frontend rules from `03-architecture.md`
into a single reference.

> [!IMPORTANT]
> These rules apply only to the Inertia/React frontend. A project without a frontend, or with a
> different frontend stack, applies the backend rules in `03-architecture.md` and
> `20-frontend-and-contracts.md` and skips the component conventions here.

---

## Stack (Binding)

- **Inertia + React + TypeScript**: function components and hooks only.
- **Tailwind CSS**: utility-first classes; no ad-hoc stylesheet per component.
- **Vite**: development asset server and production build. New applications ship the scripts.
- **Server-rendered pages**: `inertia::render("Page/Name", props)` in a Rust handler.
- **SSR (optional)**: built with `npm run build:ssr` and served by `node bootstrap/ssr/app.js`;
  the bundle must exist before the application starts outside debug mode.
- **npm** for JS tasks. Do not mix package managers within a project.

---

## Directory Organization

```
resources/js/
├── pages/          ← Inertia pages mirror the component path
│   ├── Auth/
│   ├── Dashboard/
│   └── Posts/      (Index.tsx, Create.tsx, Edit.tsx, Show.tsx)
├── components/     ← App shell + shared components
│   └── ui/         ← Reusable primitives
├── layouts/        ← Layout wrappers
├── lib/            ← Helpers and shared hooks
└── types/          ← TypeScript types for props and shared shapes
```

**Rules:**

- Pages live in `resources/js/pages/`. The page name passed to `inertia::render` is the path
  without the extension: `"Posts/Show"` renders `resources/js/pages/Posts/Show.tsx`.
- Components are `PascalCase` and live beside their feature until more than one feature uses them.
- Do not invent a new top-level folder without an existing analogue.
- A page component does not fetch data on its own. Props arrive from the handler.

---

## Component Structure

### Canonical Page

```tsx
import { Head, Link } from "@inertiajs/react";

type Post = {
    id: number;
    title: string;
    slug: string;
    published_at: string;
};

interface Props {
    posts: Post[];
}

export default function Index({ posts }: Props) {
    return (
        <>
            <Head title="Posts" />

            <main>
                <div className="flex items-center justify-between">
                    <h1 className="text-xl font-semibold">Posts</h1>
                    <Link href="/posts/create">New post</Link>
                </div>

                <ul>
                    {posts.map((post) => (
                        <li key={post.id}>
                            <Link href={`/posts/${post.id}`}>{post.title}</Link>
                        </li>
                    ))}
                </ul>
            </main>
        </>
    );
}
```

### Component Order

1. Imports.
2. Types and `interface Props`.
3. Component function with a typed props parameter.
4. Derived values and handlers.
5. JSX return.

### Component Rules

- Use function components and hooks. No class components.
- Props are typed with an interface. Never accept an untyped `props` object.
- No unused variables or imports; the type-check gate fails on them.
- A component renders the props it declares. If it needs a different shape, change the handler and
  the type together (see `20-frontend-and-contracts.md`).

---

## Typing Conventions

### TypeScript Types

- Use `interface` for object shapes, `type` for unions and aliases.
- A prop type mirrors the server payload exactly, including `Option<T>` as `T | null`.
- Shared types live in `resources/js/types/`; a page-local type stays in the page until reused.
- Avoid `any`. Use `unknown` and narrow when a shape is genuinely uncertain.

### Strictness

- `npm run types:check` must pass. A type error blocks the production build.
- Do not silence a type error with `as any` or `@ts-ignore`. Fix the type or the payload.

---

## Forms

### `<Form>` for Simple Forms

```tsx
import { Form } from "@inertiajs/react";

export default function CreatePost() {
    return (
        <Form action="/posts" method="post">
            {({ errors, processing }) => (
                <>
                    <div>
                        <label htmlFor="title">Title</label>
                        <input id="title" name="title" type="text" />
                        {errors.title && <p role="alert">{errors.title}</p>}
                    </div>

                    <div>
                        <label htmlFor="body">Body</label>
                        <textarea id="body" name="body" />
                        {errors.body && <p role="alert">{errors.body}</p>}
                    </div>

                    <button type="submit" disabled={processing}>
                        {processing ? "Publishing..." : "Publish"}
                    </button>
                </>
            )}
        </Form>
    );
}
```

### `useForm` for Programmatic State

Use `useForm` when the form needs to modify fields dynamically or reset/transform data before
submission. Read `data`, `setData`, `post`/`put`/`patch`/`delete`, `processing`, and `errors`.

### Form Rules

- Submit through Inertia (`<Form>` or `useForm`), not raw `fetch`/`axios`, so redirects, errors,
  and partial reloads behave correctly.
- Display validation errors from `errors` and disable the submit button while `processing`.
- Validation is authoritative on the server (`Valid<T>`, `07-security.md`). The frontend may add
  UX hints, not authoritative rules.
- A destructive action uses a `DELETE` visit and confirms intent before submitting.
- The form posts to the same handler the server routes; do not hand-build an API URL the handler
  does not serve.

---

## Links, Navigation, and URLs

- Use Inertia's `<Link>` for internal navigation, not a full-page `<a>` reload.
- A non-`GET` link renders a button: `<Link href="/logout" method="post" as="button">`.
- Build URLs from values the server provides (a `route!`-generated URL passed as a prop, or the
  `href` on a model the handler rendered). Do not scatter literal paths that duplicate routing.
- Client-side navigation preserves layout and scroll; a full reload is reserved for leaving the
  application or a deliberate hard reset.

---

## Styling

- Tailwind utility classes inline. Add custom CSS only when no utility expresses the style.
- Conditional classes use a small `cn(...)` helper or template literals, not string concatenation
  scattered across the file.
- Design tokens (colors, spacing, radius) come from the Tailwind theme, not hardcoded hex values.
- Do not add a second styling system alongside Tailwind without an operator decision.

---

## Shared Data and Props

- Data needed on every page (the authenticated user, flash messages) comes from
  `HandleInertiaRequests::share`, not from each handler.
- Keep shared props lean; every response carries them.
- A handler passes exactly the props its page declares. Deferred, lazy, and optional props use the
  Inertia helpers (`inertia::defer`, `inertia::lazy`, `inertia::optional`) rather than an
  always-loaded heavy query.
- A deferred prop callback cannot borrow handler locals; capture owned values with `async move`.

---

## Hooks and Utilities

- A hook starts with `use` and lives beside its feature (`usePostFilters`), not in a generic
  `useHelpers` module.
- A shared hook that more than one feature uses moves to `resources/js/lib/`.
- Keep a hook focused: one concern, one return value shape.
- Do not wrap a library hook in a pass-through hook with no added behavior.

---

## Frontend Testing

- The server contract is tested in Rust (`06-testing.md`), including Inertia page name and props
  with `.assert_inertia().component("Posts/Show").has("post")`.
- Frontend checks run through the project scripts: `npm run types:check` and `npm run check`.
- A page that renders a list, empty state, and error state is verified in those states, not only
  the happy path.
- Keyboard and focus behavior is checked manually for any form or dialog the change touches
  (`20-frontend-and-contracts.md`).

---

## Frontend Quality Gates

The frontend part of the required verification set:

```shell
npm run types:check
npm run check
```

Both must pass before the change is considered done (`10-quality-gates.md`). Fix a failure; do not
disable a rule to make the gate green.

---

## Broken Frontend Patterns (Never Reproduce)

- Fetching data in a page component that the handler should have passed as a prop.
- Hardcoding a URL that duplicates a route the server owns.
- Untyped props or `any` to silence a mismatch.
- Defining authoritative validation in the browser.
- A submit button that stays enabled while the form is processing.
- A destructive action with no confirmation.
- A second styling system next to Tailwind.

---

Cross-references: handler and page contract `03-architecture.md`; cross-layer contract, i18n, and
accessibility `20-frontend-and-contracts.md`; validation authority `07-security.md`; quality gates
`10-quality-gates.md`.
