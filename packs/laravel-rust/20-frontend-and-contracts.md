# FRONTEND, CONTRACTS & UX: The User-Facing Surface

Frontend bugs that escape a review are the most visible kind: the user sees them. These four skills
keep the Inertia/React/TypeScript surface truthful to the Rust backend, accessible, and honest in
its errors. `14-frontend.md` defines the stack and component conventions; this module adds the
cross-layer skills.

---

## 1. Frontend ↔ Backend Contract Discipline

The frontend never invents the shape it expects: the shape is derived from the real backend.

- **Types come from sources, not memory.** A TypeScript type for a page prop is written from the
  handler's `props!` keys or props struct, not from a guess. If the handler changes the prop, the
  type changes in the same change.
- **Page props are an explicit contract.** Each Inertia page declares the props it receives; shared
  props come from `HandleInertiaRequests::share`. The handler passes exactly those keys.
- **One change, both sides, same PR.** Renaming a prop, changing a status value, or moving a route
  updates the frontend type and every consumer in the same change. A component reading a prop that
  does not exist is a broken contract, not a follow-up.
- **Dates and numbers cross the boundary deliberately.** Pick one serialization contract and state
  it: timestamps as RFC 3339 strings, money as a decimal string or integer minor units, never a
  float. The frontend parses explicitly; the edge does not shift a timezone silently.
- **Unknown shapes get declared, not silenced.** Destructure the validated fields. An optional
  prop is typed optional (`T | null`), not `any`. A leftover field is confirmed absent, not cast.

---

## 2. UI Text & Localization

User-facing strings are application data, not code spices.

- **All user-facing strings live in one place.** Use the project's localization layer if it has
  one; otherwise a single copy module is the source of truth. Hardcoded prose scattered across
  components is a violation (`11-forbidden-behavior.md`).
- **Keys carry intent.** `validation.slug_taken`, `notifications.post_published`, chosen once and
  reused. Do not duplicate the same text under different keys.
- **Localized formatting.** Dates, numbers, currency, and pluralization use the platform
  formatters (`Intl.DateTimeFormat`, `Intl.NumberFormat`), not hand-concatenated strings.
- **Dynamic values are parameters.** Interpolate user content only through the translation
  parameter mechanism, with escaping. Never concatenate raw user input into rendered text.
- **A copied screen is re-checked.** A skeleton copied from an older page is scanned for leftover
  hardcoded strings before it ships.

---

## 3. Accessibility & Form UX

Reachability and keyboard operability are requirements for production UI, not polish.

- **Every input has a label.** A real `<label htmlFor>` tied to the field's `id`. An accessible name
  is mandatory, not an `aria-label` patch on an unlabeled control.
- **Keyboard-first.** Tab order matches visual order. A modal or drawer traps focus and restores it
  on close. No interaction is clickable but not keyboard-operable.
- **State is communicated.** Disabled and loading states are visible and announced (`disabled`,
  `aria-busy`); a submit button is never clickable while the form is processing. Inline validation
  text is associated with its field (`aria-describedby`, `role="alert"`).
- **Contrast and hierarchy.** Text contrast meets the base threshold. Color is never the only
  signal; pair it with text or an icon (`14-frontend.md` styling conventions).
- **A11y is a probe, not an afterthought.** Run a keyboard pass on any form or dialog the change
  touches as part of the end-to-end check (`21-state-delivery-environment.md`).

---

## 4. Error Contract Discipline

Errors are a contract between server and UI. Both sides agree on what failure looks like.

- **Never swallow an error.** An empty `catch`, a silent `.catch(() => {})`, or an ignored
  `Result` without a stated reason is forbidden (`11-forbidden-behavior.md`). If an error is
  absorbed deliberately, the decision log records why (`17-agent-discipline.md`).
- **The server returns the correct status.** Validation `422`, not found `404`, denied `403`,
  unauthenticated `401`, rate limited `429`, through `Valid<T>`, policies, and `abort`/`abort_with`
  (`07-security.md`). The frontend maps by status, not by guessing from a message.
- **One error shape.** Validation errors arrive as the field map Inertia exposes through `errors`;
  a general failure arrives as a page-level message. No raw stack trace, driver error, or SQL text
  reaches the client.
- **Inertia responses stay Inertia.** A handler that a page calls returns a redirect, an Inertia
  page, or an error page, not a raw JSON blob the client must special-case.
- **Error paths are probed.** Assert the status, the user-facing message, and that no partial state
  was written (`06-testing.md`, `18-planning-and-safe-change.md`).

---

Cross-references: stack and component conventions `14-frontend.md`; handler and page contract
`03-architecture.md`; validation and authorization `07-security.md`; error-path probes
`15-edge-cases.md`, `18-planning-and-safe-change.md`; end-to-end verification
`21-state-delivery-environment.md`.
