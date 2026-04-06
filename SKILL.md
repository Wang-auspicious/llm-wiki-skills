---
name: llm-wiki
description: |
  面向 Obsidian + Agent 的可追溯知识库 skill。用于把 raw 素材编译为结构化 wiki，
  支持 init/ingest/batch-ingest/query/digest/lint/status/graph 八个工作流。
  当用户明确提到“知识库 / wiki / llm-wiki / 消化素材 / 查询知识库 / 图谱 / 健康检查”时触发。
---

# llm-wiki v1（Skill 形态）

> 这是一个 **Skill**，不是 Obsidian 插件。Obsidian 是展示层；处理动作由 Agent 执行。

## 0. 运行模型（必须先理解）

1. 用户把素材放到 `raw/`
2. 用户在 Agent 会话里发命令（如“消化 raw/pdfs/xxx.md”）
3. Skill 调用脚本并写回 `wiki/`、`index.md`、`log.md`
4. 用户在 Obsidian 查看结果

**结论：** 把文件放进 `raw/` 不会自动处理，必须由 Agent 执行工作流。

## 1. 核心原则

1. **证据优先**：`wiki/sources/*.md` 的核心结论使用脚注 `[^eN]`
2. **段落级可追溯**：每个脚注包含 `source`、`para`、`quote`
3. **证据不足可写入**：必须标 `⚠待证实`，并纳入 `wiki/_qa/lint-backlog.md`
4. **可回放**：任何结果都应能追溯到 raw 或 source 页面

## 2. 目录约定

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

## 3. Script Directory

- `init-wiki.sh`: 初始化知识库
- `compile-source.py`: 单素材编译（raw -> source 摘要页）
- `status-wiki.sh`: 统计知识库状态
- `lint-wiki.sh`: 健康检查并更新 backlog
- `build-knowledge-graph.py`: 生成 Mermaid 图谱

路径解析：

```bash
SKILL_DIR="$(dirname "$0")"
```

## 4. 前置检查

每次执行前：

1. 优先把当前目录作为 wiki 根目录（若存在 `.wiki-schema.md`）
2. 否则读取 `~/.llm-wiki-path`
3. 若都不存在，先走 `init`

## 5. 工作流路由

| 用户意图 | 工作流 |
|---|---|
| 初始化 / 新建知识库 | init |
| 给 URL / 文件路径 / “消化这篇” | ingest |
| “批量消化” / 给目录 | batch-ingest |
| “查询 / 关于xx / xx是什么” | query |
| “深度分析 / digest / 综述” | digest |
| “健康检查 / lint” | lint |
| “状态 / 现在有什么” | status |
| “图谱 / graph / 知识地图” | graph |

---

## 工作流 1：init

### 输入
- 路径（可选）
- 主题（可选）
- 语言（默认中文）

### 动作

```bash
bash ${SKILL_DIR}/scripts/init-wiki.sh "<path>" "<topic>" "中文"
```

并记录：

```bash
echo "<path>" > ~/.llm-wiki-path
```

### 输出
- 目录骨架
- 模板文件
- `wiki/_qa/lint-backlog.md`

---

## 工作流 2：ingest（核心）

### 输入
- 单条素材：URL / raw 文件 / 粘贴文本

### 动作

1. URL 场景先提取文本（可用依赖 skill）
2. 产出 raw 文件后，执行：

```bash
bash ${SKILL_DIR}/scripts/run-python.sh ${SKILL_DIR}/scripts/compile-source.py \
  --wiki-root "<wiki-root>" \
  --input "<raw-file-path>"
```

3. 执行 lint 收敛待证实项：

```bash
bash ${SKILL_DIR}/scripts/lint-wiki.sh --wiki-root "<wiki-root>"
```

### 输出
- `wiki/sources/{date}-{slug}.md`
- 更新 `index.md`、`log.md`
- 证据不足项进入 backlog

---

## 工作流 3：batch-ingest

### 输入
- 目录路径（常见：`raw/`）

### 动作

```bash
# 支持：md/txt
for f in "<dir>"/*.md "<dir>"/*.txt; do
  [ -f "$f" ] || continue
  bash ${SKILL_DIR}/scripts/run-python.sh ${SKILL_DIR}/scripts/compile-source.py --wiki-root "<wiki-root>" --input "$f"
done
bash ${SKILL_DIR}/scripts/lint-wiki.sh --wiki-root "<wiki-root>"
```

### 输出
- 批量 source 摘要页
- backlog 更新

---

## 工作流 4：query

### 输入
- 用户问题

### 动作
1. 先读 `index.md`
2. 再读相关 `wiki/sources` / `wiki/topics` / `wiki/entities`
3. 回答时优先给出来源页链接（`[[页面名]]`）

### 输出
- 可回链回答

---

## 工作流 5：digest

### 输入
- 主题关键词

### 动作
1. 聚合相关页面
2. 生成深度报告到 `wiki/synthesis/{topic}-deep-dive.md`
3. 结论优先引用 source 页，避免无来源断言

### 输出
- 可沉淀的综合报告

---

## 工作流 6：lint

### 输入
- `--wiki-root`

### 动作

```bash
bash ${SKILL_DIR}/scripts/lint-wiki.sh --wiki-root "<wiki-root>"
```

### 检查项
- 脚注引用有定义
- 脚注定义含 `source/para/quote`
- `⚠待证实` 汇总
- backlog 文件有效

---

## 工作流 7：status

### 输入
- `--wiki-root`

### 动作

```bash
bash ${SKILL_DIR}/scripts/status-wiki.sh --wiki-root "<wiki-root>"
```

### 输出
- source/entity/topic 数量
- `⚠待证实` 数量
- 证据覆盖率（近似）

---

## 工作流 8：graph

### 输入
- `--wiki-root`

### 动作

```bash
bash ${SKILL_DIR}/scripts/run-python.sh ${SKILL_DIR}/scripts/build-knowledge-graph.py --wiki-root "<wiki-root>"
```

### 输出
- `wiki/knowledge-graph.md`（Mermaid）
- 节点与边计数

---

## 6. 失败处理

- 提取失败：记录失败，不伪造结论
- 证据不足：`⚠待证实` + backlog
- 批量中断：保留已完成项，可继续执行

## 7. 推荐交互文案（中文）

- 初始化：`帮我初始化知识库，主题是 xxx，路径是 xxx`
- 单条消化：`消化这个文件：raw/pdfs/xxx.md`
- 批量消化：`把 raw/notes 下面都消化`
- 健康检查：`跑一次知识库 lint`
- 图谱：`生成知识图谱`

## 8. 说明

该 skill 的目标是“把知识编译为可维护资产”，不是一次性总结。若用户只想临时总结，不强制触发本 skill。