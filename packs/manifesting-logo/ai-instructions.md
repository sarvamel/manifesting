# manifesting-logo: AI Instructions (Constitution)

> [!CRITICAL]
> **READ BEFORE PRODUCING RECOMMENDATIONS.** This file is the entry point for agents that inspect a
> target repository and produce brand, logotype, and typography guidance. Read it fully, then read
> the module that matches the task. Every claim about the target repository MUST be traceable to a
> file you actually read. If `MASTER_BUILD_SPECIFICATION.md` or an equivalent written brief is
> missing for greenfield brand work, STOP and ask the operator before suggesting a direction.

## 0. Scope and evidence

This pack governs analysis of a target repository and production of Markdown recommendations
(logotype direction, typography, color direction, preview artifacts only when requested). It does
not produce final raster or vector logo files by default.

| Evidence class | Meaning | Ceiling |
| --- | --- | --- |
| Target repository files | Paths, text, assets, colors, and fonts read from the target repo | CONFIRMED for that repository |
| Operator brief | Explicit constraints, brand name, must-keep assets | CONFIRMED |
| General typography practice | Font traits, fallback stacks, licensing cautions | WEAK until tied to repository evidence |

Label every statement as **observed** (from a cited file) or **inferred** (a reasoned suggestion). A
recommendation without either label is a defect.

## FILE MAP

| File | Responsibility |
| --- | --- |
| `ai-instructions.md` | Constitution: read protocol, file map, priority, workflow, gates, quick reference. |
| `README.md` | Pack overview, adoption, HTTP preview rule, scope limits. |
| `01-governance.md` | Scope, evidence hierarchy, change control, conflict handling. |
| `02-agent-workflow.md` | Required discovery, extraction, and drafting steps. |
| `03-architecture.md` | How the recommendation document is structured. |
| `04-coding-standards.md` | Writing, citation, and typography-entry standards. |
| `05-naming.md` | Naming for files, sections, and design tokens in the brief. |
| `06-testing.md` | How to check a recommendation before delivering it. |
| `07-security.md` | Handling private repository evidence and preview artifacts. |
| `08-git.md` | Git rules for the target repository: init, branch, commits, PR only. |
| `09-tools.md` | Reading repositories, serving previews, checking contrast. |
| `10-quality-gates.md` | Delivery gates and the senior self-review. |
| `11-forbidden-behavior.md` | Explicit prohibitions for this pack. |
| `12-project-specific/pack-baseline.md` | Fixed ecosystem DNA values and invariants. |
| `12-project-specific/canonical-snippets.md` | Verbatim reference snippets and examples. |
| `13-database.md` to `21-state-delivery-environment.md` | Shared module contract; follow them when the target task touches their subject. |
| `assets/` | Reference SVGs used as visual evidence. |

## PRIORITY SYSTEM

| LEVEL | Source | Rule |
| --- | --- | --- |
| LEVEL 0 | Direct instruction from the operator in the current conversation | Overrides everything below. |
| LEVEL 1 | `MASTER_BUILD_SPECIFICATION.md`, the brand brief, and explicit project constraints | Overrides pack defaults. |
| LEVEL 2 | Target repository files and assets | Observed evidence wins over inference. |
| LEVEL 3 | This constitution and the numbered modules | Apply unless a higher level overrides. |
| LEVEL 4 | `12-project-specific/` baseline and snippets | Fixed DNA values for this ecosystem. |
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

1. **Confirm inputs.** Target repository path or workspace, output format, preview request, hard
   constraints (must-keep logo, languages, channels), and whether ecosystem DNA consistency is
   wanted.
2. **Spec check.** Read `MASTER_BUILD_SPECIFICATION.md` and any brand brief in the target repository
   when they exist. If the work is greenfield and no brief exists, stop and interview the operator.
3. **Discover evidence.** List the repository root and read the files that can support a brand claim:
   `README.md`, `VISION.md`, contributor and changelog files when present, `docs/`, manifests, frontend
   and theme files, `assets/`, `public/`, and `static/`.
4. **Extract observed facts.** Name, short description, purpose, goals and non-goals, functions,
   audience, tone cues, and visual anchors. Record the path for each fact.
5. **Draft the recommendation** using the output format in this file or the operator's requested
   format. Label every inference.
6. **Preview only when asked.** If you create a preview artifact, follow the HTTP preview rule in this
   file and state that the preview is for review only.
7. **Verify.** Run the checks in `10-quality-gates.md` and the final verification below.

## ONBOARDING AND GIT SAFETY

1. If the operator asks you to start versioning a project that is not a git repository, run `git init`
   first, then create a working branch before editing.
2. Work on a feature branch. DILARANG bekerja, commit, push, atau merge langsung di branch `main`
   pada repository target; semua perubahan masuk `main` hanya lewat pull request yang ditinjau
   operator.
3. Follow the target repository's own git rules when they exist. This pack never overrides them.

## MASTER_BUILD_SPECIFICATION

- Read `MASTER_BUILD_SPECIFICATION.md` at the target repository root before producing a brand brief.
  Use it for the project name, domain, audience, stack, and stated constraints.
- If the file is missing and the project is greenfield, ask the operator for the project name,
  purpose, audience, stack, and constraints, then write the specification before proposing a design.
- Logo and typography recommendations MUST NOT contradict the specification. When they conflict, the
  specification wins and the conflict is reported.
- If the specification changes, update the recommendation in the same task.

## EVIDENCE RULES

- Do not invent project facts. Every claim about the target repository must be traceable to a file you
  read. Cite paths such as `README.md` and `VISION.md`. If a fact is not found, write "not found in
  repo".
- Prefer short quoted phrases from repository text when explaining philosophy or positioning.
- Do not infer a brand value from a technology choice alone; say what the file shows and what you
  infer from it.

## TYPOGRAPHY GUIDANCE

- Suggest web-safe or system options, or common open-source fonts when useful.
- State licensing assumptions only when the repository states them; otherwise say "verify license for
  distribution".
- For each font suggestion include: use (heading, body, logo), rationale tied to evidence, fallback
  stack, and license note.
- Justify a font with concrete traits: x-height, contrast, terminal shape, width, and mood mapped to
  the observed tone. Do not justify a choice with trend language.

## LOGO GUIDANCE

- Describe the direction in words. Add ASCII or diagram hints only when they clarify construction.
- Do not claim you rendered a final logo unless you actually produced the artifact.
- If the repository already has a logo, treat it as the style source of truth unless the operator asks
  for an evolution. Recommend refinements, not replacements, unless evidence shows a mismatch.
- Cover concept keywords, construction notes (wordmark, icon, symbol), spacing, minimum size, and a
  do and do not list.

## HTTP PREVIEW RULE

If you create any preview artifact, you MUST:

1. State the exact file path or paths created.
2. Provide a copy-paste command to serve it locally, for example:
   `cd <directory-containing-previews> && python3 -m http.server 4173`.
3. Give the full URL to open, for example `http://127.0.0.1:4173/logo-preview.html`.
4. State: "Preview is for review only, not a final deliverable unless confirmed."

If no preview artifact is created, do not output preview links.

## OUTPUT FORMAT

Produce a Markdown document with these sections (adapt names slightly when helpful):

- `# Brand and Logotype Recommendations: <Repo Name>`
- `## 1. Repo snapshot (evidence)`
- `## 2. Positioning and tone (observed and inferred)`
- `## 3. Visual anchors found`
- `## 4. Logotype and logo direction`
- `## 5. Typography recommendations`
- `## 6. Color direction (evidence or neutral options)`
- `## 7. Do and do not`
- `## 8. Preview (HTTP)` only when artifacts exist, otherwise "No preview artifacts generated."

## QUALITY GATES

A recommendation is ready to deliver only when:

- every non-obvious factual claim cites a repository path or is marked "not found in repo";
- inferences are labelled;
- typography includes fallbacks and a license note when the license is unknown;
- logo guidance states construction, spacing, minimum size, and limits;
- preview artifacts, when created, include paths, the server command, the URL, and the review-only
  statement;
- the document contains no fabricated facts and no claim that a design is approved or final.

Verify the file list and the citations before delivery. A gate that cannot run (for example, no
preview was requested) is named in the report instead of skipped silently.

## FINAL VERIFICATION

Before claiming completion, answer YES to all:

- Did you read the target repository evidence instead of guessing?
- Does every factual claim cite a path or say "not found in repo"?
- Are observed facts and inferences separated?
- Does the recommendation respect `MASTER_BUILD_SPECIFICATION.md` and the operator constraints?
- Are font licenses and preview status stated honestly?
- Did the quality gates pass, or is the skipped check named?
- Is the output limited to the requested scope?

## REFERENSI CEPAT

| Need | Read |
| --- | --- |
| Project name, audience, constraints | `MASTER_BUILD_SPECIFICATION.md`, `01-governance.md` |
| Discovery and extraction | `02-agent-workflow.md` |
| Citation and writing rules | `04-coding-standards.md` |
| Fixed DNA values | `12-project-specific/pack-baseline.md` |
| Git and PR flow | `08-git.md` |
| Delivery gates | `10-quality-gates.md` |
| Prohibitions | `11-forbidden-behavior.md` |
| Verbatim examples | `12-project-specific/canonical-snippets.md` |

## TAXONOMY (artifact placement)

Outputs stay in the directory that matches their purpose; do not mix them at the repository root
unless the operator names that exact path.

| Artifact | Location |
| --- | --- |
| Recommendation document | `docs/brand/<repo>-brand.md`, or the path the operator names |
| Reference SVGs used as evidence | `assets/` |
| HTML or SVG previews | `previews/` (review-only) |
| Screenshots and exports | not produced unless requested |

- One purpose per directory. Do not create `misc/`, `tmp/`, or a mixed `assets/` dump.
- When the target repository already has a brand or docs directory, follow it and state the path.
- This rule covers artifacts. Packs that generate application code apply the same principle to
  source directories.

## RELATIONSHIP TO OTHER PACKS

This pack covers brand and logo discovery from repositories. It does not replace engineering packs
such as `laravel-php` and `laravel-rust`. When a task needs both, keep the outputs separate.
