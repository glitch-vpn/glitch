# B-0659: On MIUI the background refresh's process is frozen before it fetches

Domain: platform
Kind: defect
Weight: gets in the way
Found: 2026-12-05, walk 4 of B-0651 (Cursor's Grok, the fake provider), phone d3c7fce1 (Redmi Note 10 Pro, MIUI V140)
Related: B-0651, B-0652

## What happens
With the app in the background, a forced run of `BackgroundRefreshWorker` (`cmd jobscheduler run -f`) starts the app's
process, WorkManager initialises, and MIUI SmartPower moves the process to the background before any Flutter line is
logged: the headless engine never runs, nothing is fetched, and no notice is posted. Notifications are not blocked
(app importance default, the announcements channel low, not off). Opening the app then fetches in the foreground and
shows the toast and the centre card. The same forced run on the TV stick (Android TV 10) fetched and posted.

## What should happen
The background refresh fetches and posts on MIUI as on stock Android, or the app tells the user what MIUI needs (a
battery-saver exemption, autostart) the way other VPN clients do.

## How to see it
`docs/qa/fake-provider.md`: point the phone at the fake provider, add `/sub/announce/markdown`, background the app,
change the announcement through `/control`, force the job, and read `logcat` and `dumpsys notification --noredact`.

## Evidence
Walk 4 notes and logs: the session scratchpad's `agy-qa/walk4/` (`report.md`, `phone-log.txt`, `phone-perm.txt`).

## Notes
Not yet known whether a scheduled (unforced) run survives, whether the standby bucket matters (the stick's was 50),
or whether an exemption from MIUI's battery saver lets the engine start. The `android-device` skill's MIUI section is
the place for what is found.
