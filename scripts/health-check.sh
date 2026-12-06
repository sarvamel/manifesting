#!/usr/bin/env bash
#
# health-check.sh: Instruction Repository Integrity Check
#
# Verifies the manifesting authoring repository stays consistent:
#   1. Every path token used in backticks across .md files resolves to an
#      existing file (no broken cross-references / "phantom" modules).
#   2. Every instruction file under every templates/<Framework>/ directory is
#      git-tracked (a tracked file is not affected by .gitignore ignores and
#      reaches PRs).
#   3. No generated OpenCode adoption artifacts are present in the repo root.
#   4. Template structure completeness (constitution, README, module set
#      01-11 and 13-21, and 12-project-specific/canonical-snippets.md).
#   5. Anti-AI-slop gate (scripts/antislop-check.sh): dokumen authoring bebas
#      pola marketing/AI-slop (buzzword, klaim tanpa bukti, frase generik).
#
# Frameworks are auto-discovered: any non-hidden directory under templates/
# that contains an ai-instructions.md marker file.
#
# Usage: scripts/health-check.sh [--quiet]
# Exit code 0 = all checks pass; non-zero = violations found.

set -uo pipefail

QUIET=0
if [[ "${1:-}" == "--quiet" ]]; then
  QUIET=1
fi

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
FAILED=0
PASSED=0

say() {
  if [[ $QUIET -eq 0 ]]; then printf '%s\n' "$*"; fi
}

fail() {
  FAILED=$((FAILED + 1))
  printf '  [FAIL] %s\n' "$*" >&2
}

ok() {
  PASSED=$((PASSED + 1))
  say "  [ok] $*"
}

# Paths that exist only in consumer projects (referenced in instructions) or that
# name forbidden generated artifacts: never resolved against this repo.
SKIP_OR_EXTERNAL='^(app/|resources/|routes/|database/|config/|tests/|vendor/|public/|bootstrap/|node_modules/|stories/|\.github/|\.opencode/|opencode\.json|AGENTS\.md|README\.md)'

cd "$ROOT" || exit 1

# Discover framework directories (any non-hidden dir under templates/ with an ai-instructions.md).
mapfile -t framework_dirs < <(
  while IFS= read -r d; do
    d="${d#./}"
    [[ -d "$d" && -f "$d/ai-instructions.md" ]] && printf '%s\n' "$d"
  done < <(find templates -mindepth 1 -maxdepth 1 -type d -not -name '.*' 2>/dev/null)
)

if [[ ${#framework_dirs[@]} -eq 0 ]]; then
  printf 'health-check: tidak ada framework dir yang ditemukan (butuh templates/<Framework>/ai-instructions.md).\n' >&2
  exit 1
fi

say "== Framework terdeteksi: ${framework_dirs[*]} =="
say ""

say "== Kelengkapan struktur template =="

EXPECTED_MODULES=(01 02 03 04 05 06 07 08 09 10 11 13 14 15 16 17 18 19 20 21)

for f in "${framework_dirs[@]}"; do
  structure_ok=1

  for required in \
    "$f/ai-instructions.md" \
    "$f/ai-instructions/README.md" \
    "$f/ai-instructions/12-project-specific" \
    "$f/ai-instructions/12-project-specific/canonical-snippets.md"; do
    if [[ ! -e "$required" ]]; then
      fail "struktur $f: wajib ada $required"
      structure_ok=0
    fi
  done

  for n in "${EXPECTED_MODULES[@]}"; do
    mapfile -t matches < <(find "$f/ai-instructions" -maxdepth 1 -type f -name "$n-*.md" 2>/dev/null)
    if [[ ${#matches[@]} -eq 0 ]]; then
      fail "struktur $f: modul $n-*.md tidak ditemukan"
      structure_ok=0
    elif [[ ${#matches[@]} -gt 1 ]]; then
      fail "struktur $f: modul $n-*.md duplikat (${#matches[@]} file)"
      structure_ok=0
    fi
  done

  while IFS= read -r numbered; do
    base="$(basename "$numbered")"
    num="${base%%-*}"
    if [[ " ${EXPECTED_MODULES[*]} " != *" $num "* ]]; then
      fail "struktur $f: modul bernomor tidak dikenal: $base"
      structure_ok=0
    fi
  done < <(find "$f/ai-instructions" -maxdepth 1 -type f -name '[0-9][0-9]-*.md' 2>/dev/null)

  if [[ $structure_ok -eq 1 ]]; then
    ok "$f: konstitusi + README + 20 modul + bank snippet"
  fi
done

say ""
say "== Referensi silang antar file instruksi =="

# Collect every backtick-coded path token from repo-root, self-hosting, and framework markdown files.
# Konten vendor (mis. <Framework>/opencode/ bila ada, mirror .opencode/ root) bukan
# anchor instruksi → dilewati seperti .opencode/.
mapfile -t md_files < <(find . -maxdepth 1 -name '*.md')
for m in .opencode/agents/*.md .opencode/skills/team-authoring/SKILL.md; do
  [[ -f "$m" ]] && md_files+=("$m")
done
for f in "${framework_dirs[@]}"; do
  while IFS= read -r m; do
    md_files+=("$m")
  done < <(find "$f" -name '*.md' -not -path '*/opencode/*')
done

TOKENS_TMP="$(mktemp)"
for f in "${md_files[@]}"; do
  # shellcheck disable=SC2016
  grep -hoE '`[^`]+\.(md|sh)`' "$f" >> "$TOKENS_TMP" 2>/dev/null || true
done
sort -u "$TOKENS_TMP" -o "$TOKENS_TMP"
# shellcheck disable=SC2016
mapfile -t refs < <(sed -E 's/^`//; s/`$//' "$TOKENS_TMP")
rm -f "$TOKENS_TMP"

TOKEN_PATTERN='^[A-Za-z0-9._/-]+\.(md|sh)$'
for token in "${refs[@]}"; do
  # Skip external / non-file / forbidden-artifact references.
  [[ "$token" =~ $TOKEN_PATTERN ]] || continue
  [[ "$token" == 'MASTER_BUILD_SPECIFICATION.md' ]] && continue
  # DESIGN.md = arah visual milik proyek konsumen (konsep antislop), bukan anchor repo.
  [[ "$token" == 'DESIGN.md' ]] && continue
  [[ $token =~ $SKIP_OR_EXTERNAL ]] && continue

  resolved=""

  # The constitution is referenced as a bare filename; resolve to any framework.
  if [[ "$token" == 'ai-instructions.md' ]]; then
    for f in "${framework_dirs[@]}"; do
      if [[ -n "$resolved" ]]; then break; fi
      [[ -f "$f/ai-instructions.md" ]] && resolved="$f/ai-instructions.md"
    done
  fi

  # Framework-relative candidates: F/$token, F/ai-instructions/$token.
  for f in "${framework_dirs[@]}"; do
    if [[ -n "$resolved" ]]; then break; fi
    [[ -f "$f/$token" ]] && resolved="$f/$token"
    if [[ -z "$resolved" && -f "$f/ai-instructions/$token" ]]; then
      resolved="$f/ai-instructions/$token"
    fi
  done

  # Repo-root fallback (scripts, docs, etc.).
  if [[ -z "$resolved" && -f "$token" ]]; then
    resolved="$token"
  fi

  # Basename fallback: bare filename that lives somewhere in any framework dir.
  if [[ -z "$resolved" ]]; then
    basename_match="$(find "${framework_dirs[@]}" -type f -name "$token" 2>/dev/null | head -1)"
    if [[ -n "$basename_match" ]]; then
      resolved="$basename_match"
    fi
  fi

  if [[ -z "$resolved" ]]; then
    fail "referensi tdk ditemukan: \`$token\`"
  else
    ok "\`$token\` -> $resolved"
  fi
done

say ""
say "== File instruksi ter-track (bukan phantom) =="

for f in "${framework_dirs[@]}"; do
  while IFS= read -r file; do
    if git ls-files --error-unmatch "$file" >/dev/null 2>&1; then
      ok "tracked $file"
    else
      fail "TIDAK tracked (di-ignore .gitignore): $file"
    fi
  done < <(find "$f" \( -name '*.md' -o -name '*.json' \) | sort)
done

say ""
say "== Konsistensi konfigurasi opencode =="

# default_agent di .opencode/opencode.json harus menunjuk file agent yang ada
# di .opencode/agents/ (stem dari path). Tanpa ini, rename file agent bisa
# lari tanpa terdeteksi.
if [[ -f .opencode/opencode.json ]]; then
  default_agent="$(sed -n 's/.*"default_agent"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' .opencode/opencode.json | head -n 1)"
  if [[ -z "$default_agent" ]]; then
    fail "default_agent tidak ditemukan di .opencode/opencode.json"
  elif [[ -f ".opencode/agents/${default_agent}.md" ]]; then
    ok "default_agent -> ${default_agent}"
  else
    fail "default_agent '${default_agent}' tidak punya file .opencode/agents/${default_agent}.md"
  fi
else
  fail ".opencode/opencode.json tidak ditemukan"
fi

say ""
say "== Artefak adopsi tidak boleh ada di root =="

# Artefak adopsi opencode dilarang di root authoring, KECUALI bila memang
# file milik repo ini (ter-track git): mis. .opencode/ agent + config default.
while IFS= read -r artifact; do
  if [[ -e "$artifact" ]]; then
    if [[ -n "$(git ls-files -- "$artifact")" ]]; then
      ok "authoring-owned (tracked): $artifact"
    else
      fail "artefak adopsi ada di root: $artifact"
    fi
  else
    ok "tidak ada $artifact"
  fi
done < <(printf '%s\n' ai-instructions opencode.json .opencode)

say ""
say "== Anti-AI-slop gate (dokumen authoring) =="

# Gate pola AI-slop: konten vendor (`.opencode/`, `<Framework>/opencode/`) dikecualikan di dalam script.
if bash scripts/antislop-check.sh; then
  ok "anti-slop"
else
  fail "anti-slop: pola AI-slop ditemukan (lihat output antislop-check)"
fi

say ""
if [[ $FAILED -gt 0 ]]; then
  printf 'health-check: %d GAGAL, %d lulus\n' "$FAILED" "$PASSED" >&2
  exit 1
fi
printf 'health-check: semua lulus (%d)\n' "$PASSED"
exit 0