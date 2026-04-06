#!/usr/bin/env python3
"""Compile one raw source file into a wiki source summary page with evidence footnotes."""

from __future__ import annotations

import argparse
import datetime as dt
import pathlib
import re


def slugify(text: str) -> str:
    text = text.strip().lower()
    text = re.sub(r"\s+", "-", text)
    text = re.sub(r"[^\w\-\u4e00-\u9fff]", "", text)
    text = re.sub(r"-+", "-", text)
    return text[:80].strip("-") or "source"


def first_sentence(paragraph: str) -> str:
    normalized = " ".join(paragraph.split())
    if not normalized:
        return ""
    split = re.split(r"(?<=[。！？.!?])\s+", normalized, maxsplit=1)
    sentence = split[0]
    return sentence[:140]


def split_paragraphs(text: str) -> list[str]:
    parts = [p.strip() for p in re.split(r"\n\s*\n", text) if p.strip()]
    return parts


def ensure_file(path: pathlib.Path, initial_content: str) -> None:
    if not path.exists():
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text(initial_content, encoding="utf-8")


def update_index(index_path: pathlib.Path, page_name: str, page_title: str) -> None:
    ensure_file(
        index_path,
        "# 知识库索引\n\n## 素材摘要\n\n（暂无）\n",
    )
    content = index_path.read_text(encoding="utf-8")
    entry = f"- [[{page_name}|{page_title}]]"
    if entry in content:
        return

    if "## 素材摘要" not in content:
        content += "\n\n## 素材摘要\n\n"

    if "（暂无）" in content:
        content = content.replace("（暂无）", entry, 1)
    else:
        marker = "## 素材摘要"
        idx = content.find(marker)
        if idx == -1:
            content += f"\n{entry}\n"
        else:
            next_section = content.find("\n## ", idx + len(marker))
            if next_section == -1:
                section = content[idx:]
                content = content[:idx] + section.rstrip() + f"\n{entry}\n"
            else:
                section = content[idx:next_section]
                section = section.rstrip() + f"\n{entry}\n\n"
                content = content[:idx] + section + content[next_section:]

    index_path.write_text(content, encoding="utf-8")


def append_log(log_path: pathlib.Path, source_title: str, output_rel: str, pending_count: int) -> None:
    ensure_file(log_path, "# 操作日志\n\n")
    date_str = dt.date.today().isoformat()
    block = (
        f"\n## {date_str} — ingest\n\n"
        f"- **素材**：{source_title}\n"
        f"- **输出**：{output_rel}\n"
        f"- **待证实**：{pending_count}\n"
    )
    with log_path.open("a", encoding="utf-8") as f:
        f.write(block)


def infer_source_type(raw_path: pathlib.Path) -> str:
    parent = raw_path.parent.name.lower()
    if parent in {"articles", "tweets", "wechat", "xiaohongshu", "zhihu", "pdfs", "notes"}:
        return parent[:-1] if parent.endswith("s") else parent

    suffix = raw_path.suffix.lower()
    if suffix == ".pdf":
        return "pdf"
    if suffix in {".md", ".txt", ".rst"}:
        return "note"
    if suffix in {".html", ".htm"}:
        return "article"
    return "note"


def build_output(raw_path: pathlib.Path, paragraphs: list[str], title: str, source_type: str) -> tuple[str, int]:
    insights: list[str] = []
    footnotes: list[str] = []
    pending_count = 0

    for idx, paragraph in enumerate(paragraphs[:3], start=1):
        sentence = first_sentence(paragraph)
        if not sentence:
            continue
        if len(paragraph) < 40:
            pending_count += 1
            insights.append(f"{idx}. ⚠待证实：{sentence}")
            continue
        insights.append(f"{idx}. {sentence}[^e{idx}]")
        quote = " ".join(paragraph.split())[:180].replace('"', "'")
        footnotes.append(
            f"[^e{idx}]: source={raw_path.as_posix()} ; para={idx} ; quote=\"{quote}\""
        )

    if not insights:
        pending_count += 1
        insights.append("1. ⚠待证实：素材内容过短，暂无法提炼稳定结论。")

    if not footnotes:
        footnotes.append(
            f"[^e1]: source={raw_path.as_posix()} ; para=1 ; quote=\"原始内容不足，待补充证据\""
        )

    today = dt.date.today().isoformat()
    body = f"""---
tags: [素材摘要]
created: {today}
updated: {today}
source_type: {source_type}
source_path: {raw_path.as_posix()}
---

# {title}

> 自动编译的素材摘要（段落级证据脚注）

## 基本信息

- **来源类型**：{source_type}
- **原文位置**：{raw_path.as_posix()}
- **消化日期**：{today}

## 核心结论（证据脚注）

{chr(10).join(insights)}

## 关键概念

- [[待补充概念]]

## 与其他素材的关联

- （待补充）

## 证据脚注

{chr(10).join(footnotes)}

## 相关页面

- [[overview]]
"""
    return body, pending_count


def main() -> int:
    parser = argparse.ArgumentParser(description="Compile one raw file into wiki source summary")
    parser.add_argument("--wiki-root", required=True, help="Wiki root directory")
    parser.add_argument("--input", required=True, help="Input raw file path")
    args = parser.parse_args()

    wiki_root = pathlib.Path(args.wiki_root).expanduser().resolve()
    raw_path = pathlib.Path(args.input).expanduser().resolve()

    if not raw_path.exists() or not raw_path.is_file():
        raise SystemExit(f"Input file not found: {raw_path}")

    text = raw_path.read_text(encoding="utf-8", errors="ignore")
    paragraphs = split_paragraphs(text)

    title = raw_path.stem
    date_str = dt.date.today().isoformat()
    slug = slugify(title)
    output_name = f"{date_str}-{slug}.md"
    output_path = wiki_root / "wiki" / "sources" / output_name
    output_path.parent.mkdir(parents=True, exist_ok=True)

    source_type = infer_source_type(raw_path)
    output_body, pending_count = build_output(raw_path, paragraphs, title, source_type)
    output_path.write_text(output_body, encoding="utf-8")

    page_name = output_name[:-3]
    update_index(wiki_root / "index.md", page_name, title)
    append_log(
        wiki_root / "log.md",
        title,
        output_path.relative_to(wiki_root).as_posix(),
        pending_count,
    )

    print(f"Compiled: {output_path}")
    print(f"Pending evidence: {pending_count}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
