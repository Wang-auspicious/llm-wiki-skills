# Wiki Schema（知识库配置规范）

> 本文件定义 llm-wiki 的结构、证据协议与质量规则。

## 知识库信息

- 主题：{{TOPIC}}
- 创建日期：{{DATE}}
- 语言：{{LANGUAGE}}
- 版本：2.0

## 目录结构

```text
{{WIKI_ROOT}}/
├── raw/                    # 原始素材（默认只读归档）
│   ├── articles/
│   ├── tweets/
│   ├── wechat/
│   ├── xiaohongshu/
│   ├── zhihu/
│   ├── pdfs/
│   ├── notes/
│   └── assets/
├── wiki/
│   ├── sources/            # 每个素材一页
│   ├── entities/           # 实体页
│   ├── topics/             # 主题页
│   ├── comparisons/        # 对比页
│   ├── synthesis/          # 综合页
│   ├── knowledge-graph.md  # 图谱页（Mermaid）
│   └── _qa/
│       └── lint-backlog.md # 待证实与待修复队列
├── index.md
├── log.md
└── .wiki-schema.md
```

## 页面命名规范

- 实体页：`wiki/entities/{名称}.md`
- 主题页：`wiki/topics/{主题}.md`
- 素材摘要：`wiki/sources/{日期}-{短标题}.md`
- 对比分析：`wiki/comparisons/{主题}.md`
- 综合分析：`wiki/synthesis/{主题}-deep-dive.md`

## 交叉引用规范

- 页面间使用 `[[页面名]]`
- 素材引用可使用 `[来源: 标题](../sources/xxx.md)`

## 证据脚注协议（v1 核心）

核心结论推荐格式：

```markdown
结论文本[^e1]
```

脚注格式：

```markdown
[^e1]: source=raw/pdfs/xxx.md ; para=12 ; quote="原文证据摘录"
```

规则：

1. 核心结论必须带脚注。
2. 脚注必须包含 `source`、`para`、`quote` 三要素。
3. 证据不足时允许写结论，但必须标注 `⚠待证实`。
4. `⚠待证实` 必须汇总到 `wiki/_qa/lint-backlog.md`。

## 页面格式规范

建议 frontmatter：

```markdown
---
tags: [标签]
created: YYYY-MM-DD
updated: YYYY-MM-DD
sources: []
---
```

## ingest 规则（摘要）

- 输入：URL / 本地文件 / 粘贴文本
- 产出：`wiki/sources/*.md`
- 必做：更新 `index.md` 与 `log.md`
- 必做：执行 lint 并维护 backlog

## lint 规则（摘要）

检查：

1. 脚注引用是否有定义
2. 脚注定义是否包含三要素
3. 是否存在 `⚠待证实`
4. index 与文件是否一致
5. 图谱页面是否可更新
