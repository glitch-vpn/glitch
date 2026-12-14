---
name: backlog
description: How Glitch's backlog is kept — filing a defect, idea, debt or decision that is not done now, checking for a duplicate or a related issue first, keeping a security defect in a private card, taking an issue into work and closing it. Load it when an agent reports a defect it did not fix, when the person asks for something to be noted for later, or when a task is picked from the backlog.
---

# The backlog

The backlog is the public GitHub project «Backlog» (https://github.com/orgs/glitch-vpn/projects/2), a board
over the issues of `glitch-vpn/glitch`. Every card is an issue, so a pull request closes its card at the merge and
no pull request edits a file another one edits (a board kept in one file made every pull request conflict with the
others and the merge queue take them one at a time). Only the coordinating session files or moves a card: agents
list what they found in their reports.

## The board

The columns are the values of the project's Status field. In progress: has a card and agents. Next: understood well
enough to be a card, in the order they will be taken. Later: filed, not yet looked at or not yet ordered; a decision
waiting on the person sits here, saying so. Done: closed.

Two more fields. Weight: blocks a release, gets in the way, costs a little, cosmetic. Stream: home, core or tv, the
coordinating session that works the card (`task`, §12).

## A card

An issue of `glitch-vpn/glitch`. Its labels are its domains (`app-ui`, `vpn`, `platform`, `data`, `release`,
`design`, `copy`, `repo`, one or more of the `docs/map` domains) and its kind (`defect`, `idea`, `debt`,
`decision`). The title is one line in the product's words. A card is known by its issue number, `#142`; a card
moved from the old files keeps `B-NNNN:` at the start of its title, so an old reference finds it. A milestone's
cards are its sub-issues. The body:

```
Found: <date>, <by whom or which task>, <commit or file:line>
Related: <#N, …, or none>

## What happens
## What should happen
## How to see it
<steps, commands, sizes, the machine it was seen on>

## Evidence
<log lines, output, paths — never a live credential, a config link or a subscription address>

## Notes
<what is suspected, what was ruled out>
```

A decision of the person's goes into the body as a section of its own, `## Decision, <date> (<question id>)`: what
they decided, in English, then a `Weighed:` line — right or not and why, against what is usually done, and what it
changes in the build (AGENTS.md, *Weigh what the person decides*). A decision section without it is not finished.

## Filing

1. Search first, for the key words of the defect, the identifiers and paths it involves, and its domain, closed
   cards included: `gh issue list -R glitch-vpn/glitch --state all --search "<words>"`. The cards closed before
   the move are files in `backlog/`, an archive: `grep -il` them too, and never edit them.
2. **The same defect** already filed: add what is new to its Evidence with the date, and nothing else. Do not file
   a second card.
3. **A related one** (same cause suspected, same code, one blocks the other): file the new card and put each in the
   other's `Related:`.
4. Otherwise `gh issue create -R glitch-vpn/glitch` with its labels and everything the reporting agent gave — the
   agent that takes it later has only this issue — then `gh project item-add 2 --owner glitch-vpn --url <issue url>`
   and set Weight and Stream. Its Status is Later, unless it is taken now.

## Taking a card into work

Status In progress, and the coordinator adds the `## Card` section to the issue's body (`task`, §1). Agents of other
tools have no `gh`: the coordinator saves the issue's body as `card.md` in each agent's scratch folder and the brief
points there. Claude Code agents may read it with `gh issue view <number>`.

## Closing

The pull request's description says `Closes #<number>`; at the merge the issue closes and the project moves it to
Done, so `main` never holds merged work under an open card. At the merge the coordinator adds the card's `## Done`
(naming the pull request, since a rebase merge gives the commits new hashes) and `## Cost` as a comment on the issue.
No commit touches the board.

## A security defect is private until fixed

The repository is public. A card about a way traffic leaves outside the tunnel, a leak of key material or a bypass
of an address rule is a local file in `backlog/private/`, which git ignores, numbered on in the `B-NNNN` series (one
more than the highest in `backlog/` and `backlog/private/`), with the sections above. The project holds a draft item
titled `B-NNNN private`, with no text, in the card's column. When the fix is merged, the card becomes a closed issue.

A card the person asks to keep private — their business plans, for one — is kept there the same way and stays there.
