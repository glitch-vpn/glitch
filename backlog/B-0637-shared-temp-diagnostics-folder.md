# B-0637: On the desktop the app empties a `diagnostics` folder in the system's shared temp

Domain: app-ui, platform
Kind: defect
Weight: blocks a release
Found: 2026-12-02, the B-0632 walk on Windows, `lib/features/diagnostics/application/report_files.dart:30`
Related: B-0528

## What happens

At every start (`lib/main.dart:41`) and before every share, `clearSharedReports` deletes
`<getTemporaryDirectory()>/diagnostics` recursively. On Android that is the app's own cache. On Windows
`getTemporaryDirectory()` is the user's shared `%TEMP%` (on Linux and macOS a shared temp too), so the app
deletes a generically named folder that may belong to another program. On the walk another process held it
open, and the app logged an unhandled `PathAccessException` at every start.

## What should happen

A shared report is written to, and cleared from, a folder only Glitch VPN owns on every platform; a
failure to clear it is not an unhandled error.

## How to see it

Windows, a debug build: create `%TEMP%\diagnostics\keep.txt`, start the app, and the folder is gone. Hold
a file in it open from another program and the start logs `PathAccessException`.

## Evidence

The walk's `run.log` and `run2.log` in the session scratchpad (`B-0632-qa`): the exception at each start,
from `clearSharedReports`, `report_files.dart:36`.

## Notes

B-0528 touches the same file for a different change. `getApplicationCacheDirectory()` or a folder named
for the app under temp are the obvious candidates; the share target must still be able to read the file.

## Card
Goal: a shared diagnostics report is written to, and cleared from, a folder only Glitch VPN owns on every
platform, and clearing it never throws out of `main`.
Out of scope: what B-0528 changes in the same file; Save, which writes where the user picks.
Domains: app-ui (diagnostics) — `lib/features/diagnostics/application/report_files.dart`
(`clearSharedReports`, `SystemReportFiles.share`) and the call in `lib/main.dart`.
Contract: none. One folder for shared reports, named in one place, read by both the clear and the share.
Design: none.
Copy: none.
Flows: the diagnostics share flow sections `dart run tool/areas.dart --files <changed files>` names.
Done when: a test shows the clear and the share use a folder the app owns (not `<temp>/diagnostics`), and
that a folder it cannot delete leaves the start unharmed; the named tests pass; `flutter analyze` clean;
`tool/merge_task.dart <branch> --dry-run` passes; walked on Windows (`%TEMP%\diagnostics\keep.txt`
survives a start; Share of a report still hands a file to the target) and on the phone (Share still
reaches a target).
Base: oss at the commit this card lands on

## Done
69a4a452e — shared reports live under `getApplicationCacheDirectory()/diagnostics`, the app's own folder on every platform (on Windows `%LOCALAPPDATA%\<company>\<product>`); a folder that cannot be emptied is left. Walked on Windows: `%TEMP%\diagnostics` kept its file through a start and a share.

## Cost
- fullstack, Sonnet: 122k tokens, 40 tool calls, 10 min; no review findings.
