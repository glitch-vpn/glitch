# B-0577: The Routing Inspector records on demand, in the background too, on every platform

Domain: app-ui, vpn, design, copy
Kind: idea
Weight: gets in the way
Found: 2026-11-25, the person, answering B-0568
Related: B-0568, B-0473

## What happens

The Inspector captures connections only while its screen is open in the foreground
(`InspectorController` turns the core's inspector off on `onHide`). On the TV, one app at a time, it
can never show traffic made in another app (B-0568). On the phone it is as awkward: traffic for a
diagnosis cannot be collected while the person uses the app that misbehaves, and the desktop has the
same limit.

## What should happen

Decided by the person, 2026-11-25, for the phone, the desktop and the TV:
- the Inspector is driven by a recording the person starts;
- a recording runs in the background too, for 5 minutes, into a buffer of the last 2000 connections;
- after 5 minutes the recording stops and what it captured stays, to read, share or send to another
  device;
- starting a new recording writes into the same buffer: the oldest entries drop out as new ones come
  in;
- nothing leaves the device unless the person shares or sends it, as today.

Design first (the Inspector's frames on each shell: start and stop, the time left, the stopped state
with its entries), then copy, then code.

The person on the first frames (IM10–IM15, IP8–IP11, TV76–TV80), 2026-11-25:
- the empty Inspector carries no button of its own in the middle: it is the plain empty state, and
  Start recording stands where it stands once there are entries (IM11, IM12);
- no notification on Android, neither a line in the tunnel's nor one of its own: the recording shows
  only in the app; the tunnel's notification is the plugin's and carries the tunnel alone
  (`docs/map/vpn.md`, *What the plugin already has, and what it does not do*);
- "connections" is the wrong word for what the Inspector lists: they are routes. The copy names them
  so.

The copy, approved by the person on 2026-11-25 with one change (the empty buffer):

| key | EN | RU |
|---|---|---|
| `inspector.startRecording` | Start recording | Начать запись |
| `inspector.stopRecording` | Stop | Остановить |
| `inspector.timeLeft` | `$time left` | `Осталось $time` |
| `inspector.routeCount` | `$n route` / `$n routes` | `$n маршрут` / `маршрута` / `маршрутов` |
| `inspector.nothingRecorded` | Nothing recorded | Ничего не записано |
| `inspector.noRoutes` | No routes (a tab or a search that matches nothing) | Нет маршрутов |
| `inspector.routes` | Routes | Маршруты |

`inspector.noConnections`, `inspector.connections` and `inspector.connectionCount` go. The empty
Inspector has its title alone, no second line. The term goes into `docs/map/copy.md`: a route is one
row of the Inspector, a host and the outcome the rules gave it; «connection» stays for the tunnel and
the network.

The rest stands, as the person answered «yes, with changes»: no pause in the Inspector; disconnecting
does not stop a recording; the Info row shows the time left while one runs; the simple desktop has no
Inspector. `docs/map/app-ui.md`'s «cannot be left running in the background» rule is replaced by the
recording's rule.

## How to see it

Info › Routing Inspector on any shell, then leave the app and use another for a minute.

## Card

Goal: The Routing Inspector records on demand. The person starts a recording; it runs for 5 minutes,
in the background too, into a buffer of the last 2000 routes, and what it captured stays to read,
share or send to another device.
Out of scope: any notification of the recording (decided: none); a buffer that outlives the app's
process — the routes reach the app through its isolate, so leaving the app for good (the TV Home's
Exit, the system ending the activity) ends a recording; any core or plugin change; the simple desktop,
which has no Info.
Domains: app-ui — `connection_info`: the recording, the Inspector on the phone, the advanced desktop
and the TV, and Info's Routing Inspector row; vpn — the rule of `VpnService.setInspector` in
`docs/map/vpn.md` and the Inspector's rule in `docs/map/app-ui.md`, which follow the recording instead
of a screen.
Contract: `InspectorRecording`, a provider kept alive for the session in
`lib/features/connection_info/application/`. It is the ring `InspectorController` holds today
(`inspectorCapacity`, raised from 1000 to 2000), moved from the screen's life to the session's, as
`LogsController`'s ring is remembered by `LogsClearedMark`, plus a clock: idle, recording until
`endsAt` (5 minutes by the wall clock from the start), stopped. `start()` switches the core's
inspector on (once `vpnInitializationProvider` is Ok) and keeps the buffer, `stop()` and the clock
reaching `endsAt` switch it off, `clear()` empties the buffer and leaves a running recording running.
Neither a disconnect nor the app's hiding stops it. `InspectorController` stays the screen's view over
it — the query, the tab, the share snapshot; the pause (`paused`, `togglePause`) goes.
Design: K24 and its rules (`design/cross-platform/cards/K24-inspector-recording.rules.md`); the phone
IM10–IM14 (`PhoneInspectorScreen`, pushed in Info's body: the recording row first in the toolbar over
the tabs, Clear and Share as icon buttons in the header), the advanced desktop IP8–IP11 (the Info
tab's 48 toolbar: status and button after the search), the TV TV76–TV80 and TV36 (status and button
at the end of the outcome tabs' row, Send in the strip), Info's row with the time left (IM14, TV80).
The pages win where they disagree with this line.
Copy: the table above, merged by the copywriter before any run.
Flows: AF-01/shells; walked on the phone, the stick and Windows: start a recording, use another app for
a minute, come back; disconnect and reconnect inside the 5 minutes; let it run out.
Done when: `flutter analyze` clean; `dart run tool/areas.dart --check`; the tests the areas tool lists
for the changed files; each shell's goldens looked at; the walk above.
Runs: 1, the contract — `InspectorRecording`, `InspectorController` over it, the pause removed from
every shell's toolbar, the capacity at 2000 with the device link's size limit checked against a full
buffer, the two domain rules rewritten; 2, the phone, with the K24 status and button widgets the
other shells reuse and Info's row; 3, the advanced desktop, and 4, the TV with its Info row, in
parallel after 2.
Base: oss after the copywriter's merge.

## Done

Copy: 87a6886a, f240186e (the recording's keys in six locales; the Inspector's rows are routes).
Design: b454b31f, 90402e9d, d98d4018 (K24 recording, IM10–IM14, IP8–IP11, TV76–TV80), e95689bd (the
toolbar spans the Info body; the short line, IP12, IP13), 1f675032 (Share and Send take the rows the
tab and the search show). Code, oss c0160091..79b41026: the recording kept for the session with its
five-minute clock and its exit (`InspectorRecording`, `clockProvider`, `appExitProvider`), the phone,
the advanced desktop and the TV, `FollowingList` for every Inspector and Logs list (held while the
D-pad stands on a row), one m:ss formatter, digits grouped by the locale, the toolbar across the Info
body with its short line; 5150e79d, ↓ from the TV's Send to the recording button.

Checked: every commit analyzed and passed the areas check; the whole suite at the merge (6989 tests;
the four TV80 images redrawn for the running wordmark); four reviews, five blocking findings, all
fixed. Walked on the phone and the stick, every step passed (background recording, reconnect, the
run-out, the D-pad on the TV with routes arriving, Share and Send, Info's row); on Windows the start,
the stop, the run-out and the short toolbar at 1.25 and 1.5. Not walked: Windows with routes arriving
(no administrator here, no server in the debug database) and a buffer past 999 routes on a device
(the grouping is pinned by tests). Found on the walk and filed: B-0583, B-0584, B-0585.

## Cost

| Agent | Model, effort | Tokens | Tool calls | Minutes | Blocking findings |
|---|---|---|---|---|---|
| designer, frames, two rounds | Opus, own | about 690k | 197 | 27 | — |
| copywriter, table and locales | Sonnet, medium | 182k | 37 | 8 | — |
| domain-dev, run 1 and its fixes | Sonnet, own | 434k | 156 | 34 | 1 (the timer) |
| domain-reviewer, run 1 | Opus, high | 160k | 70 | 9 | — |
| domain-dev, run 2 | Sonnet, own | 228k | 75 | 18 | 1 (drag cancelled) |
| domain-reviewer, run 2 | Opus, high | 158k | 65 | 11 | — |
| domain-dev, run 2 fixes | Sonnet, own | 160k | 65 | 12 | — |
| domain-dev, run 3 | Sonnet, own | 171k | 40 | 7 | 1 (toolbar overflow) |
| domain-dev, run 4 | Sonnet, own | 520k | 275 | 39 | 1 (D-pad lost its row) |
| domain-reviewer, runs 3 and 4 | Opus, xhigh | 338k | 112 | 18 | — |
| domain-dev, runs 3 and 4 fixes | Sonnet, own | 176k | 83 | 11 | — |
| designer, short toolbar | Opus, own | 223k | 105 | 48 | — |
| domain-dev, toolbar | Sonnet, own | 417k | 83 | 16 | 1 (Clear rebuilt, Tab trapped) |
| domain-reviewer, toolbar | Opus, high | 175k | 58 | 12 | — |
| qa | Opus, medium | 243k | 178 | 43 | — |
| fullstack, Send's ↓ | Sonnet, own | 78k | 16 | 4 | — |
