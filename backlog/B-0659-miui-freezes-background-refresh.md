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

## Investigation, 2026-12-05 (Cursor, GPT-6.2 Sol)
The title's cause is not shown. A forced `cmd jobscheduler run -f` wakes WorkManager's system job, and WorkManager
checks its own schedule: the work was not due, so it called `jobFinished` within 40–52 ms without starting
`BackgroundRefreshWorker`, and SmartPower hibernated the process only after that. A battery-optimisation exemption
changed nothing; with the VPN connected the process was not hibernated, and the work was still deferred. So the
forced-job walk does not test the worker on any device unless WorkManager also deems it due (the stick happened to).
Seen and worth its own look: WorkManager's persisted next run was about 16 hours ahead for an hourly periodic job —
a backoff after failed runs, or the schedule reset when the work is enqueued again (policy UPDATE). Notes and log
lines: the session scratchpad's `b0659/report.md`. Next: a debug-only trigger that enqueues the worker as one-time
work now, so walks test it regardless of the schedule; then read the 16-hour schedule's cause, on MIUI and stock
Android. No prompt to the user before a failure is shown with the worker actually running.

## Done, 2026-12-05 — not a defect
With the debug trigger (`RUN_BACKGROUND_REFRESH`, 2f6248ecd) running the worker as one-time work, walk 5 saw it run
and post on the phone in the background (MIUI woke the process for the broadcast and hibernated it after the
worker's SUCCESS), on the phone with the VPN connected, and on the stick. The earlier failure was the forced-job
walk never reaching the worker. The 16-hour schedule came from work enqueued under a clock that had been moved
forward; guarding against that is B-0660.
