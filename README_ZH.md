# llm-wiki

<div align="right">

[English](./README.md) | **简体中文**

</div>

一个面向长期研究与工程沉淀的知识编译工作流（agent 驱动）。

llm-wiki 将原始素材持续编译为结构化、可链接、可追溯的 wiki 资产，适合在 Obsidian 等 markdown 环境中长期维护。

---

## 核心能力

- **带证据脚注的素材摘要页**
  - 生成 `wiki/sources/*.md`，核心结论使用 `[^eN]` 脚注。
  - 脚注包含 `source`、`para`、`quote` 三要素。

- **待证实质量队列**
  - 证据不足的结论会进入 `wiki/_qa/lint-backlog.md`。

- **8 个工作流命令**
  - `init`、`ingest`、`batch-ingest`、`query`、`digest`、`lint`、`status`、`graph`。

- **知识图谱生成**
  - 基于 wiki 双链自动生成 `wiki/knowledge-graph.md`（Mermaid）。

---

## 目录结构

```text
<wiki-root>/
├── raw/
│   ├── articles/
│   ├── pdfs/
│   ├── notes/
│   └── ...
├── wiki/
│   ├── sources/
│   ├── entities/
│   ├── topics/
│   ├── comparisons/
│   ├── synthesis/
│   ├── knowledge-graph.md
│   └── _qa/
│       └── lint-backlog.md
├── index.md
├── log.md
└── .wiki-schema.md
```

---

## 安装

```bash
# Claude Code
bash install.sh --platform claude

# Codex
bash install.sh --platform codex

# OpenClaw
bash install.sh --platform openclaw
```

默认安装路径：

- Claude: `~/.claude/skills/llm-wiki`
- Codex: `~/.codex/skills/llm-wiki`
- OpenClaw: `~/.openclaw/skills/llm-wiki`

---

## 快速开始（5分钟）

```bash
# 1) 初始化知识库
bash ~/.claude/skills/llm-wiki/scripts/init-wiki.sh "$HOME/Documents/my-wiki" "我的知识库" "中文"

# 2) 编译一条 raw 素材为 source 页面
bash ~/.claude/skills/llm-wiki/scripts/run-python.sh ~/.claude/skills/llm-wiki/scripts/compile-source.py \
  --wiki-root "$HOME/Documents/my-wiki" \
  --input "$HOME/Documents/my-wiki/raw/notes/first-note.md"

# 3) 运行质量检查
bash ~/.claude/skills/llm-wiki/scripts/lint-wiki.sh --wiki-root "$HOME/Documents/my-wiki"

# 4) 生成图谱
bash ~/.claude/skills/llm-wiki/scripts/run-python.sh ~/.claude/skills/llm-wiki/scripts/build-knowledge-graph.py \
  --wiki-root "$HOME/Documents/my-wiki"
```

---

## 运行脚本

- `scripts/init-wiki.sh` — 初始化知识库结构与种子文件
- `scripts/compile-source.py` — 将单个 raw 文件编译为带证据脚注的 source 页面
- `scripts/lint-wiki.sh` — 检测证据问题并更新 QA backlog
- `scripts/status-wiki.sh` — 输出知识库规模与证据覆盖率摘要
- `scripts/build-knowledge-graph.py` — 基于 `[[链接]]` 生成 Mermaid 图谱
- `scripts/run-python.sh` — 跨平台 Python 启动器（`python3` → `python` → `py -3`）

---

## 平台入口

- Claude: `platforms/claude/CLAUDE.md`
- Codex: `platforms/codex/AGENTS.md`
- OpenClaw: `platforms/openclaw/README.md`

---

## License

MIT
