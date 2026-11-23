# B-0535: A server change while connected flashes «Not connected» and the old session's timer

Domain: vpn, app-ui
Kind: defect
Weight: gets in the way
Found: 2026-11-23, the walk of oss on the phone and the stick
Related: B-0534

## What happens

On the phone (oss 5726b0d3, the core v0.2.33, plugin v0.2.35), changing the server while connected shows Home's «ПОДКЛЮЧИТЬ / Не подключено» for about 0.4 s before «Подключение» and «Подключено» (4 of 4, xray and mihomo); then «Подключено» shows the previous session's timer (11–29 s) for about a second before it restarts at 1 s; a fresh connect also shows the last session's timer for about a second.

## What should happen

A server change reads as a reconnect: no «Not connected» between the two sessions, and the timer starts from the new session.

## Notes

B-0534's fix (the core reporting Disconnected only for a stop no later start overtook) may remove the flash: check after it lands. The timer is the app's own: where the elapsed time is kept between sessions. Not compared with an older build. Screenshots: the walk's scratch (switch1.png, switch2.png).

2026-11-23, walked again on the phone with the core v0.2.34 through the plugin v0.2.36 (oss 719f118e),
from screen recordings read frame by frame:
- **The flash stays.** Every server change went Disconnecting, Not connected, Connecting, Connected.
  «Не подключено» with ПОДКЛЮЧИТЬ showed for 0.13–0.27 s on mihomo (5 of 5) and 0.12–0.22 s on xray
  (4 of 4), and for an engine change as well.
- **The old timer stays.** «Подключено» first showed the previous session's elapsed time for about a
  second, after every server change (9 of 9) and after a fresh connect (3 of 3).

B-0534's fix does not reach the flash, because nothing overtakes the stop. The app's `_reconnect`
(`home_notifier.dart`) awaits `disconnect()` before it starts the new session, and the plugin's
`connect()` first awaits the stop's own Disconnected report, which `_onCoreEvent` passes on as
`VpnStatus.disconnected`. The flash comes from the app's sequence: the app knows a move is under way
(`_moves`) and could show the change as one transition.

The timer is the plugin's: `_resetSessionChannels` (`glitch_vpn_core.dart`) resets the server and IP
channels at a session's edges but not `VpnStatsChannel`, so Home (`reportedStatsProvider`) shows the
last tick until the new session's first. A session's channels reset together; the fix is the plugin's,
and goes out as a new ref.
