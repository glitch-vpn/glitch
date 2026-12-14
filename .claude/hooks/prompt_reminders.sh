#!/usr/bin/env bash
# A UserPromptSubmit hook: adds two standing reminders to the context of every
# prompt, since a long session drifts from both (AGENTS.md, «Which language» and
# «Weigh what the person decides»; skipped and pointed out, 2026-12-07 and 2026-12-08).

cat >/dev/null
cat <<'EOF'
{"hookSpecificOutput":{"hookEventName":"UserPromptSubmit","additionalContext":"Reminders (AGENTS.md): 1. Answer in the language the person's message is written in, every message to them, however long the English tool output before it. 2. If the message decides, proposes, corrects or answers something, weigh it before recording or launching anything: say whether they are right and why, against what clients of this kind do, the better way where there is one, and what it changes in what gets built; a decision recorded on a card (an issue) carries a Weighed: line."}}
EOF
exit 0
