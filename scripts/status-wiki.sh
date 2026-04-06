#!/bin/bash
# Wiki status reporter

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
  echo "Usage: bash status-wiki.sh --wiki-root <path>" >&2
  exit 1
fi

WIKI_ROOT="$(cd "$WIKI_ROOT" && pwd)"

count_md() {
  local dir="$1"
  if [ -d "$dir" ]; then
    find "$dir" -type f -name '*.md' | wc -l | tr -d ' '
  else
    echo "0"
  fi
}

sources_count=$(count_md "$WIKI_ROOT/wiki/sources")
entities_count=$(count_md "$WIKI_ROOT/wiki/entities")
topics_count=$(count_md "$WIKI_ROOT/wiki/topics")
comparisons_count=$(count_md "$WIKI_ROOT/wiki/comparisons")
synthesis_count=$(count_md "$WIKI_ROOT/wiki/synthesis")

pending_count=$(grep -R "⚠待证实" "$WIKI_ROOT/wiki" --include='*.md' 2>/dev/null | wc -l | tr -d ' ' || true)

footnote_lines=$(grep -R "^\[\^e[0-9]\+\]:" "$WIKI_ROOT/wiki/sources" --include='*.md' 2>/dev/null | wc -l | tr -d ' ' || true)
insight_lines=$(grep -R "^[0-9]\+\. .*\[\^e[0-9]\+\]" "$WIKI_ROOT/wiki/sources" --include='*.md' 2>/dev/null | wc -l | tr -d ' ' || true)

coverage="0"
if [ "$insight_lines" -gt 0 ]; then
  coverage=$((footnote_lines * 100 / insight_lines))
fi

echo "知识库状态"
echo "- 路径: $WIKI_ROOT"
echo "- sources: $sources_count"
echo "- entities: $entities_count"
echo "- topics: $topics_count"
echo "- comparisons: $comparisons_count"
echo "- synthesis: $synthesis_count"
echo "- 待证实: $pending_count"
echo "- 证据覆盖率(近似): ${coverage}%"
