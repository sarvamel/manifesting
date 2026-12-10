# 02 — Agent Workflow

## Required steps

0. **Spec check**: read `MASTER_BUILD_SPECIFICATION.md` and any brand brief in the target repo. If the
   project is greenfield and the brief is missing, stop and interview the operator before designing.
1. **Confirm inputs**: target repo path (or current workspace), desired output (single recommendation doc, optional preview HTML/SVG), and any constraints (must-keep logo, languages, channels: web/docs/CLI).
2. **Discovery (read evidence)**: root listing; `README.md`, `VISION.md`, a contributor guide, `docs/`, `assets/`, `public/`, `static/`; manifests (`package.json`, `composer.json`, `Cargo.toml`, etc.); frontend/theme files if present (CSS variables, Tailwind config, font imports).
3. **Extraction table (mentally or in output)**: name, tagline/one-liner, purpose, functions/features signals, audience, tone words found in text, existing visual anchors (logo files, colors, fonts).
4. **Draft recommendations** using the default structure in `ai-instructions.md` (or the user’s requested format). Every factual sentence must cite at least one path or be marked “not found in repo”.
5. **If previews requested/produced**: include exact paths, `cd <dir> && python3 -m http.server 4173`, full URL, and “preview only” note.
6. **Self-check before finishing**: no invented facts, inferences labelled, font license caveats stated where uncertain, actionable next steps included.
