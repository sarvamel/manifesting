# 03 — Recommendation Structure

Placement: the output document and its preview artifacts follow the TAXONOMY table in
`ai-instructions.md`.

Organize the final recommendation document in this order (adapt headings if the user asks):

1. **Repo snapshot (evidence)** — paths read, key facts.
2. **Positioning & tone** — observed quotes/summary + inferred tone (labelled).
3. **Visual anchors found** — existing logo paths, colors, fonts, favicon, design tokens.
4. **Logotype/logo direction** — concept keywords, construction (wordmark/icon/symbol), spacing/min-size guidance (textual), do/don’t.
5. **Typography recommendations** — primary/secondary/mono as relevant, each with use, rationale (tied to evidence), fallback stack, and license caveat if unknown.
6. **Color direction** — only if evidence exists; otherwise state “no strong color system found in repo” and give neutral-safe options labelled as inference.
7. **Do / Don’t** — short, actionable.
8. **Preview (HTTP)** — only if artifacts exist; otherwise “No preview artifacts generated.”
