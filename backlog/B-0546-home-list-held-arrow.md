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

## Card
Goal: A held arrow on TV Home's server list and on the diagnostics result's list walks row by row and
ends on a row in view with its ring whole, as on the other lazy TV lists; the lists' own moves stand.
Out of scope: the lists' look; the shelf and the hero.
Domains: app-ui (`lib/features/home/presentation/tv/tv_server_list.dart`, `tv_home.dart`;
`lib/features/diagnostics/presentation/tv/tv_diagnostics_screen.dart`).
Contract: `TvLazyWalk` (`lib/core/ui/tv_lazy_list.dart`, B-0545), as split tunnelling, Logs, the
Inspector and Licences use it. First a test with frames between repeats shows whether each list loses
the focus today; a list that does not need not move.
Design: none new. Home's moves stand: → from a row's name to ★ and ping and back; ← to the country column
where it shows; ↑ from the first row folds the shelf back (TV8–TV17, K33); long OK opens an own server's
menu (`TvLongOkMenu`); the list holds its order under an open menu or dialog; the running name runs only
while the D-pad is on the row. Diagnostics' moves as TV28 draws them.
Copy: none.
Flows: on the stick: Home with a provider of many servers (a made-up subscription served through `adb
reverse`, as the `android-device` skill says, deleted after), hold ↓ and ↑; the diagnostics result
needs a run, so only if one can be made without a real server.
Done when: tests with frames between repeats, bursts of 1–40 per frame, on Home's list (with countries
and without) and diagnostics' list, fail on today's code where the list loses the focus and pass after;
all of Home's existing TV tests pass; `flutter analyze` clean; the tests `tool/areas.dart` names pass,
`tv_arrows_test.dart` too; `--check` passes; the style-reviewer run.
Base: oss at the commit that adds this card (the brief names it).

## Done

2026-11-24, 88f50ea5..ea3c1b32.
- **Home's server list does not lose the focus:** 300 servers with 8 countries or one, held ↓ and ↑ at
  1–40 repeats per frame and all before the first frame. Its focus lives in `TvFocusHub`, one node per
  spot that outlives its row, and `_go` scrolls to a fixed-height row's offset before it focuses, so it
  stays as it is. A test holds the property, and `app-ui.md` says why Home needs no walk.
- **Presses are lost in a burst.** After 100 held ↓ the row reached is 102 at one repeat per frame but
  21 at forty. Those are lost presses, not a lost focus.
- **The diagnostics result's list lost it:** a held ↑ left for the way back at every burst size. It now
  walks through `TvLazyWalk`, keyed by server, and its test asserts the exact row.

The whole suite passed (6422). Style review: nothing blocking, and its notes fixed.
- Cost: domain-dev (Sonnet), about 166k tokens, 57 tool calls over two rounds, about 14 minutes;
  style-reviewer, about 76k, 11 calls, 1 minute.
