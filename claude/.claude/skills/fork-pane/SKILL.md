---
name: fork-pane
description: Fork this conversation into a new Rex pane
allowed-tools: Bash(rex split:*)
---
!`rex split -b "$REX_BLOCK" -c "$PWD" -- claude --resume "$CLAUDE_CODE_SESSION_ID" --fork-session`

Reply with just "Forked into a new pane."
