# Pack: manifesting-logo

This pack helps an agent inspect a **target repository**, extract verifiable **name, philosophy/purpose, and functions** from repo files, then produce **brand/logotype and typography recommendations** in Markdown. The primary output is guidance (not final image files) unless the user explicitly requests preview artifacts.

## What you produce

- Evidence-backed snapshot: project name, short description, goals/purpose, functions/capabilities, audience/context (only what files support).
- Logotype/wordmark direction aligned with observed visual anchors in the target repo (if any).
- Typography recommendations (1–3 primary choices + fallbacks) with rationale tied to evidence (tone, stack, docs/frontend context, script/language needs).
- Optional preview artifacts only if requested; if created, you **must** follow the HTTP preview rule below.

## HTTP preview rule (mandatory if preview artifacts exist)

If you create any preview artifact (e.g. `preview/logo-preview.html`, a preview SVG opened via a local page):

1. State the exact file path(s) created.
2. Give a runnable local server command:

   ```bash
   cd <folder-containing-previews> && python3 -m http.server 4173
   ```

3. Give the full URL (for example `http://127.0.0.1:4173/logo-preview.html`).
4. State: “Preview is for review only, not a final deliverable unless confirmed.”

If no preview artifacts are created, do not invent links.

## Evidence rules (non-negotiable)

- Do not invent facts. Cite repo paths for every claim (e.g. `README.md`, `VISION.md`, `docs/…`, `package.json`).
- If information is missing, write: **“not found in repo.”**
- Label **observed** vs **inferred**. Inferences must be clearly marked and tied to observed signals.

## Font and licensing notes

- Suggest practical font stacks (web-safe/system and/or common open-source options) when helpful.
- Do **not** claim a font is “free” or “licensed for X” unless the repo states it; otherwise say: **“verify license before distribution/use.”**
- Note script/language requirements (e.g. non-Latin) if relevant to the repo audience.

## Boundaries

- This pack does not replace a designer; it produces evidence-based guidance.
- Do not claim legal/trademark clearance.
- If the target repo already has a logo/brand assets, treat them as anchors unless the user asks to evolve/rebrand; recommend refinements with justification.
