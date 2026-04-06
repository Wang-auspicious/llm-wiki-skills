#!/bin/bash

set -euo pipefail

REPO_ROOT="$(cd "$(dirname "$0")/.." && pwd)"

fail() {
    echo "FAIL: $1" >&2
    exit 1
}

assert_file_contains() {
    local file="$1"
    local text="$2"

    if ! grep -F -- "$text" "$file" > /dev/null; then
        fail "Expected $file to contain: $text"
    fi
}

assert_file_not_contains() {
    local file="$1"
    local text="$2"

    if grep -F -- "$text" "$file" > /dev/null; then
        fail "Expected $file to not contain: $text"
    fi
}

assert_text_contains() {
    local text="$1"
    local expected="$2"

    if ! printf '%s' "$text" | grep -F -- "$expected" > /dev/null; then
        fail "Expected output to contain: $expected"
    fi
}

assert_path_exists() {
    local path="$1"

    [ -e "$path" ] || fail "Expected path to exist: $path"
}

make_stub() {
    local path="$1"
    local body="$2"

    printf '%s\n' "$body" > "$path"
    chmod +x "$path"
}

test_setup_runs_on_bash_3_2() {
    local tmp_dir output
    tmp_dir="$(mktemp -d)"
    trap 'rm -rf "$tmp_dir"' RETURN

    mkdir -p "$tmp_dir/home/.claude/skills" "$tmp_dir/bin"

    make_stub "$tmp_dir/bin/bun" '#!/bin/sh
mkdir -p node_modules
exit 0'

    make_stub "$tmp_dir/bin/lsof" '#!/bin/sh
exit 1'

    output="$(
        HOME="$tmp_dir/home" \
        PATH="$tmp_dir/bin:/usr/bin:/bin:/usr/sbin:/sbin" \
        bash "$REPO_ROOT/setup.sh" 2>&1
    )" || fail "setup.sh should run successfully under bash 3.2"

    [ -d "$tmp_dir/home/.claude/skills/baoyu-url-to-markdown" ] || fail "Expected baoyu-url-to-markdown to be installed"
    [ -d "$tmp_dir/home/.claude/skills/x-article-extractor" ] || fail "Expected x-article-extractor to be installed"
    [ -d "$tmp_dir/home/.claude/skills/youtube-transcript" ] || fail "Expected youtube-transcript to be installed"

    assert_text_contains "$output" "Chrome 调试端口 9222 未监听"
    assert_text_contains "$output" "open -na \"Google Chrome\" --args --remote-debugging-port=9222"
    assert_text_contains "$output" "未找到 uv"
}

test_install_dry_run_for_claude() {
    local tmp_dir output
    tmp_dir="$(mktemp -d)"
    trap 'rm -rf "$tmp_dir"' RETURN

    mkdir -p "$tmp_dir/home/.claude/skills"

    output="$(
        HOME="$tmp_dir/home" \
        bash "$REPO_ROOT/install.sh" --platform claude --dry-run 2>&1
    )" || fail "install.sh dry-run for Claude should succeed"

    assert_text_contains "$output" "平台：claude"
    assert_text_contains "$output" "$tmp_dir/home/.claude/skills/llm-wiki"
}

test_install_auto_refuses_ambiguous_platforms() {
    local tmp_dir output
    tmp_dir="$(mktemp -d)"
    trap 'rm -rf "$tmp_dir"' RETURN

    mkdir -p "$tmp_dir/home/.claude/skills" "$tmp_dir/home/.codex/skills"

    if output="$(
        HOME="$tmp_dir/home" \
        bash "$REPO_ROOT/install.sh" --platform auto 2>&1
    )"; then
        fail "install.sh auto should fail when multiple platform homes are present"
    fi

    assert_text_contains "$output" "检测到多个可用平台"
    assert_text_contains "$output" "--platform"
}

test_install_openclaw_copies_bundle() {
    local tmp_dir
    tmp_dir="$(mktemp -d)"
    trap 'rm -rf "$tmp_dir"' RETURN

    mkdir -p "$tmp_dir/home/.openclaw/skills" "$tmp_dir/bin"

    make_stub "$tmp_dir/bin/bun" '#!/bin/sh
mkdir -p node_modules
exit 0'

    make_stub "$tmp_dir/bin/lsof" '#!/bin/sh
exit 1'

    HOME="$tmp_dir/home" \
    PATH="$tmp_dir/bin:/usr/bin:/bin:/usr/sbin:/sbin" \
    bash "$REPO_ROOT/install.sh" --platform openclaw > /dev/null 2>&1 || fail "install.sh should install for OpenClaw"

    assert_path_exists "$tmp_dir/home/.openclaw/skills/llm-wiki/SKILL.md"
    assert_path_exists "$tmp_dir/home/.openclaw/skills/llm-wiki/install.sh"
    assert_path_exists "$tmp_dir/home/.openclaw/skills/baoyu-url-to-markdown"
}

test_init_creates_backlog_and_language() {
    local tmp_dir wiki_root
    tmp_dir="$(mktemp -d)"
    trap 'rm -rf "$tmp_dir"' RETURN

    wiki_root="$tmp_dir/Test Wiki"
    bash "$REPO_ROOT/scripts/init-wiki.sh" "$wiki_root" "测试主题" "English" > /dev/null

    assert_file_contains "$wiki_root/.wiki-schema.md" "- 语言：English"
    assert_file_not_contains "$wiki_root/.wiki-schema.md" "{{LANGUAGE}}"
    assert_path_exists "$wiki_root/wiki/_qa/lint-backlog.md"
}

test_required_scripts_exist() {
    assert_path_exists "$REPO_ROOT/scripts/compile-source.py"
    assert_path_exists "$REPO_ROOT/scripts/status-wiki.sh"
    assert_path_exists "$REPO_ROOT/scripts/lint-wiki.sh"
    assert_path_exists "$REPO_ROOT/scripts/build-knowledge-graph.py"
    assert_path_exists "$REPO_ROOT/scripts/run-python.sh"
}


test_source_template_has_evidence_protocol() {
    assert_file_contains "$REPO_ROOT/templates/source-template.md" "[^e1]"
    assert_file_contains "$REPO_ROOT/templates/source-template.md" "source="
    assert_file_contains "$REPO_ROOT/templates/source-template.md" "para="
    assert_file_contains "$REPO_ROOT/templates/source-template.md" "quote="
    assert_file_contains "$REPO_ROOT/templates/source-template.md" "⚠待证实"
}

test_schema_mentions_backlog() {
    assert_file_contains "$REPO_ROOT/templates/schema-template.md" "wiki/_qa/lint-backlog.md"
}

test_readme_positioning() {
    assert_file_contains "$REPO_ROOT/README.md" "这是 **Skill 项目**，不是 Obsidian 插件"
    assert_file_contains "$REPO_ROOT/README.md" "不会自动处理"
    assert_file_contains "$REPO_ROOT/README.md" "5 分钟快速开始"
}

test_platform_claude_doc_positioning() {
    assert_file_contains "$REPO_ROOT/platforms/claude/CLAUDE.md" "Skill（不是 Obsidian 插件）"
}

test_end_to_end_compile_lint_status_graph() {
    local tmp_dir wiki_root status_output
    tmp_dir="$(mktemp -d)"
    trap 'rm -rf "$tmp_dir"' RETURN

    cat > "$tmp_dir/probe.py" <<'EOF'
print("probe-ok")
EOF

    if ! bash "$REPO_ROOT/scripts/run-python.sh" "$tmp_dir/probe.py" >/dev/null 2>&1; then
        fail "Python runtime unavailable; cannot validate compile/graph core workflows"
    fi

    wiki_root="$tmp_dir/wiki"

    bash "$REPO_ROOT/scripts/init-wiki.sh" "$wiki_root" "端到端测试" "中文" > /dev/null

    cat > "$wiki_root/raw/notes/sample.md" <<'EOF'
这是第一段，内容足够长，可以支持一个基础结论并给出证据脚注。

短句。

这是第三段，用于生成第二条有证据的结论，保证脚注机制可运行。
EOF

    bash "$REPO_ROOT/scripts/run-python.sh" "$REPO_ROOT/scripts/compile-source.py" --wiki-root "$wiki_root" --input "$wiki_root/raw/notes/sample.md" > /dev/null

    bash "$REPO_ROOT/scripts/lint-wiki.sh" --wiki-root "$wiki_root" > /dev/null
    bash "$REPO_ROOT/scripts/lint-wiki.sh" --wiki-root "$wiki_root" > /dev/null

    status_output="$(bash "$REPO_ROOT/scripts/status-wiki.sh" --wiki-root "$wiki_root")"
    assert_text_contains "$status_output" "知识库状态"
    assert_text_contains "$status_output" "sources: 1"

    bash "$REPO_ROOT/scripts/run-python.sh" "$REPO_ROOT/scripts/build-knowledge-graph.py" --wiki-root "$wiki_root" > /dev/null

    assert_path_exists "$wiki_root/wiki/knowledge-graph.md"
    assert_file_contains "$wiki_root/wiki/knowledge-graph.md" '```mermaid'
    assert_file_contains "$wiki_root/wiki/_qa/lint-backlog.md" "# Lint Backlog"
}

test_setup_runs_on_bash_3_2
test_install_dry_run_for_claude
test_install_auto_refuses_ambiguous_platforms
test_install_openclaw_copies_bundle
test_init_creates_backlog_and_language
test_required_scripts_exist
test_source_template_has_evidence_protocol
test_schema_mentions_backlog
test_readme_positioning
test_platform_claude_doc_positioning
test_end_to_end_compile_lint_status_graph

echo "All regression checks passed."
