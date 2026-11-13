# B-0004: Order the providers in the picker by their last use

Domain: data, app-ui
Kind: debt
Weight: gets in the way
Found: 2026-10-20, the uncommitted work's analysis (W3)
Related: B-0003, B-0395
Milestone: B-0071 (M5)
Size: S

## What happens

The design's K10 (choose-provider, `design/cross-platform/kit-servers.jsx`) says providers are always
sorted by last use. The committed picker keeps the user's own order. The uncommitted work stamps the
chosen provider with the time on every pick (`ConfigRepository.markSelectionUsed`, called from
`home_notifier.dart`), and the picker sorts by `lastUsedAt` descending, never-used last. A stamp that
fails is swallowed. Three tests in `config_repository_test.dart` hold it.

## What should happen

Land it on top of B-0003's v9 column. Take the repository method and its tests, the stamp in the
home notifier, and the sort — the sort from the picker's state, not from the old-Figma picker's
presentation (B-0012). Resolve the picked server's group from the database, as the uncommitted method
does: a pick from another destination would otherwise wait on a provider disposed in the same turn
(`docs/map/data.md`, *Failures*).

## Notes

The stamp is one more awaited write before a reconnect on a live switch; measure it on the phone
before calling it free.

## Parked, 2026-10-20

B-0047 built this unit and then held it back: branch `parked/B-0004-last-use` (`f74e7e1`, two commits
on the landing line's `69d8775`) holds the stamp (`ConfigRepository.markSelectionUsed`), the order
(`providersByLastUseProvider`) and their tests. It lands with K10's provider picker, not before:

- The committed home screen keeps its list in view, so ordering it by last use moves a group to the
  top under the user's finger. K10 is a drawer, sorted each time it opens.
- Stamp after the reconnect, never before it: awaited first, a hanging stamp leaves the saved
  selection on B and the tunnel on A, and a disconnect in that window brings the tunnel back on B.
- The store keeps whole seconds, so two picks in one second tie and the store's order wins.

v9's `providers.last_used_at` is in the schema already (B-0003) and stays unread until then.

## Cost so far

| Role | Model | Effort | Tokens | Tool calls | Minutes | Blocking findings |
|---|---|---|---|---|---|---|
| fullstack | opus | medium | 170k | 164 | 30.3 | 0 |
| domain-reviewer | opus | xhigh | 128k | 40 | 7.9 | 0 (1 should-fix and a decision: parked) |

## Scope, 2026-10-20

It lands with K10's provider choice, B-0117.

## Done

927e25a..b63c0d5 (flow S provider and server choice, B-0117): see the commits named on the board. Goldens server_selection_* in every shell, read against SS3/SS4/SM3/SM4. Not walked live.
