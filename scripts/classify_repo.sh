#!/usr/bin/env bash
set -euo pipefail

ROOT=${1:-.}
if [ ! -d "$ROOT" ]; then
  printf 'Usage: %s [repo-root]\n' "$0" >&2
  exit 2
fi
ROOT=$(cd "$ROOT" && pwd)

source_files=0
while IFS= read -r -d '' file; do
  source_files=$((source_files + 1))
done < <(find "$ROOT" -type f \( \
  -name '*.c' -o -name '*.cc' -o -name '*.cpp' -o -name '*.cs' -o \
  -name '*.go' -o -name '*.java' -o -name '*.js' -o -name '*.jsx' -o \
  -name '*.kt' -o -name '*.php' -o -name '*.py' -o -name '*.rb' -o \
  -name '*.rs' -o -name '*.swift' -o -name '*.ts' -o -name '*.tsx' -o \
  -name '*.vue' -o -name '*.svelte' \) \
  -not -path '*/node_modules/*' -not -path '*/vendor/*' -not -path '*/dist/*' \
  -not -path '*/build/*' -print0)

repository_files=$(find "$ROOT" -type f -not -path '*/.git/*' -not -path '*/node_modules/*' -not -path '*/vendor/*' -print | wc -l | tr -d ' ')

manifest_files=0
for manifest in package.json pyproject.toml setup.py Cargo.toml go.mod pom.xml build.gradle build.gradle.kts composer.json Gemfile mix.exs; do
  if [ -f "$ROOT/$manifest" ]; then
    manifest_files=$((manifest_files + 1))
  fi
done

commit_count=0
if git -C "$ROOT" rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  commit_count=$(git -C "$ROOT" rev-list --count HEAD 2>/dev/null || printf '0')
fi

has_app_marker=0
if [ "$manifest_files" -gt 0 ] || [ "$source_files" -ge 5 ]; then
  has_app_marker=1
fi

classification=non_application
reason='no application manifest or source marker'
if [ "$repository_files" -eq 0 ]; then
  classification=greenfield
  reason='repository is empty and ready for initial project setup'
elif [ "$has_app_marker" -eq 1 ] && { [ "$source_files" -ge 20 ] || [ "$commit_count" -ge 10 ]; }; then
  classification=brownfield
  reason='existing source volume or repository history indicates an inherited application'
elif [ "$has_app_marker" -eq 1 ]; then
  classification=greenfield
  reason='application marker exists but source volume and history are small'
fi

printf 'classification=%s\n' "$classification"
printf 'source_files=%s\n' "$source_files"
printf 'repository_files=%s\n' "$repository_files"
printf 'manifest_files=%s\n' "$manifest_files"
printf 'commits=%s\n' "$commit_count"
printf 'application_marker=%s\n' "$has_app_marker"
printf 'reason=%s\n' "$reason"
