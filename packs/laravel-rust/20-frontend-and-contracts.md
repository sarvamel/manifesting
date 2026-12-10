# 20 — Frontend and Contracts

Scope: CONDITIONAL. The contract between Rust handlers and React pages, plus text and accessibility
rules that affect the contract.

## 1. Props are a contract

- Every prop sent with `props! { ... }` must have a matching field in the page's TypeScript type.
- Derive types from the real payload; do not widen everything to `any` to silence a mismatch.
- Keep props minimal. A page gets what it renders, not the whole model.
- Renaming a prop is a breaking change: update the handler, the type, the component, and the test in
  the same change.
- Do not add a client-side fetch for data the page already receives, unless the page must refresh
  independently.

## 2. Redirect and flash contract

- A successful mutation returns a redirect, not a rendered page.
- Validation failures redirect back with errors attached; the form renders them on the matching
  field.
- Flash messages are read from the shared props and type-checked before rendering.
- A failed authorization returns the status the policy decides (`403`, or `404` when existence must
  be hidden), not a client-side redirect.

## 3. JSON contract

When the project exposes JSON instead of Inertia pages:

- Keep one error shape for validation, authorization, and not-found responses.
- Include a stable machine-readable key plus a human-readable message.
- Do not expose stack traces, SQL, or internal identifiers.
- Document pagination and filter parameters in one place.
- Keep the status code and the body consistent.

## 4. Query and pagination contract

- Filter and search structs use `#[laravel::query]`.
- Lenient fields fall back cleanly on a bad or blank value; required fields fail with a validation
  error.
- Pagination has a deterministic order and a stable page contract.
- The frontend and backend use the same parameter names.

## 5. Text and i18n

- Follow the project's existing text convention before introducing one.
- Do not scatter duplicate user-facing strings across components; keep them in the project's chosen
  location.
- Do not invent marketing claims, statistics, testimonials, or availability numbers in interface
  copy.
- Keep error messages specific: say what failed and what the user can do.
- When the project supports multiple locales, add the new string to every locale it ships.

## 6. Accessibility

- Every input has a visible label.
- Errors are associated with the input and announced.
- Focus is visible, and focus moves to the first error after a failed submit.
- Modals trap focus and restore it on close.
- Status is not conveyed by color alone.
- Interactive elements are reachable by keyboard and have an accessible name.

## 7. Loading and failure states

- Deferred props render a loading state until defined.
- A failed request shows an error state with a retry path.
- A disabled submit shows processing state and prevents a double submit.
- Empty lists show an empty state, not a blank panel.

## 8. Verification

- Props and types match.
- Mutation responses redirect; validation errors land on the right field.
- The error shape is consistent.
- Text and accessibility rules are applied.
- Loading, empty, and failure states exist.
