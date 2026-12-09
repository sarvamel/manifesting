# Pack baseline (manifesting-logo-from-repo)

## Goal

Given a target repository, produce an evidence-based brief that:

1. States **name, philosophy/vision, purpose, and functions** using only repo evidence (paths cited).
2. Recommends **fonts/typography** that fit observed tone, stack, and language/script needs.
3. Provides a **logo/wordmark specification** defaulting to the manifesting ecosystem DNA for visual consistency, unless the user opts out.

## Default visual DNA (when user wants consistency with ecosystem)

- Canvas reference: `520×200` (`viewBox="0 0 520 200"`).
- Accent dot: `circle r="4.5"`, reference `cx="260.00" cy="47.75"`. Document any change with rationale.
- Colors (document choice): dot `#7FA6C9` or `#7B93E8`; primary foreground/text `#1F2A44`. Additional colors only if justified by evidence or explicitly requested (label inference).
- Mood: minimal, technical, calm, wordmark-led. Default to no heavy gradients/shadows.

## Evidence discipline

- Every non-trivial factual claim must cite at least one repo-relative path.
- Missing information => “not found in repo”.
- Separate **observed** vs **inferred** in the report.

## “Same exact” clarification

- The agent can specify measurements/colors/positions precisely.
- The agent cannot truthfully claim an exact duplicate of a third-party logo was produced unless the user supplied the source file and asked for that adaptation; always state the limitation.
