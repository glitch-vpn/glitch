# B-0692: The log says why the client connected by itself

Domain: app-ui, vpn
Kind: idea
Weight: gets in the way
Found: 2026-12-08, the person, after the VPN came up on the Pixel 9 with nobody pressing Connect
Related: B-0688, B-0682, B-0672

## What happens
On 8 Dec the person's Pixel connected by itself around 21:36, with «Start automatically» and «Connect on launch» on and
the VPN off. Neither Info › Logs nor logcat could say why: the app logs no line for an automatic connect, and logcat had
rolled past it within the hour, flooded by the tunnel notification's update every second. Android's service record
showed the service created from the foreground (`createdFromFg=true`) with no restart, and the process alive since
the morning, so it was a UI launch, not a sticky restart; whether «disconnected by hand» had been set was unknowable.

## What should happen
Every automatic connect writes one Info line to the log with its reason — «connect on launch», or a system start:
boot, update, restart, always-on — and every automatic start that declines writes one with why: disconnected by hand,
no server, a tunnel already up, «Connect on launch» off.

## Notes
The person chose to watch for a repeat rather than dig further (2026-12-08). The same day they asked for the network
change and each reset in the log at Info (B-0682); this is the app's half of the same need.

## Decision, 2026-12-09 (the person)
The coordinator's option A: the app keeps its last 20 automatic starts — when, what started it, and whether it connected
or why it declined — and Info › Logs shows them at every level, Off included, merged by time with the core's lines.
Weighed: right; the log level is Off at every launch (`docs/map/vpn.md`, `VpnService.setLogLevel`), so an ordinary Info
line would not have been there on 8 Dec, and only a record kept apart from the level answers «why did it connect by
itself». Clients of this kind log no such reason at all (v2rayNG; Hiddify logs from warning up), so this goes further
than they do, for the cost of a small table and a schema step. The lines name a reason and a kind, never an address or
a server, so they leave through Share as they are. They are English like the core's lines, not slang keys: the log is
the engine's language, and a line in the reader's locale beside English ones would read as two logs.

## Card
Goal: Info › Logs says, at any level, each time the client connected by itself and why, and each time an automatic
start declined and why.
Out of scope: the diagnostics report's log (it takes the core's lines at Debug); a setting to turn the record off;
logging a connect the user pressed.
Domains: data — a table of the last 20 automatic starts and its repository; app — the two decision points write one
record each; app-ui — the logs controller merges the records into the lines it shows.
Contract: none other code depends on beyond this card; one run builds all three.
Design: K23 and its frames IM2, IP1, IP2 draw a record as any Info line (time, `info`, the text); nothing new is drawn.
The pages' note that the list is empty at Off goes back to the design after the merge (`docs/map/design.md`).
Copy: none; the lines are English, as the decision says:
- connected: `connected by itself: <trigger>`, the trigger one of `connect on launch`, `boot`, `app update`,
  `service restart`, `always-on`;
- declined: `did not connect by itself (<trigger>): <reason>`, the reason one of `disconnected by hand`, `no server`,
  `a tunnel already up`, `Connect on launch is off`, or `the connect failed: <failure kind>`.
A UI launch writes a record only when Connect on launch is on; every system start writes one.
Flows: none names the logs view's content; the walk is a cold start on the phone with Connect on launch on, then Info ›
Logs at Off.
Done when: the schema steps (AGENTS.md, *A build does not run what it did not generate*) with `schemaVersion` bumped and
the migration test passing; tests for each record written by `connectNotedLaunch` and `_onVpnSystemStart`
(`lib/app/ui_launch.dart`, `lib/app/system_start.dart`), the cap of 20, the merge by time in `LogsController` at Off and
after Clear, and Share carrying them; `flutter analyze` clean; `dart run tool/merge_task.dart <branch> --dry-run
--no-tests` passes.
Base: oss at 8851aa946.

## Done
Pull request #4, merged 2026-12-09: the `automatic_starts` table (schema 49, the newest 20, times to the millisecond),
one record for each automatic connect or decline from the UI launch and every system start, shown in Info › Logs at
every level and hidden after Clear by the newest line it removed; one decision function for both paths. Reviewed by
Claude (five should-fix findings, all fixed with a failing test first); CI green. Not walked on a device yet.

## Cost
Grok 4.7 in Cursor, three rounds (the first stopped for memory); one Claude reviewer.
