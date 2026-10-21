# B-0059: There is no engine control, and pinning one has two traps waiting

Domain: app-ui, vpn, data
Kind: debt
Weight: gets in the way
Found: 2026-10-20, B-0005's review
Related: B-0005, B-0021
Milestone: B-0072 (M6)
Depends on: B-0122, B-0090
Size: M, with B-0020

## What happens

K14 («Интерфейс — режим и движок») lets the user pin an engine. The app reads `engineMode` when it
picks one (`selectEngine`, `engineFor`) but has nothing that writes it: the uncommitted
`SettingsRepository.setEngineMode` was held back from B-0005 because nothing called it.

## What should happen

K14's engine control writes the mode (not validated on write, as the uncommitted method was; the
choice is validated at connect), and these two hold once it does:

- **The balancer menu follows the pinned engine.** `home_screen.dart:704-711` picks the strategies
  for `auto` whatever the mode, so with mihomo pinned on a vless group it offers xray's strategies,
  and `connect()` (`vpn_service.dart:275-279`) silently swaps the choice for `url-test`.
- **A pinned engine the build lacks never reaches the core.** When `availableEngines()` reads empty,
  `vpn_service.dart:142-151` passes the pinned engine on; the core emits `VpnStatus.error` ("not in
  this build") while `connect()` returned `Ok`. With a known engine set the app already answers
  `NoEngineCarriesGroup`.

Walk AF-01/connect and AF-02/connect with each engine the binary links.

## Scope, 2026-10-20

The second trap closes on the code `connect()` throws (B-0090): the app reads `ENGINE_NOT_IN_BUILD`
rather than a status after `Ok`.

## Evidence

2026-10-21, B-0080: a skipped test in `test/conformance/subscription_page_conformance_test.dart` holds this card's claim and reaches the missing API through `as dynamic` (a guessed name); the card that fixes it replaces that call with the real one and removes the skip.
