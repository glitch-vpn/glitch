# B-0672: On MIUI the VPN does not come back after an in-app update

Domain: platform
Kind: defect
Weight: gets in the way
Found: 2026-12-06, the walk `AF-02/self-update-reconnect` on the Redmi Note 10 Pro (MIUI V140), B-0149
Related: B-0149, B-0151, B-0659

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
