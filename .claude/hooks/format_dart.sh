#!/usr/bin/env bash
# A PostToolUse hook: Claude Code hands the event to stdin as JSON.

path=$(sed -n 's/.*"file_path"[[:space:]]*:[[:space:]]*"\(\([^"\\]\|\\.\)*\)".*/\1/p' | head -n 1 | sed 's/\\\\/\\/g')

case "$path" in
  *.dart) dart format "$path" >/dev/null 2>&1 ;;
esac
exit 0
