# AGENT WORKFLOW: Mandatory Development Process

Every code change MUST follow this workflow. Do not skip steps. Do not reorder steps.

---

## Workflow Steps

```
READ BUILD SPECIFICATION
    ↓
UNDERSTAND
    ↓
INSPECT
    ↓
FIND ANALOGUES
    ↓
PLAN
    ↓
IMPLEMENT
    ↓
STATIC ANALYSIS
    ↓
TEST (only if asked)
    ↓
DIFF REVIEW
    ↓
STYLE REVIEW
    ↓
FINALIZE
```

---

## Step 0: READ BUILD SPECIFICATION

Before anything else (even UNDERSTAND), the project's build specification MUST be available:

1. Read `MASTER_BUILD_SPECIFICATION.md` at the project root (see root `ai-instructions.md`, section 12).
   Treat it as the authoritative, precise project definition: names, features, database design, conventions, dependencies, business flows.
2. **If the file does not exist: STOP.** Do not guess. Ask the operator/programmer detailed questions
   (features, entities, DB design, conventions), then create `MASTER_BUILD_SPECIFICATION.md` completely,
   in detail, and precisely. Confirm it with the operator before considering it valid.
3. Only proceed to UNDERSTAND once the specification is read (or created and confirmed).

**Violation equals total failure**: never write code without the build specification.

---

## Step 1: UNDERSTAND

Before writing any code:

0. `MASTER_BUILD_SPECIFICATION.md` at the project root has been read (or created via detailed
   operator Q&A), Step 0. Never skip it.
1. Read the user's request completely. Do not assume intent.
2. Identify the domain context (if applicable: project-specific contexts from the spec).
3. Identify which layers are involved (Route, Handler, Action, Model, Migration, Job, Service, Frontend).
4. Understand what the feature is supposed to do.
5. Load the relevant installed skill from `.agents/skills/` and open the framework guide for the
   feature area before choosing an API (handlers, validation, models, queries, migrations,
   testing). The installed crate version is the source of truth.

**Decision tree:**

```
Is MASTER_BUILD_SPECIFICATION.md present at the project root?
├── NO → STOP. Ask the operator detailed questions, create the file
│        (complete, detailed, precise), get confirmation, then continue.
└── YES (or created) → Proceed.

Is this a new feature or modification?
├── New feature
│   ├── Does the project have an existing analogue for this feature type?
│   │   ├── YES → Go to Step 3 (Find Analogues)
│   │   └── NO → Identify required layers, check pack conventions
│   ├── Is the operation a reused multi-step domain flow?
│   │   ├── YES → Extract an action function under src/actions/
│   │   └── NO → Keep it in the handler as a short, linear body
│   └── Does it need input validation?
│       ├── YES → Typed input struct with #[laravel::input] + Valid<T>
│       └── NO → Handler argument only (do not add an empty input struct)
├── Modification
│   ├── Which files are affected?
│   └── Is the modification within scope of the original feature?
└── Bug fix
    ├── Can you reproduce the issue?
    └── What is the root cause?
```

**Necessity rule (see `03-architecture.md`):** an action function exists only when the operation is
multi-step and reused, or when keeping it in the handler would bury the HTTP exchange. A handler
that does not read a body does not get an input struct. A single model call does not need an
action. Every item written must be used by the use case.

---

## Step 2: INSPECT

Search the codebase for existing patterns. The codebase is the authority.

```
1. Check MASTER_BUILD_SPECIFICATION.md for the feature's shape
2. Check src/routes/ (web.rs, api.rs) for existing routes and naming
3. Check src/http/handlers/ for the resource module and its neighbours
4. Check src/actions/ for an existing domain action
5. Check src/models/ for the model, its relationships, policy, and factory
6. Check database/migrations/ for existing schema and conventions
7. Check src/jobs/, src/services/, src/events/, src/listeners/ when relevant
8. Check tests/ for the existing test style and fixtures
9. Check resources/js/pages/ when the feature has a frontend surface
```

**Rule:** ALWAYS inspect before creating. Never create something that already exists.

---

## Step 3: FIND ANALOGUES

Find the closest existing implementation to what you need to build. If no analogue exists in the
project's code, use the installed framework skill for the idiomatic shape, then the canonical
snippets in `12-project-specific/canonical-snippets.md` as the project form.

**Decision tree:**

```
What type of feature are you building?
├── CRUD resource → Look at the canonical resource handler module (index/store/show/update/destroy)
├── Sub-resource or non-CRUD verb → New resource module (e.g. published_posts), not a custom verb
├── Multi-step domain flow → Action function under src/actions/
├── Read-only list with filters → Typed Query<T> struct + model query
├── Data access → Model query / scope / relationship form
├── Background work → Job form (src/jobs/) or workflow form (src/workflows/)
├── Scheduled work → Thin console callback (src/console/)
├── External API call → Service (src/services/) or queued job
└── Custom feature → Find the closest analogue and adapt
```

The analogue determines your implementation pattern. Follow it character-for-character.

---

## Step 4: PLAN

Before writing code, plan:

1. List every file that needs to be created or modified.
2. Identify the exact patterns to follow from the analogue.
3. Note any deviations and justify them.
4. Ensure scope discipline: no unrelated changes.

**Scope discipline rule:** Unless explicitly asked, implementation should stop at the handler plus
the model/action/migration it needs. Do not create Inertia pages, frontend components, jobs, or
console commands unless explicitly requested.

---

## Step 5: IMPLEMENT

Write code following the analogue exactly:

1. Create/modify files in order of dependency: Migration → Model (with factory and policy) →
   Action (only if needed) → Handler + typed input → Route → Frontend (only if requested).
2. Declare every new module in `src/lib.rs` and every new file in its `mod.rs`. Rust silently
   skips an undeclared module; nothing in it compiles or runs.
3. Follow naming conventions exactly.
4. Match code style character-for-character.
5. Reuse existing types, scopes, and helpers instead of introducing a second way to do the same job.
6. Do NOT add comments unless asked.
7. Do NOT add types, parameters, or fields not present in the analogue unless the use case requires them.
8. Propagate errors with `?`. Do not add `unwrap()`/`expect()` on user input, I/O, or database
   results (see `04-coding-standards.md`).

---

## Step 6: STATIC ANALYSIS

Run the project's static analysis before considering the code done:

```bash
cargo clippy --all-targets --all-features -- -D warnings
cargo fmt --check
```

When the project has a frontend, also run the command its `package.json` defines (commonly
`npm run check`, which type-checks and formats).

Fix any issues found. Do not proceed until static analysis and formatting pass.

---

## Step 7: TEST (only if explicitly asked)

If the user asks to run tests:

1. Run only the relevant test(s):

   ```bash
   cargo test <test_name>
   ```

2. Do NOT run the full test suite unless explicitly asked.
3. If tests fail, fix only the code related to the current feature.

---

## Step 8: DIFF REVIEW

Review all changes:

1. Verify only intended files were modified.
2. Verify no unrelated code was changed.
3. Verify patterns match analogue code.
4. Verify naming conventions are followed.
5. Verify no secrets or sensitive data were added.
6. Verify no debug output, `todo!()`, or unused code was left behind.

---

## Step 9: STYLE REVIEW

Verify code style:

1. Rust: `cargo fmt` clean, `clippy` clean under the project's configuration.
2. Import ordering matches rustfmt output.
3. Indentation is consistent (rustfmt, `.editorconfig`).
4. No dead code: no unused imports, unused parameters, unused fields, or functions nothing calls.
5. Frontend (when present): the project's `npm run check` passes; TypeScript has no implicit `any`.

---

## Step 10: FINALIZE

Before considering work complete, verify ALL of the following:

1. All files created/modified are necessary.
2. Code follows all project conventions.
3. Static analysis and formatting pass.
4. No speculative changes were made.
5. Scope is limited to the requested feature.
6. Self-audit against the Master Self-Audit Checklist (root `ai-instructions.md`, section 10).

---

## Feature Implementation Checklist (CRUD)

For a new CRUD feature:

- [ ] Migration created (forward-only, correct constraints and indexes)
- [ ] Model created with typed columns, relationships, policy, and factory in the same file
- [ ] Input struct created with `#[laravel::input]` and `Valid<T>` (ONLY if a body is read)
- [ ] Query struct created with `#[laravel::query]` and `Query<T>` (ONLY if filters are read)
- [ ] Action function created ONLY for a reused multi-step domain flow
- [ ] Handlers created: index, create, store, show, edit, update, destroy (as needed)
- [ ] Routes registered in the correct route file (`web.rs` or `api.rs`), or via `resource!`
- [ ] Authorization enforced with a policy/gate on the server (not only in the UI)
- [ ] Frontend pages created (if requested): Index, Create, Edit, Show
- [ ] Tests created (if asked), using `#[laravel::test]` and `refresh_database`
- [ ] No dead code: no unused struct, field, parameter, import, or function
- [ ] No `unwrap()`/`expect()` on fallible input or database results

---

## When Encountering Issues

If you encounter a clear technical blocker that prevents completing the task:

1. State the problem clearly.
2. Propose the minimal fix required.
3. Get user confirmation before fixing.
4. Focus on making existing code work as intended.
5. Do not introduce new patterns or make large refactors.
6. Do not fix issues that are not directly related to the current task.
