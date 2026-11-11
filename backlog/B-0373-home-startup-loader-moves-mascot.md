# B-0373: The home's startup loader pushes the mascot, and the status line says «Not connected» meanwhile

Domain: app-ui, copy, design
Kind: defect
Weight: gets in the way
Found: 2026-11-06, the person's walk of the phone build
Related: B-0240

## What happens

After the app starts, a loader draws under the mascot where the status lines go, and the mascot sits
higher than where it ends up; when the servers have loaded it drops into its place. The status line
reads «Не подключено» all the while, before the core has said anything.

## What should happen

No loader there, and the mascot does not move. Until the core's first status and the saved servers have
arrived, the status line reads «Collecting information…» with animated dots; then it reads the state.

## How to see it

Phone, cold start (`am start -n app.glitch.vpn.debug/app.glitch.vpn.MainActivity` after a force-stop),
a screenshot about a second in: the loader, the mascot high, the line «Не подключено». A second
screenshot a few seconds later has the mascot lower and the server button in place. Seen on d3c7fce1.

## Evidence

- `HomeScreen` (`home_screen.dart`): while `configGroupsProvider` has no value `hasServers` is false, so
  the phone takes the `ListView` branch with the mascot and `list`, whose loading case is
  `Center(child: GlitchLoader())`; with servers it takes `PhoneHomeLayout` and the mascot moves.
- `_ConnectSection` shows `translations.home.status.notConnected` for `ConnectionPhase.disconnected`,
  which is also the phase before the core answers.

## Notes

Keeping one layout from the first frame is the fix; the dots are new copy in six locales, and an
animation the design has not drawn (and reduced motion must still hold, as the mascot's does). Which
signals end the state is open: the saved servers, the core's first status, or both.

## Decided, 2026-11-11

By the coordinator: the desktop simple home draws the same collecting state as SM9 (mascot at rest, dimmed, not pressable, «Collecting information» under it).
