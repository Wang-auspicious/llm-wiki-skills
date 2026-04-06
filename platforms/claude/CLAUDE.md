# Claude Code 入口

这是 llm-wiki 的 Claude 平台入口。项目定位为 **Skill（不是 Obsidian 插件）**。

## 安装

```bash
bash install.sh --platform claude
```

默认路径：`~/.claude/skills/llm-wiki`

## 快速执行

```bash
# 初始化
bash ~/.claude/skills/llm-wiki/scripts/init-wiki.sh "$HOME/Documents/my-wiki" "我的知识库" "中文"

# 编译单素材
bash ~/.claude/skills/llm-wiki/scripts/run-python.sh ~/.claude/skills/llm-wiki/scripts/compile-source.py \
  --wiki-root "$HOME/Documents/my-wiki" \
  --input "$HOME/Documents/my-wiki/raw/notes/first-note.md"

# lint
bash ~/.claude/skills/llm-wiki/scripts/lint-wiki.sh --wiki-root "$HOME/Documents/my-wiki"

# graph
bash ~/.claude/skills/llm-wiki/scripts/run-python.sh ~/.claude/skills/llm-wiki/scripts/build-knowledge-graph.py --wiki-root "$HOME/Documents/my-wiki"
```

## 说明

- 把内容放进 raw 不会自动处理；需要在会话中触发 ingest/batch-ingest。
- 结果产物都在 wiki 目录，适合 Obsidian 浏览和回链。
