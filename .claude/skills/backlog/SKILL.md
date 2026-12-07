---
name: backlog
description: How Glitch VPN's backlog is kept — filing a defect, idea, debt or decision that is not done now, checking for a duplicate or a related item first, keeping a security defect in a private card, taking an item into work and closing it. Load it when an agent reports a defect it did not fix, when the person asks for something to be noted for later, or when a task is picked from the backlog.
---

# The backlog

`BACKLOG.md` at the repository root is only the board. Each item is a file of its own in `backlog/`,
so whoever takes one reads that file and nothing else. Only the coordinating session writes either:
agents list what they found in their reports, and the coordinator files it — two agents never edit the
board at once.

## The board

```
# Backlog

## In progress
- [B-0012](backlog/B-0012-short-slug.md) `vpn` One line in the product's words
- B-0013 private

## Next
## Later
## Done
```

In progress: has a card and agents. Next: understood well enough to be a card, in the order they will
be taken. Later: filed, not yet looked at or not yet ordered — a decision waiting on the person sits
here, saying so. Done: the last twenty, newest first; older lines leave the board, their files stay.

## An item

`backlog/B-NNNN-<slug>.md`, the number one more than the highest there is, public and private alike:

```
# B-NNNN: <title>

Domain: <one or more of the docs/map domains, or repo>
Kind: defect | idea | debt | decision
Weight: blocks a release | gets in the way | cosmetic
Found: <date>, <by whom or which task>, <commit or file:line>
Related: <B-NNNN, …, or none>

## What happens
## What should happen
## How to see it
<steps, commands, sizes, the machine it was seen on>

## Evidence
<log lines, output, paths — never a live credential, a config link or a subscription address>

## Notes
<what is suspected, what was ruled out>
```

When it is taken into work the coordinator adds the `## Card` (the `task` skill) and, when done,
`## Done` with the commits and `## Cost`.

A decision of the person's goes on the card in a section of its own, `## Decision, <date> (<question id>)`: what they
decided, in English, then a `Weighed:` line — right or not and why, against what is usually done, and what it changes
in the build (AGENTS.md, *Weigh what the person decides*). A decision section without it is not finished.

## A security defect is private until fixed

The repository is public. A card about a way traffic leaves outside the tunnel, a leak of key material
or a bypass of an address rule lives in `backlog/private/`, which git ignores, under the same
numbering. The board lists it as its id and «private» alone, with no link and no words. When the fix is
merged, the card moves into `backlog/` with its `## Done`, and the board's line gains its link and title
in Done.

A card the person asks to keep private — their business plans, for one — lives there the same way and
stays there.

## Filing

1. Search first. `grep -il` the board, `backlog/*.md` and `backlog/private/*.md` for the key words of
   the defect, the identifiers and paths it involves, and its domain.
2. **The same defect** already filed: add what is new to its Evidence with the date, and nothing else.
   Do not file a second item.
3. **A related one** (same cause suspected, same code, one blocks the other): file the new item and put
   each in the other's `Related:`.
4. Otherwise file it in Later, with everything the reporting agent gave — the agent that takes it later
   has only this file.
