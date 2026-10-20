#!/usr/bin/env bash
# A PreToolUse hook: Claude Code hands the event to stdin as JSON, and exit 2 refuses the edit.

path=$(sed -n 's/.*"file_path"[[:space:]]*:[[:space:]]*"\(\([^"\\]\|\\.\)*\)".*/\1/p' | head -n 1 | sed 's/\\\\/\\/g')
name=${path##*[/\\]}

case "$name" in
  .env*|local.properties|obfuscated_secrets.dart)
    echo "BLOCKED: $name holds secrets or credentials; it is never edited by an agent." >&2
    exit 2
    ;;
esac
exit 0
