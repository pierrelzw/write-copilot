#!/usr/bin/env bash
# format-md.sh — 确定性排版格式化
#
# 用法: scripts/format-md.sh <file.md> [file2.md ...]
#
# 规则:
#   1. 中文破折号（——）左右各加一个空格
#   2. 引号与相邻 CJK 字符之间加空格（仅在引号外侧）
#
# 设计:
#   - 跳过 fenced code blocks（``` 和 ~~~）
#   - 跳过 inline code（`...`）
#   - 幂等：已有空格时不重复添加

set -euo pipefail

if [[ $# -eq 0 ]]; then
    echo "Usage: $0 <file.md> [file2.md ...]" >&2
    exit 1
fi

for file in "$@"; do

if [[ ! -f "$file" ]]; then
    echo "Error: file not found: $file" >&2
    continue
fi

# Use Python for reliable Unicode-aware processing
python3 -c '
import sys
import re
import unicodedata

file = sys.argv[1]

with open(file, "r", encoding="utf-8") as f:
    content = f.read()

def is_cjk(ch):
    """Check if a character is CJK."""
    cp = ord(ch)
    return (0x4e00 <= cp <= 0x9fff or 0x3400 <= cp <= 0x4dbf
            or 0xf900 <= cp <= 0xfaff)

def format_quotes(text):
    """Add spaces outside quote pairs, between quotes and adjacent CJK chars.

    Handles both straight quotes (") and curly quotes (\u201c \u201d).
    For straight quotes, uses a toggle to track open/close state.
    """
    # Step 1: Handle curly quotes (unambiguous)
    # \u201c (opening) — add space before if preceded by CJK
    # \u201d (closing) — add space after if followed by CJK
    result = list(text)
    inserts = []  # (position, char_to_insert)

    i = 0
    while i < len(result):
        ch = result[i]
        if ch == "\u201c":  # opening curly quote
            if i > 0 and is_cjk(result[i - 1]):
                inserts.append((i, " "))
        elif ch == "\u201d":  # closing curly quote
            if i + 1 < len(result) and is_cjk(result[i + 1]):
                inserts.append((i + 1, " "))
        i += 1

    # Apply inserts in reverse to preserve positions
    for pos, char in reversed(inserts):
        result.insert(pos, char)

    text = "".join(result)

    # Step 2: Handle straight quotes (") with state tracking
    result = list(text)
    inserts = []
    in_straight_quote = False

    i = 0
    while i < len(result):
        if result[i] == "\"":
            if not in_straight_quote:
                # Opening quote — add space before if preceded by CJK
                if i > 0 and is_cjk(result[i - 1]):
                    inserts.append((i, " "))
                in_straight_quote = True
            else:
                # Closing quote — add space after if followed by CJK
                if i + 1 < len(result) and is_cjk(result[i + 1]):
                    inserts.append((i + 1, " "))
                in_straight_quote = False
        i += 1

    for pos, char in reversed(inserts):
        result.insert(pos, char)

    return "".join(result)

lines = content.split("\n")
result = []
in_code_block = False

for line in lines:
    # Toggle fenced code block state
    stripped = line.lstrip()
    if stripped.startswith("```") or stripped.startswith("~~~"):
        in_code_block = not in_code_block
        result.append(line)
        continue

    if in_code_block:
        result.append(line)
        continue

    # Process line while preserving inline code spans
    # Split by inline code: parts[even] = normal text, parts[odd] = code spans
    parts = re.split(r"(`[^`]+`)", line)
    processed_parts = []

    for i, part in enumerate(parts):
        if i % 2 == 1:
            # Inline code — skip
            processed_parts.append(part)
            continue

        # Rule 1: em dash spacing
        # Add space before —— if preceded by non-space
        part = re.sub(r"(?<=\S)——", r" ——", part)
        # Add space after —— if followed by non-space
        part = re.sub(r"——(?=\S)", r"—— ", part)

        # Rule 2: quote spacing (outside quotes only)
        part = format_quotes(part)

        processed_parts.append(part)

    result.append("".join(processed_parts))

output = "\n".join(result)

# Only write if changed
if output != content:
    with open(file, "w", encoding="utf-8") as f:
        f.write(output)
    print(f"Formatted: {file}")
else:
    print(f"No changes: {file}")
' "$file"

done
