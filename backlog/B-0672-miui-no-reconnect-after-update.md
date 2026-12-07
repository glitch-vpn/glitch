# B-0672: On MIUI the VPN does not come back after an in-app update

Domain: platform
Kind: defect
Weight: gets in the way
Found: 2026-12-06, the walk `AF-02/self-update-reconnect` on the Redmi Note 10 Pro (MIUI V140), B-0149
Related: B-0149, B-0151, B-0659, B-0474, B-0148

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

