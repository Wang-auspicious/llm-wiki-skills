# llm-wiki

<div align="right">

**English** | [简体中文](./README_ZH.md)

</div>

A production-oriented knowledge compilation workflow for agent-driven research and engineering notes.

llm-wiki transforms raw materials into structured, linkable, evidence-backed wiki assets designed for long-horizon work.

---

## Key Capabilities

- **Evidence-Linked Source Summaries**
  - Generate `wiki/sources/*.md` pages with footnote-style evidence references (`[^eN]`).
  - Footnotes include `source`, `para`, and `quote` fields for traceability.

- **Quality Backlog for Unverified Claims**
  - Claims lacking sufficient evidence are marked and tracked in `wiki/_qa/lint-backlog.md`.

- **8 Workflow Commands**
  - `init`, `ingest`, `batch-ingest`, `query`, `digest`, `lint`, `status`, `graph`.

- **Knowledge Graph Generation**
  - Build `wiki/knowledge-graph.md` with Mermaid relationships extracted from wiki links.

---

## Repository Layout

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

## Install

```bash
# Claude Code
bash install.sh --platform claude

# Codex
bash install.sh --platform codex

# OpenClaw
bash install.sh --platform openclaw
```

Default installation targets:

- Claude: `~/.claude/skills/llm-wiki`
- Codex: `~/.codex/skills/llm-wiki`
- OpenClaw: `~/.openclaw/skills/llm-wiki`

---

## Quick Start (5 minutes)

```bash
# 1) Initialize a wiki workspace
bash ~/.claude/skills/llm-wiki/scripts/init-wiki.sh "$HOME/Documents/my-wiki" "My Wiki" "English"

# 2) Compile one raw source into a wiki source page
bash ~/.claude/skills/llm-wiki/scripts/run-python.sh ~/.claude/skills/llm-wiki/scripts/compile-source.py \
  --wiki-root "$HOME/Documents/my-wiki" \
  --input "$HOME/Documents/my-wiki/raw/notes/first-note.md"

# 3) Run quality checks
bash ~/.claude/skills/llm-wiki/scripts/lint-wiki.sh --wiki-root "$HOME/Documents/my-wiki"

# 4) Build graph view
bash ~/.claude/skills/llm-wiki/scripts/run-python.sh ~/.claude/skills/llm-wiki/scripts/build-knowledge-graph.py \
  --wiki-root "$HOME/Documents/my-wiki"
```

---

## Runtime Scripts

- `scripts/init-wiki.sh` — initialize workspace structure and seed files
- `scripts/compile-source.py` — compile a raw file into an evidence-linked source summary
- `scripts/lint-wiki.sh` — detect evidence issues and update QA backlog
- `scripts/status-wiki.sh` — summarize wiki metrics and evidence coverage
- `scripts/build-knowledge-graph.py` — generate Mermaid graph from `[[links]]`
- `scripts/run-python.sh` — cross-platform Python launcher (`python3` → `python` → `py -3`)

---

## Platform Entrypoints

- Claude: `platforms/claude/CLAUDE.md`
- Codex: `platforms/codex/AGENTS.md`
- OpenClaw: `platforms/openclaw/README.md`

---

## License

MIT
