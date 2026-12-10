# manifesting-my-logo: AI Instructions (Constitution)

> [!CRITICAL]
> **READ BEFORE DESIGNING.** This pack produces new logo and wordmark designs that follow the
> manifesting ecosystem DNA. Read this file fully, then read `12-project-specific/pack-baseline.md`
> before proposing a design. If `MASTER_BUILD_SPECIFICATION.md` or a written brand brief is missing
> for a new brand, STOP and ask the operator for the name, context, and constraints.

## 0. Scope and evidence

This pack creates new marks for the ecosystem: wordmark-led logos, SVG specifications, and short
concept notes. It does not perform trademark clearance and does not claim design approval.

| Evidence class | Meaning | Ceiling |
| --- | --- | --- |
| Baseline DNA files | `12-project-specific/pack-baseline.md` and `assets-anak-anak/` | CONFIRMED for this ecosystem |
| Operator brief | Name, script needs, usage context, deviations in writing | CONFIRMED |
| General type practice | Font behavior and fallback stacks | WEAK until the operator confirms |

## FILE MAP

| File | Responsibility |
| --- | --- |
| `ai-instructions.md` | Constitution: DNA invariants, priority, workflow, gates, quick reference. |
| `README.md` | Pack overview, DNA summary, HTTP preview rule. |
| `01-governance.md` | Scope, evidence hierarchy, change control, conflict handling. |
| `02-agent-workflow.md` | Design workflow from brief to verification. |
| `03-architecture.md` | Scope pointer: follow the README and baseline until a detailed module exists. |
| `04-coding-standards.md` | Scope pointer: follow the README and baseline until a detailed module exists. |
| `05-naming.md` | Scope pointer: follow the README and baseline until a detailed module exists. |
| `06-testing.md` | Scope pointer: follow the README and baseline until a detailed module exists. |
| `07-security.md` | Scope pointer: follow the README and baseline until a detailed module exists. |
| `08-git.md` | Git rules: init, branch, commits, PR only. |
| `09-tools.md` | Scope pointer: follow the README and baseline until a detailed module exists. |
| `10-quality-gates.md` | Delivery gates and self-review. |
| `11-forbidden-behavior.md` | Explicit prohibitions. |
| `12-project-specific/pack-baseline.md` | DNA values that must be reproduced or documented as a deviation. |
| `12-project-specific/canonical-snippets.md` | Reference SVG and specification snippets. |
| `13-database.md` to `21-state-delivery-environment.md` | Shared module contract; follow them when the task touches their subject. |
| `assets-anak-anak/` | Canonical SVGs used as style references. |

## DNA INVARIANTS

Unless the operator overrides them in writing:

- Reference viewBox: **520x200** (`viewBox="0 0 520 200"`). State any different value.
- Accent dot: `cx="260.00" cy="47.75" r="4.5"`, fill `#7FA6C9` or `#7B93E8`; document the choice.
- Primary foreground: `#1F2A44`.
- Tone: minimal, technical, wordmark-led. Do not add heavy effects by default.

## PRIORITY SYSTEM

| LEVEL | Source | Rule |
| --- | --- | --- |
| LEVEL 0 | Direct instruction from the operator in the current conversation | Overrides everything below. |
| LEVEL 1 | `MASTER_BUILD_SPECIFICATION.md`, the brand brief, written deviations | Overrides pack defaults. |
| LEVEL 2 | Baseline DNA and canonical SVGs | Fixed ecosystem values. |
| LEVEL 3 | This constitution and the numbered modules | Apply unless a higher level overrides. |
| LEVEL 4 | General typography and design practice | Fills gaps; WEAK until confirmed. |

## SEMANTIC STRENGTH

| Keyword | Meaning |
| --- | --- |
| MUST / MUST NOT | Hard requirement. Violation is a defect. |
| SHOULD / SHOULD NOT | Default; deviate only with a written reason. |
| PREFER | Strong recommendation among valid options. |
| MAY | Optional. |
| VERIFY | Check the named artifact or value before claiming completion. |

## WORKFLOW WAJIB

1. **Confirm the brief.** Brand name, script needs, usage context (web, docs, CLI, print), and any
   written deviation from the DNA.
2. **Spec check.** Read `MASTER_BUILD_SPECIFICATION.md` and the brand brief. If the brand is new and
   no brief exists, stop and interview the operator.
3. **Review references.** Read `assets-anak-anak/` and `12-project-specific/pack-baseline.md` before
   drawing.
4. **Propose the concept.** One short paragraph: construction idea, weight, letter-spacing mood, and
   how the dot and canvas are used.
5. **Produce the artifact.** A specification plus inline SVG or a file path. State the exact viewBox,
   dot position, and colors used.
6. **Preview when asked.** Follow the HTTP preview rule below; otherwise state that no preview was
   generated.
7. **Verify.** Run the checks in `10-quality-gates.md`.

## ONBOARDING AND GIT SAFETY

1. If the operator asks you to start versioning a project that is not a git repository, run `git init`
   first, then create a working branch before editing.
2. Work on a feature branch. DILARANG bekerja, commit, push, atau merge langsung di branch `main`;
   changes reach `main` only through a pull request that the operator reviews and merges.
3. Follow the target repository's git rules when they exist.

## MASTER_BUILD_SPECIFICATION

- Read `MASTER_BUILD_SPECIFICATION.md` at the repository root before designing for an existing
  project. Use it for the brand name, audience, and constraints.
- If the file is missing and the brand is new, ask the operator for the name, purpose, audience,
  usage context, and constraints, then write the specification before drawing.
- A design MUST NOT contradict the specification. Report a conflict instead of resolving it silently.

## HTTP PREVIEW RULE

If any preview artifact is created, provide:

1. the exact file path;
2. a runnable command such as `cd <dir> && python3 -m http.server 4173`;
3. the full URL, for example `http://127.0.0.1:4173/logo-preview.html`;
4. the statement "preview only, not a final deliverable unless confirmed".

No preview artifact means no preview link.

## QUALITY GATES

A design is ready to deliver only when:

- the viewBox, dot position, dot radius, and colors are stated and match the baseline or a documented
  deviation;
- the SVG parses and renders without external dependencies;
- text is converted to paths or the font is stated with a fallback and license note;
- construction, clear space, and minimum size are described;
- the do and do not list is present;
- no trademark clearance or final-approval claim is made;
- the quality checks below pass, or a skipped check is named.

## FINAL VERIFICATION

Before claiming completion, answer YES to all:

- Did you read the baseline and canonical SVGs before drawing?
- Are the DNA values stated and either matched or documented as deviations?
- Does the brief or `MASTER_BUILD_SPECIFICATION.md` support the name and context?
- Is the SVG self-contained and valid?
- Is the preview status honest?
- Are the quality gates satisfied or their gaps named?

## TAXONOMY (artifact placement)

| Artifact | Location |
| --- | --- |
| Logo specification | `docs/brand/<brand>.md`, or the path the operator names |
| SVG source | `assets/<brand>/` |
| Previews | `previews/` (review-only) |
| Reference DNA SVGs | `assets-anak-anak/` (read-only in this pack) |

- One purpose per directory. Do not create `misc/`, `tmp/`, or mixed asset dumps.
- When the target project already has a brand or assets directory, follow it and state the path.

## REFERENSI CEPAT

| Need | Read |
| --- | --- |
| Brand name, audience, constraints | `MASTER_BUILD_SPECIFICATION.md`, `01-governance.md` |
| DNA values | `12-project-specific/pack-baseline.md` |
| Workflow | `02-agent-workflow.md` |
| SVG rules | `04-coding-standards.md` |
| Delivery gates | `10-quality-gates.md` |
| Prohibitions | `11-forbidden-behavior.md` |
| Reference snippets | `12-project-specific/canonical-snippets.md` |
| Git and PR flow | `08-git.md` |
