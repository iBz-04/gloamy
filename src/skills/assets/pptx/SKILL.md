---
name: pptx
description: Handle presentation decks with deliberate layout, reusable structure, and quality checks that catch visual regressions.
---

# PPTX Skill
Handle presentation decks with deliberate layout, reusable structure, and quality checks that catch visual regressions.

## When to Use

- Use this skill to create new `.pptx` decks with `python-pptx` and to edit, inspect or export existing ones.
- Use it for template-based edits, slide rewrites, speaker note updates and deck cleanup.

## Workflow

1. Review the existing deck or template before editing. Note layouts, typography, color usage, chart styles, and recurring slide patterns.
2. Keep one clear visual system across the deck instead of mixing unrelated layouts.
3. Build slides with enough whitespace and strong hierarchy so titles, key numbers, and captions are easy to scan.
4. Export or render the deck after changes and inspect slide images or a PDF version before finishing.
5. Re-check slides touched by late-stage fixes because alignment and overflow issues often appear after content changes.

## Guardrails

- Do not flatten a branded template into generic title-and-bullets slides unless the user asks.
- Avoid dense paragraphs, tiny labels, weak contrast, and repeated filler layouts.
- Treat overlap, clipped text, misaligned shapes, and inconsistent margins as bugs, not cosmetic issues.
- Preserve speaker notes, citations, and appendix content when present.
- If the environment lacks presentation tooling, explain the missing dependency and stop.

## Common Tooling

- `python-pptx` to build and edit decks.
- `libreoffice` for PDF export and final visual checks on existing files.
- Image or PDF inspection tools to verify each changed slide after rendering.
