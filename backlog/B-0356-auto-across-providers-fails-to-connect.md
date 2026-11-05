# B-0356: Auto across all providers fails to connect on the phone

Domain: vpn, app-ui
Kind: defect
Weight: blocks a release
Found: 2026-11-05, the B-0152 walk on d3c7fce1 (debug build at oss 1b15fc3a + the always-on fix)
Related: B-0255, B-0152

## What happens

With the stored selection «Авто» across all providers, a connect — from the home or from an always-on
start — brings the tun up and about 30 ms later the service gets `ACTION_FINALIZE`; the home shows
«Ошибка». Selecting a single server (Germany|jarbradul) connects normally. On a system start the
failure is silent: `onVpnSystemStart` ignores the `Result` of `connectStoredSelection()`, so the decline
leaves no log line naming the failure.

## What should happen

Auto across all providers connects; a failed system-start connect logs its failure kind (no raw store
error, no link, no address — `docs/map/data.md`, *The encrypted database*).

## How to see it

On d3c7fce1, `app.glitch.vpn.debug`: choose Auto across all providers on the home, connect, and follow
`adb logcat --pid=$(adb shell pidof app.glitch.vpn.debug)`.
