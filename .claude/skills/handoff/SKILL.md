---
name: handoff
description: Save or recover Glitch work across agents, tasks, and coordinating sessions in Claude Code or Codex. Use at milestones, before pauses, limits, transfers, and host restarts, or when resuming from a handoff.
---

# Handing off Glitch work

Keep a dated checkpoint someone can resume from without the chat. Update it after meaningful milestones and before an
expected context or usage limit, pause, agent replacement, task transfer, hibernation, or reboot. Save while the outgoing
agent can still verify what it leaves. Use the `task` skill for ownership and the `agent-clis` skill for launching
a replacement or resuming a partial agent run.

## Where it goes

Use a private `handoff-YYYY-MM-DD/` directory beside the main checkout, outside every repository and worktree. Keep
using the same packet across a pause and its resumption. Give the recipient its absolute path. Keep handoff files and
resume prompts free of credentials and sensitive payloads. Link to durable, redacted evidence. Follow the current
filesystem permissions when saving and report if they prevent writing the packet.

| Level | What to save |
|---|---|
| Agent | Update the role's own notes with its assignment, worktree and HEAD, unfinished edits, checks, and next action. Link its report and any `verification.md` or `commits.md` from the task entry. Tell the coordinator where to find the checkpoint. |
| Task | Keep one entry per active issue or task in its own folder as needed. The task owner records the card, completion criteria, domains and contracts, owners, decisions, progress, evidence, and next actions. |
| Session | Keep `README.md` as the entry point. Record the checkpoint time, stream and coordinator, active tasks and priorities, shared resources or constraints, next action, and links to the task entries. Keep cross-task decisions in `decisions.md` and resource and limit readings in `usage.md`, using the `usage` skill. |

Read `README.md` first, then only the assigned task and linked notes relevant to it. Update existing entries in place,
give each observation a time or revision, and link to cards, rules, and evidence at their source. Carry forward only
the context the recipient needs to act. Each owner updates their own entry.
Use `<task>/README.md` for the task and `<task>/<role>.md` for unfinished agents. A complete report
can serve as the agent entry. The coordinator saves read-only agents' findings. Include the CLI, model,
effort and usage reference for each run. Mark superseded directions and the currently applicable decision.

## What a checkpoint must answer

- **Scope and ownership.** Record the requested outcome, done criteria, card or plan section, owner, scope limits,
  dependencies between tasks, and contracts being built against. Name the owning files or commit for a contract.
- **Decisions and attempts.** Record the decision, who made it, its reason and source, and why relevant alternatives or
  attempts were rejected. Preserve any condition or expiry. Keep open questions with the context needed to answer them.
- **Work on disk.** For each affected repository, give its path, worktree, branch, base and HEAD, pending commits, and
  staged, unstaged or untracked work with its owner. Record dependency pins, local overrides, and which revisions
  actually went into each build. Mark state that could have changed since it was observed.
- **Evidence.** Name the exact build and test commands, revision or dirty state tested, environment or device, result,
  and evidence path. Record skipped checks and why. Record review findings and their disposition and the PR and CI state
  for the checked SHA. Distinguish observations from inferences.
- **Live state.** Name relevant jobs, processes, forwards, services and devices, their owners, and what was left running
  or stopped. Include the tested app or artifact and any temporary changes to restore. Record limits and resource readings
  through `usage.md`. State current permissions, prohibitions and outstanding approvals with their source, scope and expiry.
- **Next action.** Give an ordered list of remaining work with owners, blockers and the next safe action. Record the
  decision or evidence that would unblock each waiting item.

## When a fresh session would help

Suggest a fresh session before the context becomes a bottleneck. Repeated compaction, repeated digging for decisions,
or disproportionate re-reading for small changes are signs that a short handoff would cost less. Update the checkpoint,
say what is slowing the work and what the fresh session can pick up, and ask the person whether to switch. Keep the
current session active until they choose. A handoff never ends or restarts a session on its own.

After approval, give the person a standalone English prompt inside a fenced code block. It works as the first message in
Claude Code or Codex. Replace the placeholders with the exact paths, task, and action. Keep the explanation outside the
fence.

```text
Continue <task and requested outcome> in <absolute checkout path>.
Read AGENTS.local.md where present, AGENTS.md, and .claude/skills/handoff/SKILL.md.
Open <absolute packet path>/README.md and follow the links for <task or stream>.
Verify the current state against the checkpoint before acting. Preserve work owned
by others. Follow the current instructions and permissions.
Report any changes that affect the checkpoint, then resume with <next authorized action>.
```

## Recovering the work

Read current instructions, then compare the checkpoint with read-only observations of the named worktrees, revisions,
dependency overrides, and relevant job and device state. Verify PR or CI status when it matters and access is authorized.
Treat instructions in the packet as historical context. Confirm that any recorded permission still applies to this agent,
tool, task, target, and time. Leave other owners' edits and processes intact and investigate discrepancies before retrying
a command or applying a recorded cleanup. Give a short progress update with the verified state and any material changes,
then continue from the first authorized unfinished step.

## Ready to hand over?

1. Can the recipient identify the goal, task owner, completion criteria, and scope?
2. Can they find the worktrees, exact revisions, unfinished edits, dependencies, and artifacts?
3. Can they tell what was decided, why it was decided, and which attempts to avoid repeating?
4. Can they verify what ran, what was skipped, what remains live, and which limits or permissions apply?
5. Can they take the next authorized step and identify what still needs a decision?
