# B-0688: «Start automatically» starts the app; only «Connect on launch» connects

Domain: platform, data, app-ui
Kind: defect
Weight: gets in the way
Found: 2026-12-08, the person, walking B-0672 on the Pixel 9
Related: B-0672, B-0474

## What happens
With «Start automatically» on and «Connect on launch» off, a reboot or an update brings back the tunnel that was up
before it (the stored fact «a tunnel was left up», B-0672's card). So both switches promise that the VPN comes up at a
start, and the description «Starts with the device» does not say the first one connects at all.

## What should happen
The two switches answer two questions. «Start automatically» is when the app starts: with the device, and after an
update. «Connect on launch» is what it does when it starts: it connects, whether the user opened it, the device booted
or an update finished. With both on, the VPN comes up after a reboot and after an update; with «Connect on launch» off,
no system start of the app connects. Always-on VPN and the sticky restart connect as they do now.

## Decision, 2026-12-08 (the person)
The person rejected restoring the tunnel that was up: «Connect on launch» off with an expectation that the VPN comes
back reads wrong, and a description saying «brings the VPN back» would repeat the switch above it.
Weighed: right; two switches with overlapping promises leave a user unable to tell which to turn on, while two axes —
when the app starts, what it does then — never overlap and keep the approved copy true. The cost: «Start automatically»
alone has no visible effect, and after an update the VPN comes back only with both on; the update window then says it
stops during the install, with the path to the setting. WireGuard's «Restore on boot» is the other model, and this
client does not take it.

## Card
Goal: a boot or a replaced package connects exactly when «Connect on launch» is on (and the plugin's receivers are on,
which «Start automatically» sets); the stored «tunnel was left up» goes.
Out of scope: the copy, the frames and the plugin, which stay as they are; Windows.
Domains: platform — the system-start handler's table (`lib/app/system_start.dart`); data — the `tunnelLeftUp` column
and `ActiveConnection`'s writes of it (a schema step to v48 that drops it); app-ui — `system_start_readiness.dart`
folds `startRestoresTunnel` and `everyStartConnects` into one value, and the update window's lines read it.
Contract: none new; the handler keeps `VpnSystemStart` as the plugin sends it.
Design: K51 (GM4–GM7, TV160, TV161) as approved; which line shows changes, the lines do not.
Copy: none.
Flows: the reboot and update walk on the Pixel and on MIUI after the merge.
Done when: the handler's table tests (reason × the two switches × no server × a tunnel already up) pass; the schema
step has its dump, generated test schema and steps, and the migration test covers v47 → v48; the update window's
tests cover both-on and «Connect on launch» off; `flutter analyze` clean; areas `--check`; `docs/map/data.md` and
`docs/map/vpn.md` no longer describe the fact.
Base: oss at the commit that files this card.

## Walk, 2026-12-08
On the Redmi (MIUI 14, Android 13), by the coordinator over adb, the PIN typed after each reboot:
- MIUI's Autostart off, both switches on: MIUI discarded the boot broadcast (`am_broadcast_discard_app`), no VPN.
- Autostart on (from MIUI's own switch), both on, the VPN off: the receiver ran 31 s after unlock, the tunnel 4 s later.
- «Connect on launch» off, the VPN on: the start was declined, the service stopped, no notification left.
- Updated over with «Connect on launch» off and the VPN on: no VPN; with it on and the VPN off: the VPN came up 4 s
  after the install.
- Opening the app with «Connect on launch» on connected it.

On the TV stick (Android TV 10), by `qa` with Marionette, no unlock: the rows read as TV158 and TV159; both on, the VPN
off: the receiver at boot +33 s, the tunnel at +68 s; «Connect on launch» off, the VPN on: declined at +58 s, no VPN.
MIUI's extra steps are B-0690. The stick's AmneziaWG server carried no traffic that day on any connect: the server had changed its
address, and the devices hold the old config.
