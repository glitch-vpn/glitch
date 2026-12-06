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

## Notes
Whether Always-on VPN brings it back despite the refusal: the walk's second run (B-0149's card).
