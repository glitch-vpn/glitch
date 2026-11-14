# B-0395: The advanced servers table jumps a provider to the top when one of its servers is picked

Domain: app-ui, design
Kind: defect
Weight: gets in the way
Found: 2026-11-13, the person, on the desktop's Advanced home
Related: B-0004, B-0119, B-0398
Milestone: B-0401 (M9)

## What happens

The Advanced home's servers table (K12) orders the provider groups by last use (B-0004, B-0119). Picking a
server in a group near the bottom stamps its provider as used, and the table re-sorts at once: the group
the user just clicked jumps to the top, under the pointer's feet. The person: «пиздецовые скачки при выборе
сервера из провайдеров снизу списка, провайдер улетает наверх. Это крайне не юзер френдли».

## What should happen

In Advanced the table keeps its groups where they are when a server is picked: no ordering by last use
there. The person decided it for Advanced only; K10's provider choice in Standard is not part of this.
The design's K12 says «groups by last use», so the change goes back to the design.

## How to see it

Desktop, Advanced mode, two or more providers with servers: pick a server in the lowest group.

## Evidence

`backlog/B-0119-advanced-servers-table.md` (Done: «groups by last use»); the `glitch-design-system` skill's
K12 line («always by last use»).

## Decision

The person, 2026-11-13: the groups stand in the order they were added. The user's own group goes to the
very top when the user adds a server to it, and a pick never moves anything.

## Done

Two commits after 68a0017d: the repository tests pin the store's order, and the table reads it. The store
already ordered groups as added (`pinned`, `sortIndex`, `id`, none of them written by a pick); the jump came
from K12's table reading `providersByLastUseProvider`, which only K10 keeps. The user's own group is the row
seeded first (id 1, not deletable), so it stands at the top from its first server on, through a restart,
with no column of its own.
