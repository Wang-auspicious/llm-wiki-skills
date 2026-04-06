# llm-wiki v1 Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** 交付可发布的 llm-wiki v1（Skill 形态），实现段落级证据可追溯、8 工作流可执行、知识图谱与质量检查。

**Architecture:** 以 `SKILL.md` 定义工作流协议，以 `scripts/` 提供可复用自动化命令（init/ingest/status/lint/graph），以 `templates/` 固化页面格式与证据规范。运行场景为 agent 触发执行，Obsidian 负责可视化与内容浏览。

**Tech Stack:** Markdown, Bash, Python 3, Mermaid

---

### Task 1: 重构知识库协议与模板

**Files:**
- Modify: `SKILL.md`
- Modify: `templates/schema-template.md`
- Modify: `templates/source-template.md`
- Modify: `templates/log-template.md`

- [ ] **Step 1: 写出失败标准清单（手动）**

```markdown
- source 页面缺少 [^eN] 脚注
- 证据不足条目没有 ⚠待证实 标记
- backlog 文件不存在
```

- [ ] **Step 2: 按失败标准重写 `templates/source-template.md`**

```markdown
## 核心结论（证据脚注）
- 结论 A[^e1]

## 证据脚注
[^e1]: source=... ; para=... ; quote="..."
```

- [ ] **Step 3: 在 `schema-template.md` 加入证据协议与 QA 规则**

```markdown
- 核心结论必须带脚注
- 无证据结论允许写入，但必须标注 ⚠待证实
- 待证实项写入 wiki/_qa/lint-backlog.md
```

- [ ] **Step 4: 重写 `SKILL.md` 的 8 个工作流定义并对齐新协议**

```markdown
init / ingest / batch-ingest / query / digest / lint / status / graph
```

- [ ] **Step 5: 运行文本检查**

Run: `bash tests/regression.sh`
Expected: 与模板和流程相关检查通过

---

### Task 2: 增加可执行脚本层（ingest/status/lint/graph）

**Files:**
- Modify: `scripts/init-wiki.sh`
- Create: `scripts/compile-source.py`
- Create: `scripts/status-wiki.sh`
- Create: `scripts/lint-wiki.sh`
- Create: `scripts/build-knowledge-graph.py`

- [ ] **Step 1: 为 init 增加 QA 目录与 backlog 初始化**

```bash
mkdir -p "$WIKI_ROOT/wiki/_qa"
cat > "$WIKI_ROOT/wiki/_qa/lint-backlog.md" <<'EOF'
# Lint Backlog

（暂无）
EOF
```

- [ ] **Step 2: 写 `compile-source.py` 最小实现（从 raw 生成 source 摘要 + 脚注）**

```python
# 输入 raw 文件路径，输出 wiki/sources/{date}-{slug}.md
# 以段落编号构造 [^e1] ... 脚注
```

- [ ] **Step 3: 写 `status-wiki.sh`（统计 sources/entities/topics 与待证实）**

```bash
find "$WIKI_ROOT/wiki/sources" -name '*.md' | wc -l
grep -R "⚠待证实" "$WIKI_ROOT/wiki" | wc -l
```

- [ ] **Step 4: 写 `lint-wiki.sh`（检查脚注缺失/断链并更新 backlog）**

```bash
# 扫描 sources/*.md 中脚注引用与定义
# 汇总到 wiki/_qa/lint-backlog.md
```

- [ ] **Step 5: 写 `build-knowledge-graph.py`（生成 Mermaid 图）**

```python
# 提取 [[Link]] 关系，输出 graph LR 到 wiki/knowledge-graph.md
```

- [ ] **Step 6: 运行脚本冒烟测试**

Run: `python3 scripts/compile-source.py --help`
Expected: 返回命令帮助文本

Run: `python3 scripts/build-knowledge-graph.py --help`
Expected: 返回命令帮助文本

---

### Task 3: 重写发布级 README 与使用文档

**Files:**
- Modify: `README.md`
- Modify: `platforms/claude/CLAUDE.md`

- [ ] **Step 1: 在 README 重写定位与运行场景**

```markdown
- 这是 Skill，不是 Obsidian 插件
- raw 放素材，agent 执行后写 wiki
```

- [ ] **Step 2: 补充三类主输入源示例**

```markdown
- 网页文章
- arXiv PDF 精读结果（raw/pdfs/*.md）
- raw/notes/*.md 手工记录
```

- [ ] **Step 3: 补充 5 分钟快速路径与命令**

```bash
bash install.sh --platform claude
bash ~/.claude/skills/llm-wiki/scripts/init-wiki.sh "<path>" "<topic>"
```

- [ ] **Step 4: 补充“可追溯脚注亮点”说明与示例页面片段**

```markdown
结论[^e1] -> raw 段落证据
```

- [ ] **Step 5: 校对平台入口文档一致性**

Run: `grep -n "Skill，不是 Obsidian 插件" README.md platforms/claude/CLAUDE.md`
Expected: 两处都包含一致表述

---

### Task 4: 扩展回归测试并执行验证

**Files:**
- Modify: `tests/regression.sh`

- [ ] **Step 1: 增加新检查项（脚注协议、backlog、脚本存在）**

```bash
assert_file_contains "$REPO_ROOT/templates/source-template.md" "[^e1]"
assert_path_exists "$REPO_ROOT/scripts/compile-source.py"
assert_path_exists "$REPO_ROOT/scripts/lint-wiki.sh"
```

- [ ] **Step 2: 增加 init 后 backlog 文件检查**

```bash
assert_path_exists "$wiki_root/wiki/_qa/lint-backlog.md"
```

- [ ] **Step 3: 运行回归测试**

Run: `bash tests/regression.sh`
Expected: `All regression checks passed.`

- [ ] **Step 4: 修复失败直到通过**

Run: `bash tests/regression.sh`
Expected: 全部通过

---

### Task 5: 代码审查与交付

**Files:**
- Review: 全部变更文件

- [ ] **Step 1: 调用 code-reviewer 审查本次改动**

```text
检查一致性、脚注协议可执行性、脚本健壮性、README 可读性
```

- [ ] **Step 2: 修复 CRITICAL/HIGH 问题并复跑回归**

Run: `bash tests/regression.sh`
Expected: 全部通过

- [ ] **Step 3: 输出交付清单**

```markdown
- 新增脚本
- 重写模板
- 重写 README
- 验证结果
```

---

## Spec Coverage Check

- 段落级可追溯：Task 1 + Task 2
- 8 工作流闭环：Task 1
- backlog 与质量闭环：Task 2 + Task 4
- 知识图谱：Task 2
- 发布级 README：Task 3

## Placeholder Scan

- 无 TBD/TODO 占位
- 每个任务含明确文件与命令

## Type/Name Consistency

- backlog 路径统一为 `wiki/_qa/lint-backlog.md`
- 图谱文件统一为 `wiki/knowledge-graph.md`
- 证据脚注统一为 `[^eN]`
