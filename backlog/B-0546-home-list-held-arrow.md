# B-0546: TV Home's server list and diagnostics' list may lose the focus on a held arrow

Domain: app-ui
Kind: defect
Weight: gets in the way
Found: 2026-11-24, building B-0545
Related: B-0545, B-0469

## What happens

Not measured yet. TV Home's server list (`tv_server_list.dart`, `tv_home.dart`: hundreds of servers by
country) and the diagnostics result's list (`tv_diagnostics_screen.dart`) are lazy lists stepped in tree
order, the build B-0545 showed loses the focus when Android's key repeats outrun layout.

## What should happen

They walk through `TvLazyWalk` as the other lazy TV lists do, or a test with frames between repeats
shows they need not.

## Notes

Home's list is the screen used most on the TV. Its rows hold ★ and ping beside the row's own stop, and
its countries form a column, so the walk must keep those moves (→ to ★ and ping, ← to the column).
