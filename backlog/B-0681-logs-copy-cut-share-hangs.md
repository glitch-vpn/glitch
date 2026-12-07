# B-0681: Logs' Copy hands over about 115 lines, and Share of a full buffer hangs the app

Domain: app-ui, platform
Kind: defect
Weight: blocks a release
Found: 2026-12-07, the person, walking B-0678 on a Pixel 9 (Android 17), debug build of `603a0c875`
Related: B-0073, B-0140, B-0399, B-0678

## What happens
Info › Logs › Share opens the share sheet over every visible line (up to `VpnService.logCapacity`, 2000). Copy there
puts about 115 lines on the clipboard, the oldest first, so the newest — the ones a user wants to send — are lost.
Share with a full buffer hangs the app. The person's three pastes of a full buffer each ended mid-line after 115–150
lines, all starting at the oldest line kept.

## What should happen
Share hands over the whole log as a file (the person, 2026-12-07), through the system's share sheet, the way the
diagnostics report already does (`lib/features/diagnostics/application/report_files.dart`, `XFile` through
`share_plus`). Copy hands over what the clipboard holds reliably, keeping the newest lines, and says how many it took.
Nothing on the way builds or lays out the whole text on the UI thread. The Routing Inspector's Share and Copy (the same
`record_share.dart`, `inspectorCapacity` 2000) follow the same rule.

## How to see it
Connect, let Info › Logs fill at Debug (a minute of browsing fills 2000 lines), open Share, press Copy and paste the
clipboard into a text editor; press Share and pick any target.

## Evidence
Copy and Share take one string: `LogsController.shareSnapshot` joins every visible line through the redactor
(`logs_controller.dart:144-150`, `shareText` in `record_redaction.dart:447`). Share passes it as intent text
(`text_sharer.dart`, `ShareParams(text:)`), which crosses the binder whole — a transaction is limited to about 1 MB,
and 2000 lines are several hundred KB of UTF-16. The sheet also lays out the whole string in its preview
(`GlitchRecordPreview(text: text)`, `record_share.dart`). Copy calls `Clipboard.setData` with the same string.

## Notes
A widget test handed `Clipboard.setData` every line of a 2000-line buffer of about 200 characters each. The app does
not cut at about 115 lines. The pastes ended mid-line after 115–150 lines, so the cut is downstream: Android's binder
transaction is about 1 MB and the clipboard string is UTF-16, and a paste target may keep less. Copy's limit is
`clipboardCopyByteLimit`, 64 KB of UTF-8, whole lines only, newest kept. Weighed (the person's proposal, Share as a file): right —
it is how clients of this kind export logs (v2rayNG, sing-box), it removes the binder limit and keeps the whole log,
and the targets people send logs to (a messenger, mail) take a file; the redaction must stay on the way to the file.

## Card
Goal: Info › Logs › Share hands over the whole visible log as a UTF-8 `.txt` file through the system's share sheet,
redacted line by line as today; Copy puts on the clipboard the newest lines that fit a limit the clipboard holds
reliably; neither hangs the app with a full buffer (2000 lines). The Routing Inspector's Share and Copy do the same.
Out of scope: what the redactor hides (B-0140, B-0399), the sheet's layout, Save to a chosen folder (the diagnostics
report has it; logs do not need it now).
Domains: app-ui (the share sheet's two actions), platform (the file handed to the share sheet).
Contract: one mechanism — the diagnostics report's file share (`report_files.dart`: a file written under the app's
cache in a folder of its own, cleared before each share, handed as `XFile` with its MIME type). The text is built off
the UI thread where it is large. Copy keeps the newest lines, whole lines only, under one named limit, chosen from where
the cut to about 115 lines happens: find it first (does `Clipboard.setData` receive every line? measure on a device),
and write what was found in the report and the card.
Design: none; the sheet's frames stay. Copy: none — Copy confirms as it does now.
Flows: from `dart run tool/areas.dart --files` on the changed paths.
Done when: tests that Share writes every visible line to the file through the redactor and hands the file over, that
Copy keeps the newest lines under the limit, and that neither runs the join on the UI thread for a full buffer; the
area tests and `flutter analyze` pass; the cut's cause is named with its evidence.
Base: oss at `2bdc3046a`.
Weighed (the coordinator on Copy): a clipboard is for a few lines, not a 2000-line log — Share as a file carries the
whole one; keeping the newest lines is right because a log is read from its end, and Copy saying nothing new avoids a
string for a corner case, since Share is where a whole log goes.

## Done
`a6ff28d8c..1ad669294` on oss, merged 2026-12-07. Info › Logs and the Routing Inspector hand a share over as a UTF-8
`.txt` file (`glitch-logs-<UTC>.txt`, `glitch-routes-<UTC>.txt`) through `lib/core/utils/share_cache.dart`, which
the diagnostics report uses too; every line is redacted on the way, as before. Copy keeps the newest whole lines
within 64 KB of UTF-8 (`clipboardCopyByteLimit`) and stays off when the newest line alone does not fit. A full buffer
is joined and trimmed on another isolate; the preview is redacted once per sheet open; a second Share while one is
handed over is ignored. The cut to about 115 lines was not the app's: a test showed `Clipboard.setData` receiving
all 2000 lines, and the person's pastes stopped mid-line at 23–30 KB, the size this chat's paste keeps.
Left: redacting a full buffer off the UI thread (the redactor does not cross an isolate today).

## Cost
fullstack (Grok 4.7 in Cursor), two rounds; domain-reviewer (Gemini 4 Neon High in agy), a review and a recheck; the
coordinator's two fixes after the recheck.
