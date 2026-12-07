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
Where the cut to about 115 lines happens — the app, Android's clipboard, or the keyboard or app the text is pasted
into — is not known; find it before choosing Copy's limit. Weighed (the person's proposal, Share as a file): right —
it is how clients of this kind export logs (v2rayNG, sing-box), it removes the binder limit and keeps the whole log,
and the targets people send logs to (a messenger, mail) take a file; the redaction must stay on the way to the file.
