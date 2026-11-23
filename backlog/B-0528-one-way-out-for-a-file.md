# B-0528: A file leaves the app two ways, and the routing export leaves its copy in the cache

Domain: app-ui, platform
Kind: debt
Weight: gets in the way
Found: 2026-11-23, a review of duplicated mechanisms, weighed against the next changes on the board
Related: B-0527

## What happens

`lib/features/diagnostics/application/report_files.dart:27-104` (`ReportFiles`, `clearSharedReports`) and `lib/features/settings/application/profile_files.dart:23-53` (`ProfileFiles.save`) each write a document out through `file_selector` and `share_plus`. They have drifted: 58e9e7f1 stopped a shared report leaving its copy in the cache (`share_plus` never deletes what it writes from `XFile.fromData`), but `ProfileFiles.save` still shares `XFile.fromData` on the phone, so every exported routing group stays in the cache; and on Android a report can be saved through the document picker while a profile can only be shared. The incoming side is already one helper (`pickTextFile`).

## What should happen

One way out, beside `picked_text_file.dart` (save where the user picks, or share), its folder emptied at start; `ReportFiles` goes, `ProfileFiles` keeps `pick()` and uses it. Whether the phone's Export also offers Save is the person's call.

## Notes

The next changes that hit both copies: B-0473 sends a report to another device as a third way out; B-0512 writes logs to a file. About 5 files, ±90 lines.
