# B-0703: Long server lists build only the rows in view

Domain: app-ui
Kind: defect
Weight: blocks a release
Found: 2026-12-11, the person, with a subscription of 4249 servers; B-0169's analysis
Related: B-0169, B-0702, B-0406, B-0545

## What happens

Opening a provider of thousands of servers (K11), typing a letter into the search across providers (K10), opening
the advanced home's table (K12) or a settings server picker builds a widget for every server, and every ping or
refresh rebuilds and re-sorts them all (B-0169, *Lists that build every row*).

## What should happen

These lists build the rows in view and a little around them, as the phone's Play Home and the TV home already do. A
rebuild sorts or scans every server at most once, not once per row.

## Card

Goal: a group of thousands of servers opens and scrolls without a pause, and a search keystroke answers at once.
Out of scope: the work done per store write (B-0702); the size of Auto's pool (B-0704); the TV home and the phone's
Play Home list, already lazy; the TV's held-arrow defect in lazy lists (B-0545).
Domains:
- app-ui, in three runs on one branch, each on the last one's commit:
  1. K10 and K11 (`lib/features/home/presentation/server_selection_panel.dart`). `ServerChoiceBody` (`:538`) and the
     search results of `ProviderChoiceBody` (`:315`), with their phone twin, K42's search
     (`provider_pick_sheet.dart:158`, `_Results`), build through `GlitchPanelContent.slivers`
     (`lib/core/ui/glitch_container_route.dart:42`) with a builder list, the head, the search field and the Auto row
     staying as they are drawn. With them the per-row costs the same fix covers: `ServerGroup.servers`
     (`lib/data/repositories/server_group.dart:154`) computed once per group, not per access; `serverMatchesQuery`
     (`lib/data/server_choice.dart:38`) given the query's words split once per keystroke; `ProtocolLine`
     (`lib/core/ui/badges/protocol_line.dart:87`) not parsing the link on every build (keep its result per
     `(protocol, rawLink)`); `ProviderServerRows.row` (`provider_servers.dart:655`) taking the owner map built once
     per model, as `tv/tv_home.dart:1494` does; Play Home's `buildModel` (`provider_servers.dart:220`) recomputed when the
     groups or the held order change, not on every `HomeState` change.
  2. K12 (`lib/features/home/presentation/servers_table.dart`). The body becomes lazy again. Trap: B-0406 made it
     eager because Shift+Tab from the first stop wrapped to the last built row; Tab and Shift+Tab must reach every
     row, scrolling it into view, and B-0406's test must keep passing. The State and `_GroupTable` select what they
     draw from `homeControllerProvider` (`:177`, `:480`) instead of watching all of it; `_AutoLine` (`:266`) reads
     the best ping with `bestPingOf`, not a sort; `membersKeepingUnmarked` (`:165`) and `rankedMembers` (`:297`) run
     once per change of their inputs.
  3. The settings pickers (`lib/features/settings/presentation/server_pick_body.dart:64`, `:182`), Send to TV's choice
     of a config (`send_to_tv_step.dart:285`, `_ChoiceList`: one row per server of «My own servers», where a pasted list
     of thousands lands) and the expanded
     left-out line (`lib/features/home/presentation/left_out_line.dart:143`) build lazily, the pickers sorting once
     per change of the servers, not per build.
Contract: none. The mechanism is the panel's existing `GlitchPanelContent.slivers`, as the notification centre uses
it; no list of its own.
Design: no change to what is drawn: K10, K11, K12 as they are. A golden that moves is a defect of the change, not a
redraw.
Copy: none.
Flows: AF-01 (shells); UC-02, UC-06, UC-07.
Done when:
- A widget test per run pumps its screen with made-up servers (N ≥ 4 000, generated in the test) and shows that the
  rows built stay under a bound set by the viewport (`find.byType(...).evaluate().length`), that scrolling to the end
  shows the last server, and, for K12, that Tab and Shift+Tab reach the first and the last row.
- `dart run tool/areas.dart --files <changed files>` lists the tests; they pass with `flutter test --concurrency=2`.
  The goldens run in CI on the pull request and must not move.
- `flutter analyze` is clean.
- `report.md` holds the first build and one rebuild after a ping save, before and after, of K11 and K12 on the
  N-server seed, measured in a debug widget test on this machine.
Base: oss at 84bfebe

## Notes

Keyboard focus in a lazy list: a row not built has no focus node, so traversal stops at the edge of what is built
(B-0406). The `shell_keyboard_focus_test.dart` and `keyboard_focus_test.dart` cases are the ones that see it.
