#!/usr/bin/env bash
# hook-format-md.sh — PostToolUse hook wrapper
#
# Reads JSON from stdin, extracts file_path, and runs format-md.sh
# if the file is a .md file.

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"

command -v jq >/dev/null 2>&1 || exit 0

INPUT=$(cat)
FILE_PATH=$(echo "$INPUT" | jq -r '.tool_input.file_path // empty')

if [[ -z "$FILE_PATH" ]]; then
    exit 0
fi

if [[ "$FILE_PATH" == *.md && -f "$FILE_PATH" ]]; then
    "$SCRIPT_DIR/format-md.sh" "$FILE_PATH"
fi
