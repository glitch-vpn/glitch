# B-0564: The last server in the TV's list sits under the bottom fade when focused

Domain: app-ui, design
Kind: defect
Weight: cosmetic
Found: 2026-11-24, the person, testing on the Mi TV Stick and the phone
Related: B-0469, B-0473

## What happens

With the focus on the very last server of the TV's list, the row stays at the bottom edge and is covered by the list's bottom fade.

## What should happen

A focused row is never under the fade: the list scrolls it clear or the fade gives way at the end. Decided with the design, with B-0565.

## How to see it

The stick: Home › a long subscription › arrow down to its last server.

## Design drawn, waiting on the person, 2026-11-24

Branch `worktree-agent-a50484c62157b0f40` (worktree under `.claude/worktrees/`), unmerged, commits
636703b0, d04a7169, 50e16405 on oss 3d0e970e (designer, Opus, about 397k tokens, 99 calls, 20 minutes).
TV73: without the focus the rows keep only the ★ slot and every ping stands at the list's right edge;
TV74: back in the list, every row opens its ping-button slot at once, pings unmoved; TV75: the bottom
fade goes when the last row is in view, so a focused last row stands whole. K33 holds the rule and the
rejected options. Asked as question 16 on the person's question page; merge after the answer, then the
code (`tv_server_list.dart`: buttons before the ping, the ping-button slot only while the list holds the
D-pad, Auto without a trailing slot, row padding 12; `TvMoreBelow` only short of the end).

## Approved, 2026-11-24 (the person)

TV73, TV74 and TV75 approved and merged (2b67f1d0..4b07ec7f). The code waits until after the pause.

## Done

`fa2e2063`, `a98f3abd`, with the tests in `test/features/home/tv/tv_server_list_edges_test.dart` and the goldens TV73, TV74 and TV75 (`test/golden/tv_home_golden_test.dart`) beside the redrawn Home goldens. The fade is `TvMoreBelow(scroll:)`, out over 150 ms at the end; a focused row above the end keeps the fade's height over the area's foot, and the last row stands on the foot.
