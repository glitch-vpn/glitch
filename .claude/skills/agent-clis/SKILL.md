---
name: agent-clis
description: Running a Glitch VPN role in another agent's CLI — Codex, Antigravity (agy) or Cursor — instead of Claude Code — which tool and model to pick, writing the brief, each tool's command line and the traps that end a run with no answer, Codex's commit plan, what to do when a tool's limit runs out part-way, and never waiting for a reset. Load it before launching a builder or a reviewer in Codex, agy or Cursor, and when one of their runs fails or stalls.
---

# Roles in other agents' CLIs

A role in `.claude/agents/<role>.md` names its Claude model (`model`, `effort`) and its model in each other tool
(`codex-model`, `agy-model`, `cursor-model`). The `task` skill says which roles a task needs; this skill says how one
runs outside Claude Code. Paths, permissions and quotas of this machine's tools are in `CLAUDE.local.md`.

## Which tool

Builders run in Codex, Antigravity or Cursor by default, so Claude's limits go to coordinating, the designer, the
copywriter and QA that needs Marionette's MCP (the person, 2026-12-04). A reviewer runs where its model is: it must
differ from the builder's (`task`, §2a *Who reviews*), so a branch built in GPT and Gemini is read by Claude and Grok.

Every run stays on this machine: no remote or cloud agents (the person, 2026-12-04).

Work never waits for a limit to reset while another tool or model can do it (the person, 2026-12-05). A limit
message names one pool, not the whole tool — Cursor keeps Grok apart from the third-party models — so before
deferring, send the other models a one-line prompt and see who answers. A review with no other model left runs in
Claude Code, in an agent with a fresh context and none of the earlier reviews' conclusions.

## The brief

A file in the role's scratch folder, in English, holding everything: the role's file to read first (as Claude Code
would have loaded it), the worktree and branch, the card or plan, what to build or check, the commands it may run,
what "done" means, and the report — its length and where it goes. A tool started with a one-line prompt that says
"read the file … in full and follow it exactly" gets all of it on every platform.

A reviewer whose worktree a builder is still editing reads the code at a commit (`git show <sha>:<path>`,
`git diff <base> <sha>`), never the working files.

A builder that runs the core's gate is a heavy job for as long as it runs (`task`, *One heavy job at a time*): its
brief asks for `go test -p 4`, and nothing else heavy starts beside it.

## Codex

```sh
codex exec -C <worktree> -m <codex-model> -s workspace-write \
  -c 'sandbox_workspace_write.network_access=true' \
  -c 'sandbox_workspace_write.writable_roots=["<scratch folder>"]' \
  --json -o <report file> "<one-line prompt>" < /dev/null
```

`codex exec` waits for more input on an open stdin, so a background run closes it (`< /dev/null`). A follow-up round
continues the thread: `codex exec resume <thread id> -c sandbox_mode='"workspace-write"' …`.

Its `workspace-write` sandbox keeps git's metadata read-only, and a worktree's metadata lives in the main checkout's
`.git`. So a Codex builder does not commit: it writes a plan, `commits.md`, with a section per commit naming the paths
to add and a message file beside it, and the coordinator makes the commits. Running Codex outside its sandbox is not
done.

## Antigravity (agy)

```sh
agy -p "$(cat <brief file>)" --model <agy-model> --mode accept-edits --print-timeout 0 \
  --output-format stream-json < /dev/null > <events file>
```

Run it with the worktree as the working directory; the report is the `result` event's `response`. A follow-up
round continues with `--conversation <id>` from the `init` event; a builder whose context has grown large gets a
fresh run with the findings instead (`task`, §2a).

Headless agy refuses any command its user settings do not allow, and a refusal ends the run with no answer.
`--settings` replaces those settings instead of adding to them, so leave it out. The brief lists the commands the role
may run, one per call: a compound command (`;`, `&&`, a pipe) matches no rule, and a command holding `<`, `>`, `$` or a
backtick is refused too. Dart is full of `<` and `>`, so the brief tells the agent to search code with its own file
tools, never `git grep` or a shell search. A commit message goes with `-m` flags, since agy writes only inside the
directories its settings name.

## Cursor

```powershell
Remove-Item Env:MSYSTEM, Env:SHELL -ErrorAction SilentlyContinue
Set-Location <worktree>
& "$env:LOCALAPPDATA\cursor-agent\cursor-agent.ps1" -p "Read the file <brief> in full and follow it exactly: it is your whole brief." `
  --trust --model <cursor-model> --output-format text *> <report file>
```

`--trust` trusts the folder; never `-f` or `--yolo`, which allow every command. On Windows:

- `cursor-agent.cmd` is a cmd wrapper, and cmd cuts an argument at its first line break: a brief passed inline
  reaches the agent as its first line only, and the agent improvises the rest. Hence the brief file.
- Start it from PowerShell with `MSYSTEM` and `SHELL` unset. It runs Claude Code's hooks from
  `.claude/settings.json`, and the hook shell follows `MSYSTEM`: from Git Bash the hooks run through bash with a
  PowerShell preamble, fail, and every file write by Cursor's own tool is refused, so a builder stalls writing
  through the shell.
- When the CLI updates itself during a run, the `.cmd` shim breaks for later runs; `cursor-agent.ps1` skips it.

When a Cursor model stalls, find what in the brief, the permissions or the launch tripped it and fix that, rather
than taking the model off the work (the person, 2026-12-05).

## A run that stops part-way

Out of credits, a limit, a refused command, the harness stopping it for low memory: its work stays in the worktree,
committed or not. Another tool's run — or the same tool once the cause is gone (`task`, *One heavy job at a time*) —
finishes it from the same brief, with a paragraph added: what the first run left (its commits, `git status`), and to
continue from there rather than start over.
