# llm-wiki v1 设计文档（Skill 形态）

- 日期：2026-04-06
- 状态：已通过用户分节确认（v1）
- 基线：`sdyckjq-lab/llm-wiki-skill` 思路参考，内容与实现重写

---

## 1. 产品定义与运行场景

### 1.1 产品形态

本项目 v1 定位为 **Skill 工程**，不是 Obsidian 插件：

- 主体：`SKILL.md` + 脚本 + 模板 + 回归测试
- 前端：Obsidian 作为知识库浏览与编辑界面
- 触发：由 Claude/Codex/OpenClaw 等 agent 执行 skill 工作流

### 1.2 运行方式

1. 用户将素材放入知识库目录的 `raw/`。
2. 用户在 agent 中发出命令（如 ingest/batch-ingest）。
3. Skill 执行处理并写入 `wiki/`、`index.md`、`log.md`。
4. 用户在 Obsidian 查看双链与图谱结果。

### 1.3 自动化边界

- v1：手动触发优先（稳定、可控）
- 后续：可扩展定时扫描/自动调度（不在本次范围）

---

## 2. 目标与优先级

### 2.1 目标优先级

- 最高优先：**B 质量提升**，且以 **A 段落级可追溯** 作为核心亮点
- 第二优先：D 流程完备（8 个工作流可执行）
- 可视化优先：知识地图（graph）

### 2.2 非目标

- 不在 v1 做 Obsidian 插件开发
- 不在 v1 实现后台常驻自动 ingest

---

## 3. 信息架构与数据模型

## 3.1 目录结构（v1）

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

### 3.2 核心对象

- **Raw Source**：原始素材文件（不可改写）
- **Source Summary Page**：素材摘要页（证据脚注主战场）
- **Evidence Footnote**：段落级证据脚注
- **Lint Backlog Item**：待证实/待修复项

### 3.3 证据脚注协议（A 方案）

正文示例：

```markdown
该方法在复现实验中显著降低环境漂移风险。[^e1]
```

脚注示例：

```markdown
[^e1]: source=raw/pdfs/2026-04-06-paper-notes.md ; para=12 ; quote="..."
```

规则：

1. 核心结论必须脚注化。
2. 脚注必须包含 `source` + `para` + `quote`。
3. 无法提供合格证据时，结论允许写入但需标注 `⚠待证实`，并入 `wiki/_qa/lint-backlog.md`。

---

## 4. raw → wiki 处理管道（v1）

1. 素材读入（网页提取结果 / PDF精读结果 / raw手工md）
2. 段落切分与编号（形成证据块）
3. 结论生成与证据绑定
4. 生成 `wiki/sources/{date}-{slug}.md`
5. 更新 `index.md` 与 `log.md`
6. 证据不足项写入 backlog
7. 可选更新实体/主题关联

---

## 5. 8 个工作流落地定义

## 5.1 init

- 输入：主题、路径、语言
- 输出：目录与种子文件初始化
- 增强：自动创建 `wiki/_qa/lint-backlog.md`

## 5.2 ingest（核心）

- 输入：单素材（URL/文件/文本）
- 输出：source 摘要页 + 索引日志更新
- 增强：段落级脚注、待证实标记与 backlog 入队

## 5.3 batch-ingest

- 输入：目录或文件批次
- 输出：批量 source 页与增量更新
- 增强：批次级证据覆盖率汇总

## 5.4 query

- 输入：知识问题
- 输出：基于 wiki 页回答
- 规则：优先引用 source 页；证据薄弱时显式提示

## 5.5 digest

- 输入：主题关键词
- 输出：`wiki/synthesis/{topic}-deep-dive.md`
- 规则：综合结论需可回链到 source 页

## 5.6 lint

- 输入：全库或采样范围
- 输出：健康报告 + backlog 更新
- 检查项：断链脚注、待证实项、证据一致性

## 5.7 status

- 输入：可选路径
- 输出：总览统计
- 新增指标：证据覆盖率、待证实数量

## 5.8 graph

- 输入：wiki 双向链接
- 输出：`wiki/knowledge-graph.md`（Mermaid）
- 增强：高连接节点高亮 + 孤立页列表

---

## 6. 技术改造清单（文件级）

必须改造：

1. `SKILL.md`：重写/收敛 8 工作流执行规范
2. `templates/source-template.md`：升级为证据脚注结构
3. `templates/schema-template.md`：加入证据协议与 QA 规则
4. `templates/log-template.md`：加入质量字段
5. `scripts/init-wiki.sh`：创建 `_qa/lint-backlog.md`
6. `README.md`：重写定位、安装、运行、示例、亮点
7. `tests/regression.sh`：增加脚注与 backlog 回归

---

## 7. 失败与异常策略

1. 提取失败：保留 raw 记录 + 记录失败原因，不生成伪结论
2. 证据不足：`⚠待证实` + backlog
3. 批处理中断：已完成项保留，允许断点续跑

---

## 8. 验收标准（Definition of Done）

1. 8 个工作流主路径可执行
2. `wiki/sources/*` 支持段落级脚注证据
3. 证据不足项会进入 `wiki/_qa/lint-backlog.md`
4. `wiki/knowledge-graph.md` 可生成 Mermaid 图
5. README 可支持新用户在 5 分钟完成首次 ingest

---

## 9. 发布说明（v1）

- 对外定位：面向 Obsidian + Agent 的可追溯知识库 skill
- 核心卖点：段落级证据可追溯 + 知识地图 + 8 工作流闭环
- 法律风险控制：保持高层方法借鉴，文档与实现表达重写并形成独立项目叙述
