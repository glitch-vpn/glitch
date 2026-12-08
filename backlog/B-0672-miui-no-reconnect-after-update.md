# B-0672: On MIUI the VPN does not come back after an in-app update

Domain: platform
Kind: defect
Weight: gets in the way
Found: 2026-12-06, the walk `AF-02/self-update-reconnect` on the Redmi Note 10 Pro (MIUI V140), B-0149
Related: B-0688, B-0149, B-0151, B-0659, B-0474, B-0148

## What happens
The self-update downloads, checks and installs the newer APK, and Android replaces the package; the tunnel drops with
the old process. The reconnect waits on `MY_PACKAGE_REPLACED`, but MIUI refuses to start the app for it:
`BroadcastQueueInjector: Unable to launch app app.glitch.vpn.debug/10259 for broadcast MY_PACKAGE_REPLACED: process is
not permitted to auto start`. MIUI's Autostart is off for every app by default (`appops get … 10008` reads `ignore`), so a
user on a Xiaomi phone is left disconnected after each update until they open the app. On stock Android TV the same
walk reconnected on its own in about 27 s.

## What should happen
The tunnel comes back after an in-app update on MIUI too, or the app tells the user beforehand what to switch on
(MIUI's Autostart, through B-0151's permission paths) and why.

## How to see it
MIUI phone, Autostart off for the app: connect, take an in-app update, do not reopen the app; `dumpsys connectivity`
shows no VPN and logcat shows the line above.

## Evidence
`phone-run1-logcat.txt` in the session scratchpad's `selfupdate/`.

2026-12-06, run 2: with Always-on VPN on for the app, Android logged `VpnManagerService: Restarting always-on VPN package
app.glitch.vpn.debug` at the package replace, yet no process started, and MIUI refused the broadcast again; no VPN at
15 s or 40 s (`phone-run2-logcat.txt`). Always-on does not get round MIUI's refusal.

## Notes
The app never started, so nothing in it ran or failed: the fix is to get the process started (MIUI's Autostart, asked
for with a reason) or to tell the user before the update that they will reconnect by hand.

## Decision, 2026-12-07 (q126)
The person: autostart is a setting the app needs; it goes into Settings, off by default. The update window says the
app reconnects by itself only when that setting is on and the permissions it needs are really granted, which the app
checks. Weighed: this is how clients of this kind do it (a «start on boot» switch, off by default), and the checks are
readable — the VPN consent (`VpnService.prepare`), the battery-optimisation exemption, notifications, and on MIUI and
HyperOS its Autostart (a hidden app op, unknown when it cannot be read). With the switch off by default, stock Android
also stops reconnecting after an update until the user turns it on, and the window says so.

## Card (design)
Goal: the pages draw an «autostart» setting (the copywriter words it) — off by default; when on, the system's own
starts bring the tunnel back: after an in-app update on every Android, and at boot on Android TV, where Always-on VPN
cannot be reached (B-0474's notes); on a phone at boot Always-on VPN stays the system's way. Under the switch, only
while it is on, the permissions it needs, each with its state read from the system and, where one is missing, the way
to grant it (Android's VPN consent, battery «no restrictions», notifications, MIUI's Autostart page on Xiaomi); a state
that cannot be read says so. The update window (VM16 and its TV and desktop siblings) says the tunnel comes back by
itself only when the switch is on and every permission is granted, and otherwise that it comes back when the app is
opened, with the way to the setting.
Out of scope: «Connect on launch» (B-0474), which builds on this switch later; Windows start at sign-in (B-0148), though
the designer proposes in one line how the same switch reads on desktop.
Design: Settings › Connection on the phone and tablet (K15), the TV's Connection list (TV42) with a TV row for each
permission, VM16 and the update window's other platforms; new frames as proposals for the person.
Copy: the switch, its one-line description if it needs one, each permission's name and state, the update window's two
lines — by the copywriter after the frames.
Base: oss at 0de7e5003

2026-12-07, the person: the same block also holds B-0474's «Connect on launch» switch, so what the app does by itself
is in one place. The design card grows by that switch (off by default, no permission rows of its own, B-0474's rules
for when it does nothing); B-0474's code goes with this card's.
The person, on how the two switches combine: with both on, the user expects the VPN to come up by itself at every
start, the system's included. So «Start automatically» alone brings back the tunnel that was up before an update or
reboot (on Windows it opens the app in the tray); «Connect on launch» alone connects when the user opens the app; both
connect at every start, even when the VPN was off before — except with no server chosen, or after the user
disconnected by hand during the session.

## Design approved with a change, 2026-12-07 (q127)
The person approved K51, GM1–GM7, GB1 and TV158–TV161 with one change: «Start automatically» means the app starts when
the system starts — power-on on phone, tablet and TV, sign-in on Windows — and the in-app update is secondary (the switch
helps it). So the description names the system start, and on a phone too the app starts itself at power-on (a
`BOOT_COMPLETED` start of the VPN service once the VPN consent is granted, MIUI's Autostart on Xiaomi), no longer leaving
boot to Always-on VPN alone. The designer's three questions were left as recommended: no battery or notification rows
on TV, no second warning before the download, no manual confirmation of MIUI's Autostart.
Weighed (the person asked for it, rightly): the decision holds — autostart means starting with the system in clients of
this kind, and it maps one to one onto Windows' «Launch at sign-in». Two caveats shape the build: on a phone or tablet
the app's own start comes after the first unlock, since the configs sit in the encrypted database whose key the Android
keystore releases only then, so the copy must not promise power-on literally (the TV has no lock); and Android's
Always-on VPN starts the app at boot as well and can block traffic until the tunnel is up, so a start from both must
bring up one tunnel. The VPN service's foreground type is `specialUse`, which Android 15's limits on starts from
`BOOT_COMPLETED` do not cover.

## Decision, 2026-12-07 (q128, the copy)
The person left the English and Russian to the coordinator. Chosen (en / ru): «Start automatically» / «Запускать
автоматически», description «Starts with the device» / «Запускается вместе с устройством»; «Connect on launch» /
«Подключать при запуске», no description; permission rows «VPN access» / «Доступ к VPN» (Allowed / Not allowed —
Разрешён / Не разрешён), «Battery usage» / «Использование батареи» (Unrestricted / Optimized / Restricted — Без
ограничений / Оптимизировано / Ограничено), «Notifications» / «Уведомления» (the existing On / Off keys), «Autostart» /
«Автозапуск» on Xiaomi (On / Off), «Can't be checked» / «Не удаётся проверить»; the update window's «The VPN stops during
the install. Open the app to reconnect.» / «VPN отключится на время установки. Чтобы подключиться, откройте
приложение.» and «The VPN connects by itself after the install.» / «VPN подключится сам после установки.», the existing
«reconnects by itself» line reused; the TV path «Settings › Connection › Start automatically», its section names taken
from the existing keys. The other four locales say the same; the copywriter writes all six at the start of the code
step.
Weighed: «Autostart» is MIUI's name for its own row, so the switch must not take it; «VPN connection: Allowed» reads as
«VPN connections are allowed», so «VPN access», which matches the Russian; Android 12 and later has three battery
states, and the draft named two; «Connect on launch» explains itself, and its link with autostart shows from the row
beside it (AGENTS.md: a description only where a control is not self-explanatory).


## Card (code, with B-0474)
Goal: on Android (phone, tablet, TV) «Start automatically» makes the system's starts — boot (after the first unlock on a
phone or tablet, at power-on on TV) and a replaced package (an in-app or store update) — bring back the tunnel that was
up before; «Connect on launch» connects at every start of the app; with both on, every start connects, the system's
included, even when the VPN was off. None of them connects with no server, after the user disconnected by hand in this
process, or over a tunnel already up. Under the switch, while it is on, the rows K51 draws read their state from the
system on every return to the app, and a missing one opens its way to grant it. The update window says what K51 says.
Out of scope: Windows — «Launch at sign-in» exists (B-0148) and its `--tray` start restores nothing yet; the desktop row
for «Connect on launch» is not drawn, so the desktop half of B-0474 stays open. Always-on VPN and the sticky restart
keep connecting as they do now, whatever the switches say: those are the system's own VPN starts, not the app's.
Domains: plugin — receivers and the start reasons; data — two settings and the stored fact of a tunnel left up; app-ui
— the Connection block, the TV rows, the update window; platform — the permission reads and their ways to grant.
Contract: one mechanism for every system start, the plugin's (B-0102). The plugin owns receivers for
`BOOT_COMPLETED` and `MY_PACKAGE_REPLACED` (with `RECEIVE_BOOT_COMPLETED`), disabled until the app turns them on with a
new call (`setStartWithSystem(bool)`, which enables or disables the receiver components); each starts
`GlitchVpnService` within the broadcast's exemption and goes through `handleSystemStart` with its own reason, which
reaches Dart as new `VpnSystemStart` values beside `restart` and `alwaysOn`. The plugin also answers two reads:
VPN consent without a dialog (`VpnService.prepare` returning null) and the battery state in three (exempt →
Unrestricted; else `ActivityManager.isBackgroundRestricted` → Restricted; else Optimized). The app's system-start
handler connects on `restart` and `alwaysOn` as now; on boot and update it connects when «Connect on launch» is on, or
when a tunnel was left up, and otherwise declines. «A tunnel was left up» is one stored fact, set when a session starts
and cleared when the user or the app stops it — never by the process ending — so a reboot or an update finds it set.
«Disconnected by hand» is process-local. A launch is the UI starting (a cold start, or the activity created again in
a live process); «Connect on launch» acts once per launch. The app re-syncs `setStartWithSystem` with the stored switch
at every start. MIUI's Autostart is read through the hidden app op 10008 (unknown when it cannot be read) and opened at
MIUI's own page; notifications reuse `io.github.glitchvpn/notifications`. The github flavour's
`PackageReplacedReceiver`, its WorkManager worker, the `reconnect_after_update` preference and
`post_update_reconnect.dart` go: the plugin's receiver replaces them (delete rather than deprecate).
Design: K51 (GM1–GM7, GB1) and TV158–TV161, approved 2026-12-07 with q127's change. Copy: merged at `4479661b0` (q128);
«Connect on launch» has no description.
Flows: from `dart run tool/areas.dart --files` on the changed paths; AF-02 `self-update-reconnect` walked on the phone
with MIUI's Autostart on and off, a reboot walk on the phone and on the stick.
Done when: plugin — Kotlin unit tests for the receivers' gating and the reasons, Dart tests for the new
`VpnSystemStart` values, its gate and CI, two reviewers; app — the schema step (a new version with its dump and steps),
tests of the handler's table (reason × switches × tunnel left up × no server), of the update window's lines and of
the rows' states, goldens for the new frames, `flutter analyze` clean, areas `--check`, the walks above.
Order: after B-0678's plugin release (both change `GlitchVpnService.kt`); the plugin part first, then the app on its pin.
Weighed (the coordinator's choices): the receivers live in the plugin because its system start already raises the
service as a foreground start from the system's own trigger, runs the app's handler in a headless engine and stops after
60 s without a tunnel — a second path through WorkManager in the app would duplicate that and is slower; on MIUI no
receiver helps while Autostart is off (B-0672's evidence), which is why that row exists. Enabling and disabling the
receiver components, rather than checking a flag inside them, keeps a switched-off app from being woken at all, as
«start on boot» settings usually work. Windows waits for its frame rather than borrowing the phone's.

## Decision, 2026-12-07 (the plugin part's reviews)
Claude's review found the contract's consent read wrong: `VpnService.prepare` returning null makes the app the
prepared VPN app and revokes another app's right (its javadoc, android-34 `VpnService.java:194-198`), so reading
consent on every return to Settings would drop a tunnel another VPN app holds. The coordinator decided: the read is
the app op `android:activate_vpn` for the app's own uid and package (`unsafeCheckOpNoThrow`, `checkOpNoThrow` below
API 29) — allowed is granted, any other mode is not, an op that cannot be read is «Can't be checked» — and `prepare`
is never called to read. Both reviewers found overlapping system starts racing: `alwaysOn` and `restart` now outrank
`boot` and `update`, and a decline that answers a reason since raised does not stop the service.
Weighed: the system has no public read of VPN consent; the app op is the record the consent dialog writes, and
reading it for the app's own package needs no permission; where an OEM hides it, saying so beats a read that can take
another app's tunnel down.

## Decision, 2026-12-07 (step A's review)
«A tunnel was left up» is the user's last explicit intent that the tunnel be on: set when a connect is asked for, and
cleared only by an explicit stop — Disconnect in the app or in the notification, Quit. A connect that fails (the
network not up yet at boot, a server down, `BUSY`, `DENIED`) does not clear it, nor does Android ending the VPN for
another app, nor Windows ending the session. «Disconnected by hand» lasts as long as the process, across a recreated
activity and its new isolate. The Autostart row and read are for MIUI and HyperOS only, told by their system
properties, not by the maker alone.
Weighed: the reviewer found the notification's Disconnect handled as a drop, so a tunnel the user turned off came
back at the next boot, and one failed boot connect clearing the restore for good; Android's own Always-on keeps trying
until the user turns it off, which is the expectation this switch inherits.

## Decision, 2026-12-08 (step A's second round)
Corrected: Android revoking the VPN (`onRevoke`) clears «a tunnel was left up» like Disconnect does. It comes when the
user disconnects in Android's VPN settings, starts another VPN app or withdraws the consent — each the user's choice —
and the plugin reports it as the notification's Disconnect, so the app need not tell them apart.
Weighed: the 2026-12-07 decision kept the fact on a revoke; a boot restore after another app took the VPN would fail on
the consent anyway, and after a disconnect from Android's settings it would bring back a tunnel the user turned off.
Found by the builder: when no Dart isolate is running (the app closed, the service up), the notification's Disconnect
goes through the plugin's `glitchVpnCoreBackgroundDisconnect`, which disconnects without calling the app's handler, so
the fact stays set and the next boot restores a tunnel the user turned off. The plugin keeps the disconnect handler's
callback handle as it keeps the system start's, and the background entrypoint calls it, falling back to a plain
disconnect when there is none (plugin 0.2.47); the app registers a top-level handler.

## Done
Merged 2026-12-08. The plugin part shipped as glitch_vpn_core 0.2.46 (system starts, consent and battery reads) and
0.2.47 (the disconnect handler run headless). The app's step A (the facts, the system-start entry, the readiness) is
`f2ee4a625` and the commits before it; step B (Settings › Connection on the phone, the tablet and the TV, the update
window's lines) is `fb1080ba0`..`710dbf39a`. B-0474 closes with it. Not yet walked on a device: autostart after a
reboot and after an in-app update, on the Pixel and on MIUI.

## Cost
Step B only; the plugin's and step A's runs were not measured on this card.
- Builder, round 1: `domain-dev` brief, Grok 4.7 high through Cursor, about 58 minutes; tokens not reported by Cursor.
- Review: `domain-reviewer`, Gemini 4 Neon High through agy, 452k tokens, 8 minutes; 9 findings, 5 blocking, all
  confirmed at the source.
- Builder, round 2: Grok 4.7 high through Cursor, about 55 minutes, four commits, 42 goldens redrawn and read.
- Re-check: the same Gemini conversation, about 90k tokens; approved, with two notes the coordinator fixed itself.
- Merge: the first run failed on the phone Settings tab-order test, whose frame no longer held the taller page; fixed
  in the test and merged on the second run (two full suites, about 25 minutes each).
