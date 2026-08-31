#!/usr/bin/env bash

# Validate the deterministic parts of the onboarding contract without mutating the target repo.
set -euo pipefail

ROOT=${1:-.}
errors=0
warnings=0

fail() {
  printf 'ERROR: %s\n' "$1" >&2
  errors=$((errors + 1))
}

warn() {
  printf 'WARN: %s\n' "$1" >&2
  warnings=$((warnings + 1))
}

if [ ! -d "$ROOT" ]; then
  printf 'Usage: %s [repo-root]\n' "$0" >&2
  exit 2
fi

ROOT=$(cd "$ROOT" && pwd)
SCRIPT_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)

if [ -x "$SCRIPT_DIR/classify_repo.sh" ]; then
  classification_output=$("$SCRIPT_DIR/classify_repo.sh" "$ROOT")
  classification=$(printf '%s\n' "$classification_output" | sed -n 's/^classification=//p')
  [ -n "$classification" ] || classification=unknown
else
  classification=unknown
  warn "bundled scripts/classify_repo.sh is missing or not executable"
fi

DOCS="$ROOT/docs"
INDEX="$DOCS/README.md"

if [ "$classification" = "non_application" ] && [ ! -d "$DOCS" ]; then
  printf 'Validation passed: non-application repository has no application onboarding docs.\n'
  exit 0
fi

if [ ! -d "$DOCS" ]; then
  fail "docs/ directory is missing"
elif [ ! -f "$INDEX" ]; then
  fail "docs/README.md is missing"
fi

if [ -d "$DOCS" ] && [ ! -f "$ROOT/AGENTS.md" ]; then
  fail "AGENTS.md is missing"
elif [ -f "$ROOT/AGENTS.md" ] && [ -d "$DOCS" ]; then
  if ! grep -Eq 'docs/README\.md|docs/' "$ROOT/AGENTS.md"; then
    fail "AGENTS.md does not point to the docs entry point"
  fi
fi

if [ -d "$DOCS" ]; then
  for layer in "$DOCS"/[0-9][0-9]-*; do
    [ -d "$layer" ] || continue
    if [ ! -f "$layer/README.md" ]; then
      fail "layer directory is missing its README index: ${layer#$ROOT/}"
    fi
  done
fi

if [ -f "$INDEX" ]; then
  if ! grep -Eiq 'profile[[:space:]]*:[[:space:]]*(minimal|standard|full|non_application)' "$INDEX"; then
    fail "docs/README.md does not declare a documentation profile"
  fi

  while IFS= read -r -d '' layer; do
    layer_name=${layer#$DOCS/}
    layer_index="$layer/README.md"
    if ! grep -Fq "$layer_name" "$INDEX" && ! grep -Fq "$layer_index" "$INDEX"; then
      fail "layer is not referenced from docs/README.md: docs/$layer_name"
    fi
    while IFS= read -r -d '' file; do
      [ "$file" = "$layer_index" ] && continue
      relative=${file#$ROOT/}
      basename=${file##*/}
      if ! grep -Fq "$relative" "$layer_index" && ! grep -Fq "$basename" "$layer_index"; then
        fail "document is not referenced from its layer README: $relative"
      fi
    done < <(find "$layer" -maxdepth 1 -type f -name '*.md' -print0)
  done < <(find "$DOCS" -mindepth 1 -maxdepth 1 -type d -name '[0-9][0-9]-*' -print0)

  while IFS= read -r -d '' file; do
    fail "empty Markdown placeholder: ${file#$ROOT/}"
  done < <(find "$DOCS" -type f -name '*.md' -size 0c -print0)

  while IFS= read -r -d '' file; do
    if ! grep -Eiq 'Evidence:|证据|confidence:|置信度' "$file"; then
      warn "material document has no evidence/confidence note: ${file#$ROOT/}"
    fi
  done < <(find "$DOCS" -type f -name '*.md' ! -name 'README.md' \( \
    -iname '*overview*' -o -iname '*analysis*' -o -iname '*risk*' -o \
    -iname '*model*' -o -iname '*flow*' -o -iname '*总览*' -o -iname '*分析*' -o \
    -iname '*风险*' -o -iname '*模型*' -o -iname '*流程*' \) -print0)
fi

# Check simple local Markdown links. External URLs, anchors, and absolute site URLs are skipped.
if [ -d "$DOCS" ]; then
  while IFS= read -r -d '' file; do
    while IFS= read -r link; do
      target=${link#']('}
      target=${target%')'}
      target=${target#<}
      target=${target%>}
      case "$target" in
        ''|'#'*|'?'*|http://*|https://*|mailto:*|/\#*|/*) continue ;;
      esac
      target=${target%%\#*}
      target=${target%%\?*}
      [ -n "$target" ] || continue
      candidate="$(dirname "$file")/$target"
      if [ ! -e "$candidate" ]; then
        fail "broken Markdown link in ${file#$ROOT/}: $target"
      fi
    done < <(grep -oE '\]\([^)]*\)' "$file" || true)
  done < <(find "$DOCS" -type f -name '*.md' -print0)
fi

GITIGNORE="$ROOT/.gitignore"
if [ -d "$ROOT/graphify-out" ]; then
  if [ ! -f "$GITIGNORE" ] || ! grep -Eq '(^|/)graphify-out/?$' "$GITIGNORE"; then
    fail "graphify-out/ exists but is not ignored by .gitignore"
  fi
fi

if [ -d "$ROOT/.understand-anything" ]; then
  if [ ! -f "$GITIGNORE" ] || ! grep -Eq '(^|/)\.understand-anything/?$' "$GITIGNORE"; then
    fail ".understand-anything/ exists but is not ignored by .gitignore"
  fi
fi

if [ "$classification" = "greenfield" ] && [ -d "$DOCS/20-业务与数据" ]; then
  if ! grep -Eq 'greenfield|绿场|代码存在后|后续' "$INDEX"; then
    warn "greenfield repository has a business/data layer without a documented deferral rationale"
  fi
fi

if [ "$classification" = "non_application" ]; then
  if [ -d "$DOCS/20-业务与数据" ] || [ -d "$DOCS/30-端分析" ]; then
    warn "non-application repository contains application-specific documentation layers"
  fi
fi

if [ "$errors" -gt 0 ]; then
  printf 'Validation failed: %s error(s), %s warning(s).\n' "$errors" "$warnings" >&2
  exit 1
fi

printf 'Validation passed: %s warning(s).\n' "$warnings"
