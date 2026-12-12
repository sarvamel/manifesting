# 12 — Project-Specific: Package Name Registry

Scope: PROJECT-SPECIFIC. Canonical ledger of accepted package stems, plus reference ideas derived
from ecosystem names, for package crates in the organization.

Source: operator instruction, 2026-12-11. This is an organization naming policy, not framework
documentation; it does not depend on a `laravel-rust` version.

## 1. Purpose

Every package crate carries a stem made of two concatenated food or botanical words. The operator
accepts each stem, and this file records what is already taken. A name accepted in one project
becomes a reference for the next project: the ledger is the shared memory for naming.

Read this file before proposing a name. Record the accepted name after the operator confirms it.

## 2. Rule

A package stem MUST:

- be exactly two words, concatenated with no separator (`nanasmuda`, not `nanas-muda`, `nanas muda`,
  or `nanas_muda`);
- use lowercase ASCII letters only and match `^[a-z]+$`: no hyphen, underscore, space, digit, or
  uppercase letter inside the stem;
- read as a fruit, tree, flower, food, or drink name. A modifier plus a domain word is allowed
  (`dark` + `cocho`, `butter` + `scotch`, `everything` + `bagel`); the compound carries the domain,
  not each component;
- read as an edible or botanical compound, not as a company, product, or framework name. The
  operator decides whether a pairing is absurd enough; prefer the surprising pairing over the tidy
  one;
- pass the naturalness screen in section 3: absurd in combination, natural in grammar, and readable
  as a plausible dish, drink, preparation, or produce variety (`kopisusu`, `tempekecap`,
  `jambupotong`), never as word salad or a fantasy phrase (`durianterbang`, `nasikaca`);
- be absent from the `active` and `retired` rows in section 5. Those stems are never reused; a
  `reference` row is an idea, not a reservation, and may be proposed for acceptance.

The template fixes the suffix. The three identities derive from one accepted stem:

| Identity | Value | Used for |
| --- | --- | --- |
| GitHub repository | `<stem>-laravel-rust` | clone URL, repository metadata, checkout directory |
| Crate | `<stem>-laravel` | Cargo dependency, `cargo -p`, imports (`<stem>_laravel`) |
| Self-reference | `<stem>` | commands (`<stem>:greet`), env prefix (`<STEM>_*`), route and view namespaces, `<Stem>ServiceProvider`, `<Stem>Config`, table names (`<stem>_<table>`), migration file names, explicit index and constraint names, and idempotency, cache, or event key prefixes (`<stem>:…`) |

`<Stem>` is the stem with its first letter uppercased, as the initialization script derives it:
`nanasmuda` becomes `NanasmudaServiceProvider`, not `NanasMudaServiceProvider`. The two-word split is
semantic, not visible in the identifier.

## 3. Naturalness screen

Shape and domain are not enough. A stem MUST also pass the naturalness screen: absurd in
combination, natural in grammar. A native speaker must read it as something a person could order,
buy at a market, or name as a produce variety.

PASS: `kopisusu` (coffee with milk), `ayamgoreng` (fried chicken), `tempekecap` (tempeh in soy
sauce), `jambupotong` (cut guava), `kopijahe` (ginger coffee).

FAIL: `durianterbang` (`terbang` = to fly: not edible, not a preparation or an attribute of
durian), `nasikaca` (`kaca` = glass: inedible).

Check the second word. It must be one of:

- edible (`susu`, `kecap`, `jahe`, `gula`);
- a preparation (`goreng`, `bakar`, `panggang`, `potong`);
- a natural state or attribute (`muda`, `merah`, `manis`, `biru`);
- a complementary ingredient that naturally pairs with the first word (`susu` with `kopi`, `jahe`
  with `kopi`).

Random juxtaposition, fantasy images, animals, objects, and abstract nouns fail even when the shape
is correct. A real dish, drink, or variety name passes even when the pairing surprises
(`tempekecap`, `jambupotong`). Absurdity is the goal; word salad is not.

## 4. Propose and accept a name

1. Read section 5 and reject any stem that is `active` or `retired`. A `reference` row may be
   proposed; it is not reserved.
2. Pick two components that form a fruit, tree, flower, food, or drink compound and join them.
   Check the shape and the naturalness screen before proposing.
3. Propose the stem to the operator with its two components, its domain, and the three derived
   identities. Wait for explicit acceptance. An agent MUST NOT accept its own name.
4. After acceptance, record the stem in `MASTER_BUILD_SPECIFICATION.md` and add the row to
   section 5 in the same change. If a `reference` row already carries the stem, change its status to
   `active` and set the acceptance date instead of adding a duplicate.
5. Initialize the package with `scripts/init-package.sh <stem>-laravel <stem>`.

In a consumer project the canonical ledger is the copy in this pack, not the local
`ai-instructions/` copy. Send the new row to the manifesting repository through a pull request (or
hand it to the operator) so the next project sees it. A private ledger that drifts from this file is
not a registry.

A crate name that breaks the shape, reuses an `active` or `retired` stem, or skips operator
acceptance is a fatal error. STOP before creating or renaming the package. Detail: `05-naming.md`
section 5.1, `01-governance.md` invariant 15, and `11-forbidden-behavior.md` section 9.

## 5. Names

| Stem | Components | Domain | Crate | Note | Status | Accepted |
| --- | --- | --- | --- | --- | --- | --- |
| `nanasmuda` | nanas + muda | fruit | `nanasmuda-laravel` | operator | active | 2026-12-11 |
| `salakpondoh` | salak + pondoh | fruit | `salakpondoh-laravel` | operator | active | 2026-12-11 |
| `ayamgoreng` | ayam + goreng | food | `ayamgoreng-laravel` | operator | active | 2026-12-11 |
| `butterscotch` | butter + scotch | food | `butterscotch-laravel` | operator | active | 2026-12-11 |
| `matchalatte` | matcha + latte | drink | `matchalatte-laravel` | operator | active | 2026-12-11 |
| `manggoyakult` | manggo + yakult | drink | `manggoyakult-laravel` | operator | active | 2026-12-11 |
| `thaitea` | thai + tea | drink | `thaitea-laravel` | operator | active | 2026-12-11 |
| `darkcocho` | dark + cocho | food | `darkcocho-laravel` | operator | active | 2026-12-11 |
| `everythingbagel` | everything + bagel | food | `everythingbagel-laravel` | ecosystem idea | reference | 2026-12-11 |

`everythingbagel` takes `everything` as a modifier, the real name of a bagel style, so it passes the
naturalness screen. The earlier ideas `depotduren`, `manifestmochi`, and `sarvamelon` were removed:
`depot` is a place, `manifest` an abstract noun, and `sarva` a fragment, so each fails the
naturalness screen. The ledger records the stem, not the source repository, so a package repository
never names a package above it (`01-governance.md` invariant 13).

Status values:

- `active`: the stem is in use or reserved for a package that is being created. Never reuse it.
- `retired`: the package was renamed or removed. The row stays so the name cannot return as a
  surprise; never reuse it.
- `reference`: an idea recorded for inspiration. Not reserved, not bound to a package. It becomes
  `active` when the operator accepts it for a package.

The date column records when the stem was accepted or, for a `reference` row, when it was recorded,
in `YYYY-MM-DD`.

## 6. Shape and registry check

Run from the manifesting repository root before proposing a stem:

```sh
stem=nanasmuda
printf '%s\n' "$stem" | grep -Eq '^[a-z]+$' || echo "invalid shape: $stem"
if grep -Fq "| \`$stem\` |" packs/laravel-rust/12-project-specific/package-names.md; then
  echo "already in the ledger: $stem (read its status)"
fi
```

A ledger hit is not automatically a rejection. Read the row: `active` or `retired` means reserved;
`reference` means the idea is recorded and may still be proposed.

The two-word split and the domain are a semantic check: read the stem and name the two components.
The shape check cannot see a missing second word.

## 7. Verification

- The stem matches `^[a-z]+$` and holds exactly two concatenated words. The registry row records the
  split.
- The compound reads as a fruit, tree, flower, food, or drink name, and the registry row records the
  split.
- The stem passes the naturalness screen: the second word is edible, a preparation, a natural state,
  or a complementary ingredient.
- The stem was not `active` or `retired` before acceptance, and the row became `active` after it.
- The crate, repository, and self-reference derive from the same accepted stem.
- Every table, migration file, explicit index, and key prefix starts with the full stem, never a
  shortened form (`salakbali_contacts`, `lecibangkok:order:…`).
- `just test-template` passes after the rename or initialization.
