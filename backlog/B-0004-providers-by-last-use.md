# B-0004: Order the providers in the picker by their last use

Domain: data, app-ui
Kind: debt
Weight: gets in the way
Found: 2026-10-20, the uncommitted work's analysis (W3)
Related: B-0003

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
