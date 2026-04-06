#!/bin/bash
# Wiki lint checker

set -euo pipefail

WIKI_ROOT=""

while [ $# -gt 0 ]; do
  case "$1" in
    --wiki-root)
      WIKI_ROOT="$2"
      shift 2
      ;;
    *)
      echo "Unknown arg: $1" >&2
      exit 1
      ;;
  esac
done

if [ -z "$WIKI_ROOT" ]; then
  echo "Usage: bash lint-wiki.sh --wiki-root <path>" >&2
  exit 1
fi

WIKI_ROOT="$(cd "$WIKI_ROOT" && pwd)"
BACKLOG="$WIKI_ROOT/wiki/_qa/lint-backlog.md"
mkdir -p "$(dirname "$BACKLOG")"

tmp_file="$(mktemp)"
trap 'rm -f "$tmp_file"' EXIT

echo "# Lint Backlog" > "$tmp_file"
echo "" >> "$tmp_file"
echo "> 自动生成于 $(date '+%Y-%m-%d %H:%M:%S')" >> "$tmp_file"
echo "" >> "$tmp_file"

issues=0

while IFS= read -r -d '' file; do
  refs=$(grep -o "\[\^e[0-9]\+\]" "$file" | sort -u || true)
  defs=$(grep -o "^\[\^e[0-9]\+\]:" "$file" | sed 's/:$//' | sort -u || true)

  while IFS= read -r ref; do
    [ -n "$ref" ] || continue
    if ! printf '%s\n' "$defs" | grep -F -- "$ref" >/dev/null; then
      echo "- [ ] 缺失脚注定义：
  - file: ${file#$WIKI_ROOT/}
  - ref: $ref" >> "$tmp_file"
      issues=$((issues + 1))
    fi
  done <<< "$refs"

  while IFS= read -r def; do
    [ -n "$def" ] || continue
    full_line=$(grep -F "${def}:" "$file" || true)
    if ! printf '%s' "$full_line" | grep -F "source=" >/dev/null || \
       ! printf '%s' "$full_line" | grep -F "para=" >/dev/null || \
       ! printf '%s' "$full_line" | grep -F "quote=" >/dev/null; then
      echo "- [ ] 脚注字段不完整：
  - file: ${file#$WIKI_ROOT/}
  - footnote: ${def}" >> "$tmp_file"
      issues=$((issues + 1))
    fi
  done <<< "$defs"

done < <(find "$WIKI_ROOT/wiki/sources" -type f -name '*.md' -print0 2>/dev/null)

while IFS= read -r -d '' file; do
  while IFS= read -r line; do
    [ -n "$line" ] || continue
    echo "- [ ] 待证实结论：
  - file: ${file#$WIKI_ROOT/}
  - text: $line" >> "$tmp_file"
    issues=$((issues + 1))
  done < <(grep "⚠待证实" "$file" || true)
done < <(find "$WIKI_ROOT/wiki" -type f -name '*.md' ! -path "$WIKI_ROOT/wiki/_qa/lint-backlog.md" -print0 2>/dev/null)

if [ "$issues" -eq 0 ]; then
  echo "（暂无）" >> "$tmp_file"
fi

mv "$tmp_file" "$BACKLOG"
echo "Lint done. issues=$issues"
echo "Backlog: $BACKLOG"
