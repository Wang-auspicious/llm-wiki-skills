#!/usr/bin/env python3
"""Build wiki knowledge graph markdown with Mermaid from [[links]]."""

from __future__ import annotations

import argparse
import collections
import hashlib
import pathlib
import re


LINK_PATTERN = re.compile(r"\[\[([^\]|]+)(?:\|[^\]]+)?\]\]")


def file_stem(path: pathlib.Path) -> str:
    return path.stem


def clean_node(name: str) -> str:
    text = name.strip()
    if len(text) > 18:
        text = text[:18] + "…"
    return text.replace('"', "'")


def node_id(name: str) -> str:
    digest = hashlib.sha1(name.encode("utf-8")).hexdigest()[:10]
    return f"n_{digest}"


def main() -> int:
    parser = argparse.ArgumentParser(description="Build wiki knowledge graph")
    parser.add_argument("--wiki-root", required=True, help="Wiki root path")
    args = parser.parse_args()

    wiki_root = pathlib.Path(args.wiki_root).expanduser().resolve()
    wiki_dir = wiki_root / "wiki"
    output_path = wiki_dir / "knowledge-graph.md"

    if not wiki_dir.exists():
        raise SystemExit(f"wiki directory not found: {wiki_dir}")

    edges: set[tuple[str, str]] = set()
    degree = collections.Counter()

    files = [p for p in wiki_dir.rglob("*.md") if p.name != "knowledge-graph.md"]
    for path in files:
      source = file_stem(path)
      text = path.read_text(encoding="utf-8", errors="ignore")
      for target in LINK_PATTERN.findall(text):
          target = target.strip()
          if not target:
              continue
          edge = (source, target)
          edges.add(edge)

    for a, b in edges:
        degree[a] += 1
        degree[b] += 1

    top_nodes = set([name for name, _ in degree.most_common(30)]) if edges else set()
    if top_nodes:
        filtered_edges = [e for e in edges if e[0] in top_nodes and e[1] in top_nodes]
    else:
        filtered_edges = []

    high_degree_nodes = [name for name, _ in degree.most_common(10)]
    high_degree_set = set(high_degree_nodes)

    lines = [
        "# 知识图谱",
        "",
        f"> 自动生成 | 节点 {len(top_nodes) if top_nodes else len(degree)} | 关系 {len(filtered_edges) if filtered_edges else len(edges)}",
        "",
        "```mermaid",
        "graph LR",
    ]

    render_edges = filtered_edges if filtered_edges else sorted(edges)
    node_labels: dict[str, str] = {}

    for source, target in sorted(render_edges):
        source_label = clean_node(source)
        target_label = clean_node(target)
        source_id = node_id(source)
        target_id = node_id(target)
        node_labels[source_id] = source_label
        node_labels[target_id] = target_label
        lines.append(f'  {source_id}["{source_label}"] --> {target_id}["{target_label}"]')

    for name in sorted(high_degree_set):
        nid = node_id(name)
        if nid in node_labels:
            lines.append(f'  class {nid} highNode;')

    lines.append("  classDef highNode fill:#ffe8a3,stroke:#f59f00,stroke-width:2px;")

    lines.append("```")
    lines.append("")

    isolated = sorted({file_stem(f) for f in files} - {n for e in edges for n in e})
    lines.append("## 孤立页面")
    lines.append("")
    if isolated:
        for name in isolated:
            lines.append(f"- [[{name}]]")
    else:
        lines.append("（暂无）")

    output_path.write_text("\n".join(lines) + "\n", encoding="utf-8")
    print(f"Graph written: {output_path}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
