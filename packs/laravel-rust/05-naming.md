# 05 — Naming

Scope: UNIVERSAL + PROJECT-SPECIFIC. Names for application artifacts, framework concepts, the
mandatory two-word package stem, and the three package identities.

## 1. Rust identifiers

| Artifact | Convention | Example |
| --- | --- | --- |
| Type, struct, enum, trait | `UpperCamelCase`, domain noun | `PostPolicy`, `InvoiceExport` |
| Function, method, module, file | `snake_case`, verb for operations | `publish_post`, `handle_inertia_requests` |
| Local variable | `snake_case`, specific | `published_posts`, not `data` |
| Constant / static | `SCREAMING_SNAKE_CASE` | `MAX_ATTEMPTS` |
| Predicate | `is_`, `has_`, `can_`, `should_` | `is_expired`, `can_update` |
| Handler module | plural resource noun | `published_posts.rs`, `project_archives.rs` |
| Test file | resource or behavior | `tests/posts.rs`, `tests/published_posts.rs` |
| Migration file | timestamped snake_case description | `2026_10_27_143000_create_posts_table.rs` |

Rules:

- Name types with domain nouns, operations with verbs.
- Drop the repeated noun when the module or receiver already supplies it: `actions::posts::publish`
  reads better than `actions::posts::publish_post` when the module is the domain.
- Keep function names short when context is clear.
- Do not use generic names: `process`, `handle_data`, `manager`, `mgr`, `helper`, `util`.
- Keep a model, its enums, its policy, and its factory in `src/models/<model>.rs`, ordered model,
  policy, factory, and re-export from `src/models/mod.rs`.

## 2. Routes and URLs

- Resource routes use the plural resource noun.
- Handler names match the seven actions: `index`, `show`, `create`, `store`, `edit`, `update`,
  `destroy`.
- Non-CRUD operations become sub-resources, not custom verbs on the parent resource.
- Route URLs are generated with route helpers in tests and redirects, not hardcoded path strings
  where a helper exists.

## 3. Database names

- Tables are plural `snake_case`.
- Columns are `snake_case`.
- Foreign keys are `<singular>_id`.
- Index names describe the columns and purpose; keep them under the database identifier limit.
- Framework-managed tables use the framework macros rather than hand-written schemas.

## 4. Configuration and environment

- Environment variables use a project-specific uppercase prefix, for example `NANASMUDA_GREETING`.
- Config struct fields are `snake_case` and match the concept they configure.
- Do not use generic unprefixed names such as `GREETING` or `APP_MODE`.

## 5. The three package identities

A package created from the everything template has three names. Keep them distinct and derive all
three from one accepted stem. The examples use the registered stem `nanasmuda`; the ledger is
`12-project-specific/package-names.md`.

| Identity | Example | Used for |
| --- | --- | --- |
| GitHub repository | `nanasmuda-laravel-rust` | clone URL, repository metadata, checkout directory |
| Crate | `nanasmuda-laravel` | Cargo dependency, `cargo -p`, imports (`nanasmuda_laravel`) |
| Self-reference | `nanasmuda` | commands (`nanasmuda:greet`), env prefix (`NANASMUDA_*`), route and view namespaces, `NanasmudaServiceProvider`, `NanasmudaConfig` |

The initialization script derives the self-reference by removing a trailing `-laravel`; pass the
second argument when that default is wrong.

### 5.1 Package stem: two concatenated food or botanical words

Organization policy, source: operator instruction (2026-12-11). This rule is not framework-derived.

A package stem MUST be exactly two words, concatenated with no separator, lowercase ASCII letters
only, MUST read as a fruit, tree, flower, food, or drink name, and MUST pass the naturalness screen.

- Shape: `^[a-z]+$`. No hyphen, underscore, space, digit, or uppercase letter inside the stem.
- The two-word split is semantic, not visible in the string: `nanasmuda` is `nanas` + `muda`,
  `matchalatte` is `matcha` + `latte`.
- The compound MUST read as a fruit, tree, flower, food, or drink name. A modifier plus a domain
  word is allowed (`dark` + `cocho`, `butter` + `scotch`, `everything` + `bagel`); the compound
  carries the domain, not each component.
- The stem MUST read as an edible or botanical compound, not as a company, product, or framework
  name. Prefer the surprising pairing over the tidy one; the operator decides whether a pairing is
  absurd enough.
- The stem MUST pass the naturalness screen: absurd in combination, natural in grammar. The second
  word must be edible, a preparation (`goreng`, `bakar`, `potong`), a natural state or attribute
  (`muda`, `merah`, `manis`), or a complementary ingredient (`susu`, `jahe`, `kecap`). `kopisusu`,
  `tempekecap`, and `jambupotong` pass; `durianterbang` and `nasikaca` fail. Word salad is not
  absurdity.
- The template fixes the suffix: crate `<stem>-laravel`, repository `<stem>-laravel-rust`,
  self-reference `<stem>`. The two-word rule applies to the stem, not to the `-laravel` suffix.

Accepted examples from the registry: `nanasmuda`, `salakpondoh`, `ayamgoreng`, `butterscotch`,
`matchalatte`, `manggoyakult`, `thaitea`, `darkcocho`. The registry also lists the `reference` idea
`everythingbagel`; it is inspiration, not a reserved stem.

Before proposing a stem:

1. Read the registry at `12-project-specific/package-names.md`.
2. Reject a stem that is `active` or `retired`. A `reference` row may be proposed; it is not
   reserved.
3. Propose the stem to the operator with its two components, its domain, and the three derived
   identities. Wait for explicit acceptance. An agent MUST NOT accept its own name.

After acceptance, record the stem in `MASTER_BUILD_SPECIFICATION.md` and add it to the canonical
registry (or promote its `reference` row to `active`) in the same change. In a consumer project,
send the new row to the manifesting repository through a pull request; a private ledger that drifts
from the canonical file is not a registry.

A package name that breaks the shape, reuses an `active` or `retired` stem, or skips operator
acceptance is a fatal error. STOP before creating or renaming the package. Detail:
`01-governance.md` invariant 15 and `11-forbidden-behavior.md` section 9.

## 6. Skill and module names

- Skill IDs are lowercase kebab-case and match their directory.
- Module files keep the pack's numbered naming: `01-governance.md` through `21-*.md`, with 12 reserved
  for project-specific files.
- Do not rename a module without updating every reference in the pack, the README, and the root
  repository index.

## 7. Source file names

One implementation per file, and the file carries that implementation's name. In `src/models/` only a
model is a file of its own:

| Directory | File name |
| --- | --- |
| `src/models/` | the model in snake_case: `stock_movement.rs` for `StockMovement`, including the `MovementKind` enum it types |
| `src/actions/` | the function: `publish_post.rs` |
| `src/console/` | the command verb: `expire.rs` |
| `src/support/` | the function: `normalize_sku.rs`, or the input/value type under `types/` |
| `src/services/` | the public method: `charge.rs` |

- A file holding two public functions is named after neither; split it. Two models belong in two
  files; a model and the enum it types share one.
- An enum that types a model column is not a file of its own under `src/models/`. An input DTO or
  value object lives in `src/support/`, never in `src/models/`.
- Module roots keep the framework name `mod.rs` and hold declarations, re-exports, and at most one
  type with its constructor.
- File names are `snake_case`; directory names use the layer or domain noun, not abbreviations.

## 8. Prohibited names

- `helpers`, `common`, `utils` as catch-all modules.
- A file that holds two models or two unrelated functions.
- An enum, input DTO, or value object with its own file under `src/models/`.
- A file named after a directory (`models.rs`, `helpers.rs`) when it aggregates several
  implementations.
- `manager`, `service` as a suffix when a domain noun would be clearer.
- Abbreviations that are not established in the project.
- Names that encode a temporary state (`new`, `old`, `v2`) without a migration reason.
- A package stem that is not a two-word compound that reads as a fruit, tree, flower, food, or drink
  name.
- A stem that fails the naturalness screen: an inedible, animal, object, or abstract second word, or
  word salad (`durianterbang`, `nasikaca`).
- A package stem that is `active` or `retired` in `12-project-specific/package-names.md`.
- A company, product, or framework name used as a package stem.

## 9. Verification

- New identifiers follow the table.
- Every file under `src/models/` is a model; every other source file holds one implementation and is
  named after it.
- Package names use all three identities correctly.
- Every package stem is a two-word food or botanical compound, passes the naturalness screen, was not
  `active` or `retired` in the registry before acceptance, and is recorded as `active` after it.
- No generic catch-all module was introduced.
- Cross-references to renamed modules were updated everywhere.
