# B-0535: A server change while connected flashes «Not connected» and the old session's timer

Domain: vpn, app-ui
Kind: defect
Weight: gets in the way
Found: 2026-11-23, the walk of oss on the phone and the stick
Related: B-0534

## What happens

On the phone (oss c4fc616d, the core v0.2.33, plugin v0.2.35), changing the server while connected shows Home's «ПОДКЛЮЧИТЬ / Не подключено» for about 0.4 s before «Подключение» and «Подключено» (4 of 4, xray and mihomo); then «Подключено» shows the previous session's timer (11–29 s) for about a second before it restarts at 1 s; a fresh connect also shows the last session's timer for about a second.

## What should happen

A server change reads as a reconnect: no «Not connected» between the two sessions, and the timer starts from the new session.

## Notes

B-0534's fix (the core reporting Disconnected only for a stop no later start overtook) may remove the flash: check after it lands. The timer is the app's own: where the elapsed time is kept between sessions. Not compared with an older build. Screenshots: the walk's scratch (switch1.png, switch2.png).

2026-11-23, walked again on the phone with the core v0.2.34 through the plugin v0.2.36 (oss 2bd74c39),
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

## Card
Goal: A server change while connected reads as one move: Home goes from Connected to Connecting and on
to Connected, never through «Not connected», and the new session's timer starts from zero.
Out of scope: a restore of the activity reading Not connected first (B-0537's note); the engine change
in Settings, unless it goes through the same reconnect.
Domains:
- app-ui and vpn in the app: the status Home shows while `_reconnect` moves the tunnel;
- the plugin `glitch_vpn_core_plugin`: a session's stats reset with its other channels.
Contract: none. One mechanism: the app already counts a move in progress (`_moves` in
`home_notifier.dart`); the status Home reads holds Connecting through the move instead of a second
status path. The plugin's `_resetSessionChannels` is the one place a session's channels are cleared;
`VpnStatsChannel` joins the server and IP channels there.
Design: none; the existing Connecting and Connected states.
Copy: none.
Flows: on the phone, with the app built against the plugin's worktree (`pubspec_overrides.yaml`, never
committed): changing the server while connected, on xray and mihomo, read frame by frame from a screen
recording as on 2026-11-23; a fresh connect's timer.
Done when:
- app: a test in which a server change while connected never emits Not connected to Home, and one in
  which a failed start after the drop still ends in Not connected with its failure;
- plugin: a test in which the stats channel is empty after a session's end and before the next first
  tick; `flutter analyze lib test` and `flutter test` pass in the plugin;
- app: `flutter analyze` clean, the tests `tool/areas.dart` names pass, `--check` passes; the
  style-reviewer run;
- a separate reviewer for the plugin's diff (a public repository), then its release as a new ref and
  the app's pin.
Base: oss at the commit that adds this card (the brief names it); the plugin at `origin/main` (9737282,
v0.2.36).

## Done

2026-11-23. The app: a server change is one move from the pick on (c07e9796..294b0967).
- `SessionMove` (`lib/data/live_session.dart`) is the one owner of a move in flight. It counts the moves
  and the user's cancels, and `sessionMovingProvider` is the one reading of it.
- While a move is on, `connectionPhase` reads the core's Disconnecting and Disconnected as Connecting.
  An error or Connected passes through.
- The move begins at the pick, before any await. A disconnect the user asks for cancels it, and the move
  does not start its new session.

The plugin v0.2.37 resets a session's stats with its server and IP channels and emits the zeroed figures,
so the timer starts at zero (605f81c).

Walked on the phone, from screen recordings read frame by frame, built against the plugin's branch:
- every server change read Connected → Подключение (0.3–0.8 s) → Подключено 0s, 15 of 15 on mihomo
  and xray, with no «Не подключено»;
- the timer started at 0s after a change and after a fresh connect.

The first fix still let a Disconnect tapped right after the pick land on a live button: the tunnel came
back up with «Не удалось создать туннельный интерфейс», 4 of 5. Since the move begins at the pick, Home
reads Connecting from the pick, and its button is busy then, as during any connect (0 of 9). The plugin's
diff had a separate review (nothing blocking; its test now goes through a session's end). The app's two
rounds had a style review each.
- Cost: fullstack (Sonnet), about 170k tokens, about 91 tool calls over four rounds, about 25 minutes;
  domain-reviewer for the plugin (Opus, high), about 94k, 35 calls, 4 minutes; style-reviewer twice, about
  116k together; qa three walks (Opus, medium), about 573k together, about 70 minutes.
