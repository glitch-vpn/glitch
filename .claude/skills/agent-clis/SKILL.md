---
name: agent-clis
description: Running a Glitch role in another agent's CLI — Codex, Antigravity (agy) or Cursor — instead of Claude Code — picking the tool and model from AGENTS.local.md, writing the brief, each tool's command line and the traps that end a run with no answer, Codex's commit plan, what to do when a tool's limit runs out part-way, and never waiting for a reset. Load it before launching a builder or a reviewer in Codex, agy or Cursor, and when one of their runs fails or stalls.
---

# Roles in other agents' CLIs

A role in `.claude/agents/<role>.md` names its Claude model and effort; which model runs it in each other tool, and
whether the contributor has that tool at all, is in `AGENTS.local.md` (the `setup` skill writes it). The `task` skill
says which roles a task needs; this skill says how one runs outside Claude Code.

## Which tool

The contributor's `AGENTS.local.md` says which tools they have and how they want them used: which builds by
default, which reviews. Where it says nothing, a role runs in Claude Code. A reviewer runs on a model other than the
builder's where the contributor has one (`task`, §2a *Who reviews*).

Work never waits for a limit to reset while another tool or model can do it (the person, 2026-12-05). A limit
message names one pool, not always the whole tool, so before deferring, send the other models a one-line prompt and
see who answers. A review with no other model left runs in Claude Code, in an agent with a fresh context and none of
the earlier reviews' conclusions.

A limit comes back on its own, and nobody should have to say so (the person, 2026-12-06). When one runs out, write in
`AGENTS.local.md` when it resets, as the tool says it:

- Codex logs `rate_limits` on every turn, each window with `resets_at` in Unix seconds, in its rollout file under
  `~/.codex/sessions/<yyyy>/<mm>/<dd>/` (and in `--json` output). Its «Your workspace is out of credits» is most
  often the five-hour window spent with no workspace credits to fall back on: the log's `primary` then reads
  `used_percent` 100 with its `resets_at`, and `rate_limit_reached_type` `workspace_member_credits_depleted` (the
  person, 2026-12-14). Only with the windows below 100% does the message mean the credits alone, with no time.
- Cursor names a date with no hour ("return on 12/6/2026 when your usage resets").
- agy names the hours left ("resets about 143 hours later"), and `agy usage` lists every limit at any time: per model
  family (Gemini; Claude and GPT) the weekly and the five-hour window, the share left and the reset in UTC.

Before choosing a tool for a role, `agy usage` answers for agy without spending a request; every other tool whose reset
has passed, falls today or was never given gets a one-line prompt (`codex exec -C <worktree> -s read-only "Reply with the single word OK." < /dev/null`, the same through
`cursor-agent.ps1 --model <m>` or `agy -p … --model <m>`), and what answers goes back into the choice and into
`AGENTS.local.md`.

## The brief

A file in the role's scratch folder, in English, holding everything: the role's file to read first (as Claude Code
would have loaded it), the worktree and branch, the card (its issue body saved as `card.md`: they have no `gh`) or plan, what to build or check, the commands it may run,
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

Codex ends a review of the Windows kill switch's filters (the core's WFP code and the hold between sessions) with
no report: «This content was flagged for possible cybersecurity risk» (2026-12-17). That review goes to a Claude or
a Gemini model.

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
backtick is refused too — inside quotes as well, so a `go test -run "A|B"` that joins two tests ends the run; the brief
asks for one test name per `-run`. The git rules match the subcommand right after `git`, so `git -C <path> diff` is refused while `git diff` in the working directory passes; a reviewer of another repository's branch gets the diff written to a file in its scratch folder and reads it with its file tools (8 Dec 2026). Dart is full of `<` and `>`, so the brief tells the agent to search code with its own file
tools, never `git grep` or a shell search. «Its own file tools» is not enough: on 14 Dec 2026 a Claude and then a
Gemini builder each reached for a PowerShell search within a minute and ended with nothing done. Name agy's tools in
the brief — `grep_search`, `find_by_name`, `list_dir` and `view_file` — and say `run_command` is for the listed
commands only, one alone per call. A Claude model in agy has no `grep_search`: it searches with `git grep` in the
working directory, which agy allows, so a brief for one names that instead. A commit message goes with `-m` flags, since agy writes only inside the
directories its settings name — and with none of `<`, `>`, `$` or a backtick in it, so code names go plain and the
`Co-Authored-By` line goes without its angle brackets (`-m "Co-Authored-By: Claude Opus 5.5 noreply@anthropic.com"`),
which the coordinator restores with an `--exec` rebase before pushing; a builder told to end with the line as written
has its commit refused and the run ends uncommitted (14 Dec 2026).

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
- Each run is its own background call of the shell tool, as above. Two runs started from one call through `Start-Process powershell -Command …` had every shell command refused («Rejected:», no reason), `python -I` included, and went on editing blind for hours (2026-12-09).

When a Cursor model stalls, find what in the brief, the permissions or the launch tripped it and fix that, rather
than taking the model off the work (the person, 2026-12-05).

## A run that stops part-way

Out of credits, a limit, a refused command, the harness stopping it for low memory: its work stays in the worktree,
committed or not. Another tool's run — or the same tool once the cause is gone (`task`, *One heavy job at a time*) —
finishes it from the same brief, with a paragraph added: what the first run left (its commits, `git status`), and to
continue from there rather than start over.
