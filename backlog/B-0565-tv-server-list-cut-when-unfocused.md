# B-0565: The TV's server list looks cut on the right when the focus leaves it

Domain: app-ui, design
Kind: defect
Weight: cosmetic
Found: 2026-11-24, the person, testing on the Mi TV Stick and the phone
Related: B-0469, B-0473

## What happens

When the focus moves off the server list (to Connect, for one), the rows shrink but not fully, leaving a visible gap at the list's right edge.

## What should happen

The design proposes what the list shows when it does not hold the focus, first on the pages (the person, 2026-11-24); the code follows the frame.

## How to see it

The stick: Home, focus on a server, then left to Connect.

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

`d8828a75`, with the tests in `test/features/home/tv/tv_server_list_edges_test.dart` and the goldens TV73, TV74 and TV75 (`test/golden/tv_home_golden_test.dart`) beside the redrawn Home goldens. Rows end in their ping; the ping button slot follows `TvServerRow.listHeld` on the countries column's fold curve, and stays open while a row's options, a dialog from it or the return of the focus hold the raised row; a row's own run shows its loader at the ping once the slot is shut.
