#!/bin/bash
# llm-wiki 初始化脚本
# 用法：bash init-wiki.sh <知识库路径> <主题> [语言]

set -e

WIKI_ROOT="${1:-$HOME/Documents/我的知识库}"
TOPIC="${2:-我的知识库}"
LANGUAGE="${3:-中文}"
DATE=$(date +%Y-%m-%d)
SKILL_DIR="$(cd "$(dirname "$0")/.." && pwd)"

replace_vars() {
    local input_file="$1"
    local output_file="$2"
    TOPIC_VALUE="$TOPIC" \
    DATE_VALUE="$DATE" \
    WIKI_ROOT_VALUE="$WIKI_ROOT" \
    LANGUAGE_VALUE="$LANGUAGE" \
    perl -pe '
        s/\{\{TOPIC\}\}/$ENV{TOPIC_VALUE}/g;
        s/\{\{DATE\}\}/$ENV{DATE_VALUE}/g;
        s/\{\{WIKI_ROOT\}\}/$ENV{WIKI_ROOT_VALUE}/g;
        s/\{\{LANGUAGE\}\}/$ENV{LANGUAGE_VALUE}/g;
    ' "$input_file" > "$output_file"
}

echo "正在创建知识库..."
echo "  路径：$WIKI_ROOT"
echo "  主题：$TOPIC"
echo "  语言：$LANGUAGE"

mkdir -p "$WIKI_ROOT"/raw/{articles,tweets,wechat,xiaohongshu,zhihu,pdfs,notes,assets}
mkdir -p "$WIKI_ROOT"/wiki/{entities,topics,sources,comparisons,synthesis,_qa}

echo "[完成] 目录结构已创建"

replace_vars "$SKILL_DIR/templates/schema-template.md" "$WIKI_ROOT/.wiki-schema.md"
replace_vars "$SKILL_DIR/templates/index-template.md" "$WIKI_ROOT/index.md"
replace_vars "$SKILL_DIR/templates/log-template.md" "$WIKI_ROOT/log.md"
replace_vars "$SKILL_DIR/templates/overview-template.md" "$WIKI_ROOT/wiki/overview.md"

cat > "$WIKI_ROOT/wiki/_qa/lint-backlog.md" <<EOF
# Lint Backlog

> 待证实和待修复项会自动汇总到这里

（暂无）
EOF

echo "[完成] QA backlog 已生成"

echo "知识库创建完成：$WIKI_ROOT"
