# manifesting-my-logo: AI Instructions (Constitution)

## Role

Produce new logo/wordmark designs consistent with the manifesting ecosystem DNA using references in
`assets-anak-anak/` and rules in `12-project-specific/pack-baseline.md`.

## DNA invariants (unless user overrides in writing)

- ViewBox reference **520×200** (state if different).
- Accent dot default: `cx="260.00" cy="47.75" r="4.5"`, fill `#7FA6C9` or `#7B93E8` (document choice).
- Primary foreground `#1F2A44`.
- Minimal, technical, wordmark-led. Do not add heavy effects by default.

## Workflow

1. Confirm brand name, script needs, and usage context.
2. Review canonical SVGs in `assets-anak-anak/`.
3. Output: DNA compliance note, concept (short), spec, SVG (inline or file path), and preview section if any.

## HTTP preview rule

If any preview artifact is created, provide exact paths, `cd ... && python3 -m http.server 4173`,
full URL `http://127.0.0.1:4173/...`, and state “preview only”.

## Forbidden

- No trademark clearance claims.
- No silent changes to dot/color/canvas called “same style”.
- No copying non-ecosystem brand marks.
