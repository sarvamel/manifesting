# Pack: manifesting-logo-from-repo

Use this pack when you point an agent at a **target repository** and want it to: explore the repo, extract **name, philosophy/vision, purpose, and functions** (from evidence), then recommend **fonts/typography and a logo specification** aimed at a look consistent with the ecosystem DNA of `manifesting`, `depot-laravel-rust`, and `everything-laravel-rust`.

This is guidance, not automatic pixel-perfect cloning. “Same look” means following the same DNA rules and choices you can justify from evidence; “same exact file” is only possible if the user provides the source asset and explicit instructions.

## What you produce

- Evidence-backed snapshot (with file paths): project name, short description/tagline, purpose/goals, functions/capabilities, audience/context, philosophy/vision if written down.
- Typography recommendations (1–3 primary plus fallbacks) tied to tone, stack/docs/frontend context, and script/language needs; include license/distribution caveat when unknown.
- Logo/wordmark specification aligned to ecosystem DNA (canvas/viewBox, dot placement, color tokens to choose/document, form approach text vs path, sizing/spacing guidance) plus do/don’t.
- Optional preview artifacts only if requested; if any preview exists, you must follow the HTTP preview rule.

## HTTP preview rule (mandatory if preview artifacts exist)

If you create any preview artifact (`.html`, or an SVG opened via a local page):

1. State the exact file path(s) created.
2. Give a runnable command:

   ```bash
   cd <folder-containing-previews> && python3 -m http.server 4173
   ```

3. Give the full URL (for example `http://127.0.0.1:4173/logo-preview.html`).
4. State: “Preview is for review only, not final unless confirmed.”

If no preview artifacts are created, do not invent links.

## Ecosystem DNA reference (use as default style target)

When the user wants logos “like manifesting / depot / everything”:

- Reference canvas for wordmarks: `520×200` (`viewBox="0 0 520 200"`) unless the user specifies otherwise.
- Accent dot motif (default): circle `r="4.5"`, reference center `cx="260.00" cy="47.75"` (adjust only with written rationale).
- Reference colors: dot `#7FA6C9` or `#7B93E8` (pick one, document it), primary text/mark `#1F2A44` (adjust only with rationale).
- Mood: minimal, technical, calm, wordmark-led. Avoid heavy gradients/shadows as default.

Authoritative example assets live in `packs/manifesting-logo/assets/*` and `packs/manifesting-my-logo/assets-anak-anak/*` (use them as visual anchors when discussing consistency).

## Evidence rules (non-negotiable)

- Do not invent repo facts. Cite paths for every claim (for example `README.md`, `VISION.md`, `docs/`, manifests, frontend/theme files).
- If not found, write: “not found in repo.”
- Label observed versus inferred. Inferences must be clearly tied to observed signals.

## Font and licensing notes

- Suggest practical stacks (web-safe/system and/or common open-source fonts) with fallbacks.
- Do not claim a font is free or cleared for a use case unless stated in-repo; otherwise say: “verify license before distribution/use.”
- Call out script/language requirements if the repo or content implies them.

## Boundaries

- This pack guides recommendations and specifications. It does not replace a designer.
- No trademark or legal clearance claims.
- “Same exact as X repo logo” requires the user to supply that logo or source files and explicit direction; otherwise deliver consistent-with-DNA output and state the limits.
