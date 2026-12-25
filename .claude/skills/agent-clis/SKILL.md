---
name: agent-clis
description: Select and run Glitch agents in Claude Code, Codex, Antigravity or Cursor from either coordinator. Use before dispatch, when changing a role, and when recovering a stalled run.
---

# Running a role from either CLI

## Which tool

Read `AGENTS.local.md` for available tools, priorities and hard spending limits. The `task` skill section 2a
chooses the level of expertise. Respect the AGENTS.md effort ceiling on every launch, including fallback
and resume. Check for environment overrides and inherited effort before dispatch. If the requested
combination cannot be selected, pick an available equivalent within the ceiling and report the change.
Record the effective model, effort and outcome in `usage`. Keep work involving devices and keys local.

Use a fresh reviewer from the other family when available. Pair Sonnet with Sol, Opus with Astra,
and Haiku with Luna or stronger. For two reviews use different models where possible. When one tool
runs out of included usage, preserve the work and use an allowed alternative. If only one model remains,
review from a fresh context without earlier verdicts and report the limitation. No paid overages or
probes outside the contributor's permissions. A policy refusal is a boundary, never a reason to retry
the same operation in another tool.

## Shared roles

Each `.claude/agents/<role>.md` supplies one common prompt, Claude frontmatter and a Codex model/effort
comment. Use one line per frontmatter field. Run `python .claude/skills/agent-clis/sync_roles.py` after
editing roles and commit the corresponding `.codex/agents/*.toml` wrappers. Remove a retired wrapper
explicitly. Run with `--check` to verify parity. Keep personal alternatives in `AGENTS.local.md`.
Use the mobile checkout's role file even when the worktree belongs to another repository.

Native dispatch uses the named role with a fresh brief. A Codex role file pins both fields and overrides
spawn parameters. For a different level, an unavailable role or a stale session registry, use a fresh
generic agent with explicit model and effort and the same role file, or the CLI below. Claude's
`CLAUDE_CODE_EFFORT_LEVEL` can override a role or invocation. Check it before dispatch. If an override
would break the ceiling, stop that launch and choose a permitted configuration. Never change global settings.

## Availability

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

Prefer a non-billable status check such as `agy usage`. When a reset is due and no status is available,
a minimal read-only check is sufficient within authorized quotas. Apply the contributor's Cursor checks
first. Check only the tool needed now. Keep observations dated and private.

## The brief

A file in the role's scratch folder, in English, holding everything: the role's file to read first (as Claude Code
would have loaded it), the worktree and branch, the card (its issue body saved as `card.md`: they have no `gh`) or plan, what to build or check, the commands it may run,
what "done" means, and the report — its length and where it goes. A tool started with a one-line prompt that says
"read the file … in full and follow it exactly" gets all of it on every platform.

A reviewer whose worktree a builder is still editing reads the code at a commit (`git show <sha>:<path>`,
`git diff <base> <sha>`), never the working files.

A builder that runs the core's tests is a heavy job for as long as they run (`task`, *One heavy job at a time*): its
brief asks for the narrow ones with `go test -p 4`, and nothing else heavy starts beside it.

## Claude Code

From the mobile checkout, use a project role or read its absolute path in the brief when running from
another worktree. For a read-only inspection from Codex or another coordinator, for example:

```sh
claude --agent explorer --model claude-haiku-5-5 --effort medium --tools Read Grep Glob \
  --permission-mode dontAsk --strict-mcp-config --output-format json -p "<one-line prompt>" \
  < /dev/null > "<private result.json>"
```

For implementation select the builder role, its model and effort and the task worktree. Grant only the
tools the role needs under normal permissions. Use the project MCP configuration only where required.
Never bypass permission checks. For a custom level verify the effective selection, or use an ordinary
fresh invocation with the role file in the brief. Keep the result for the `usage` skill.

## Codex

```sh
codex exec -C <worktree> -m <codex-model> -c 'model_reasoning_effort="<effort>"' -s workspace-write \
  -c 'sandbox_workspace_write.writable_roots=["<scratch folder>"]' \
  --json -o <report file> "<one-line prompt>" < /dev/null
```

From Claude Code or another coordinator include the role file and its tool limits in the brief.
Use `-s read-only` without extra writable roots for inspections. The examples use POSIX redirection.
In PowerShell close stdin with an empty pipeline input, pass arguments separately and write JSON with
UTF-8 encoding to private scratch. Verify the CLI result and exit status before interpreting output.

`codex exec` waits for more input on an open stdin, so a background run closes it (`< /dev/null`). A follow-up round
continues the thread: `codex exec resume <thread id> -m <codex-model> -c 'model_reasoning_effort="<effort>"'
-c sandbox_mode='"workspace-write"' …`. Without `-m` it runs on the user's default model: four second rounds of Sol
runs went to Astra on 21 Dec 2026.

Its `workspace-write` sandbox keeps git's metadata read-only, and a worktree's metadata lives in the main checkout's
`.git`. So a Codex builder does not commit: it writes a plan, `commits.md`, with a section per commit naming the paths
to add and a message file beside it, and the coordinator makes the commits. Running Codex outside its sandbox is not
done.

For defensive review of Windows kill switch filters, prefer the contributor's Claude or Gemini reviewer.
Keep the review within permitted scope and record any unverified behaviour.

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
which is restored with an `--exec` rebase before the push; a builder told to end with the line as written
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

Load `handoff` and preserve the current state and usage before transferring work. Out of credits, a limit, a refused command, the harness stopping it for low memory: its work stays in the worktree,
committed or not. Another tool's run — or the same tool once the cause is gone (`task`, *One heavy job at a time*) —
finishes it from the same brief, with a paragraph added: what the first run left (its commits, `git status`), and to
continue from there rather than start over.
