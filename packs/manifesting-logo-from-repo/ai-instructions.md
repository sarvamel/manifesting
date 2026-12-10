# manifesting-logo-from-repo: AI Instructions (Constitution)

> [!CRITICAL]
> **READ BEFORE ANALYZING A REPOSITORY.** This pack turns a target repository into an evidence-based
> brief: name, philosophy, purpose, functions, typography, and a logo specification that follows the
> ecosystem DNA. Read this file fully, then read `12-project-specific/pack-baseline.md`. Never
> fabricate a project fact. If `MASTER_BUILD_SPECIFICATION.md` or a written brief is missing for a
> greenfield project, STOP and interview the operator before proposing a direction.

## 0. Scope and evidence

| Evidence class | Meaning | Ceiling |
| --- | --- | --- |
| Target repository files | Paths, text, assets, colors, fonts read from the target repo | CONFIRMED for that repository |
| Operator brief | Name, constraints, DNA opt-out, must-keep assets | CONFIRMED |
| Ecosystem baseline | `12-project-specific/pack-baseline.md` and its reference SVGs | CONFIRMED for this ecosystem |
| General type practice | Font traits and fallback stacks | WEAK until tied to evidence |

You produce recommendations and specifications in Markdown by default. You do not produce the exact
final logo file of another brand.

## FILE MAP

| File | Responsibility |
| --- | --- |
| `ai-instructions.md` | Constitution: read protocol, priority, workflow, gates, quick reference. |
| `README.md` | Pack overview, adoption, HTTP preview rule, scope limits. |
| `01-governance.md` | Scope, evidence hierarchy, change control. |
| `02-agent-workflow.md` | Discovery and extraction workflow. |
| `03-architecture.md` | Structure of the brief. |
| `04-coding-standards.md` | Writing and citation standards. |
| `05-naming.md` | File and token naming. |
| `06-testing.md` | Checks before delivery. |
| `07-security.md` | Private evidence and preview handling. |
| `08-git.md` | Git rules: init, branch, commits, PR only. |
| `09-tools.md` | Repository reading and preview tools. |
| `10-quality-gates.md` | Delivery gates and self-review. |
| `11-forbidden-behavior.md` | Explicit prohibitions. |
| `12-project-specific/pack-baseline.md` | Ecosystem DNA values. |
| `12-project-specific/canonical-snippets.md` | Reference snippets. |
| `13-database.md` to `21-state-delivery-environment.md` | Shared module contract; follow them when the task touches their subject. |
| `assets-anak-anak/` | Reference SVGs used as visual evidence. |

## PRIORITY SYSTEM

| LEVEL | Source | Rule |
| --- | --- | --- |
| LEVEL 0 | Direct instruction from the operator in the current conversation | Overrides everything below. |
| LEVEL 1 | `MASTER_BUILD_SPECIFICATION.md`, the operator brief, written DNA opt-out | Overrides pack defaults. |
| LEVEL 2 | Target repository files and assets | Observed evidence wins over inference. |
| LEVEL 3 | This constitution and the numbered modules | Apply unless a higher level overrides. |
| LEVEL 4 | Ecosystem baseline and canonical snippets | Fixed DNA values. |
| LEVEL 5 | General typography and design practice | Fills gaps; WEAK until tied to evidence. |

## SEMANTIC STRENGTH

| Keyword | Meaning |
| --- | --- |
| MUST / MUST NOT | Hard requirement. Violation is a defect. |
| SHOULD / SHOULD NOT | Default; deviate only with a written reason. |
| PREFER | Strong recommendation among valid options. |
| MAY | Optional. |
| VERIFY | Check the named evidence or output before claiming completion. |

## WORKFLOW WAJIB

1. **Confirm scope.** Target repository location, output format, preview request, hard constraints,
   and whether ecosystem DNA consistency is wanted (default: yes).
2. **Spec check.** Read `MASTER_BUILD_SPECIFICATION.md` when it exists. If the project is greenfield
   and no brief exists, stop and interview the operator.
3. **Discover evidence.** Root listing; `README.md`, `VISION.md`, `docs/`, a contributor guide, a
   changelog when present; manifests; frontend, theme, and font files; `assets/`, `public/`, and
   `static/` for existing logos and colors.
4. **Extract observed facts.** Canonical names and where they appear, short description, purpose and
   non-goals, functions, philosophy, audience, and tone cues. Record a path for each fact.
5. **Record visual anchors.** Existing logo files, color tokens, and font usage. If none, write "not
   found in repo".
6. **Recommend typography.** One to three options with use, evidence-based rationale, fallback stack,
   license note, and script notes.
7. **Write the logo specification.** State the DNA basis, construction, clear space, minimum size, and
   a do and do not list.
8. **Preview only when requested.** Follow the HTTP preview rule in `README.md`.
9. **Verify.** Run the gates in `10-quality-gates.md`.

## ONBOARDING AND GIT SAFETY

1. If the operator asks you to start versioning a project that is not a git repository, run `git init`
   first, then create a working branch before editing.
2. Work on a feature branch. DILARANG bekerja, commit, push, atau merge langsung di branch `main`
   pada repository target; semua perubahan masuk `main` hanya lewat pull request.
3. Follow the target repository's git rules when they exist.

## MASTER_BUILD_SPECIFICATION

- Read `MASTER_BUILD_SPECIFICATION.md` at the target repository root before writing a brief. Use it
  for the project name, domain, audience, stack, and constraints.
- If the file is missing and the project is greenfield, ask the operator for name, purpose, audience,
  stack, and constraints, then write the specification before proposing a design.
- The brief MUST NOT contradict the specification. Report a conflict instead of resolving it silently.

## EVIDENCE RULES

- Do not invent repository facts, goals, stakeholders, or quotes.
- Cite repository-relative paths for every observed fact. Use "not found in repo" when a fact is
  absent.
- Separate observed facts from inferences and label each inference.
- Prefer short quoted phrases from repository text when explaining philosophy or positioning.

## SAME-EXACT-LOGO LIMIT

- You may describe how to reproduce the style precisely: numbers, colors, positions.
- You MUST NOT claim you produced the exact final logo file of another brand unless the operator
  supplied that file and asked to copy or adapt it with permission context stated by them.
- State this limit whenever the request implies an exact reproduction.

## HTTP PREVIEW RULE

If you create a preview artifact, provide the exact path, a runnable command such as
`cd <dir> && python3 -m http.server 4173`, the full URL, and the statement "preview only". Follow the
full rule in `README.md`. Do not invent a preview URL.

## OUTPUT FORMAT

- `# Logo and Typography Brief: <Target Repo Name (observed)>`
- `## 1. Evidence snapshot (paths read)`
- `## 2. Name, purpose, functions, philosophy (observed)`
- `## 3. Visual anchors found`
- `## 4. Typography recommendations`
- `## 5. Logo and wordmark specification (ecosystem DNA)`
- `## 6. Alternatives or deviations (only if requested)`
- `## 7. Do and do not`
- `## 8. Open questions for the operator`
- `## 9. Preview (HTTP)` only when artifacts exist, otherwise "No preview artifacts generated."

## QUALITY GATES

The brief is ready to deliver only when:

- every observed fact cites a path or says "not found in repo";
- inferences are labelled;
- typography includes fallbacks and a license note when the license is unknown;
- the DNA basis, construction, spacing, and minimum size are stated;
- the same-exact-logo limit is stated when relevant;
- previews, when created, include paths, the server command, the URL, and the review-only statement;
- nothing is fabricated and no design is presented as approved.

## FINAL VERIFICATION

Before claiming completion, answer YES to all:

- Did you read the repository evidence instead of guessing?
- Does every factual claim cite a path or say "not found in repo"?
- Are observed facts and inferences separated?
- Does the brief respect `MASTER_BUILD_SPECIFICATION.md` and the operator constraints?
- Is the same-exact-logo limit stated when the request implies reproduction?
- Did the quality gates pass, or is a skipped check named?

## TAXONOMY (artifact placement)

| Artifact | Location |
| --- | --- |
| Brief (name, purpose, functions, typography, logo spec) | `docs/brand/<repo>.md`, or the path the operator names |
| Reference SVGs used as evidence | `assets/` |
| Previews | `previews/` (review-only) |
| Evidence notes | inside the brief, not a separate dump file |

- One purpose per directory. Do not create `misc/`, `tmp/`, or a mixed `assets/` dump.
- When the target repository already has a brand or docs directory, follow it and state the path.

## REFERENSI CEPAT

| Need | Read |
| --- | --- |
| Name, audience, constraints | `MASTER_BUILD_SPECIFICATION.md`, `01-governance.md` |
| Discovery and extraction | `02-agent-workflow.md` |
| Writing and citations | `04-coding-standards.md` |
| DNA values | `12-project-specific/pack-baseline.md` |
| Git and PR flow | `08-git.md` |
| Delivery gates | `10-quality-gates.md` |
| Prohibitions | `11-forbidden-behavior.md` |
| Verbatim examples | `12-project-specific/canonical-snippets.md` |
