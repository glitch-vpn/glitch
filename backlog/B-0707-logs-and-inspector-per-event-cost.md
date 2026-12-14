# B-0707: A log line or a connection costs one entry, not the whole list

Domain: app-ui
Kind: defect
Weight: gets in the way
Found: 2026-12-11, B-0169's sweep of the UI isolate
Related: B-0169, B-0545

## What happens

- `LogsController._appendCoreLine` (`lib/features/connection_info/application/logs_controller.dart:146`) copies the
  whole list (up to 2 000 lines) for every core line, and `_publish` re-merges it with the start lines (`:167`).
  `LogsState.visible` (`:41`) lowercases every line on every read while a search is typed; the TV reads it three times
  per build (`tv_logs_screen.dart:75`, `:86`, `:132`) and builds two 2 000-entry maps per build (`tv_lazy_list.dart:20`,
  `:82`). `LogsToolbar` watches the whole state (`logs_view.dart:213`).
- `InspectorRecording._hear` (`inspector_recording.dart:138`) copies up to 2 000 records per connection, while
  recording, with the screen closed too. `InspectorState.visible` (`inspector_controller.dart:64`) lowercases every host
  on every read, an empty query included. Each named-target row scans every stored server through
  `InspectorTargets.of` (`inspector_controller.dart:150`), re-run on every store emission.

The core's events arrive on the UI isolate, so this stays there and is made cheap rather than moved.

## What should happen

An event appends to a bounded buffer and the view publishes at most once a frame; the filtered view is computed once
per change of the records or the query; a target is found by id.

## Card

Goal: Logs and the Inspector stay smooth at debug level and under heavy traffic, on the phone and the TV.
Out of scope: the lists' widgets (already lazy); the held-arrow defect (B-0545).
Domains:
- app-ui — 1. A ring buffer for the core lines and the records, publishing once per frame. 2. `visible` memoised by
  (buffer version, query, filters), with the empty query returning the buffer itself. 3. `InspectorTargets` holds a
  map by id. 4. `LogsToolbar` and the TV screens read only what they draw.
Contract: none.
Design: none. Copy: none.
Flows: the Logs and Inspector sections `dart run tool/areas.dart --files` names.
Done when: the logs and inspector tests pass; a test feeds 10 000 lines and shows the state holds the last 2 000 in
order and the widgets rebuilt once per pumped frame; `report.md` holds the time to take 10 000 lines before and after.
Base: oss at the time of launch

## Done

The pull request for `b0707`, 14 Dec 2026. A log line or a connection writes one slot of a ring and asks for one frame;
the list the screens draw is copied once per frame, a paused search keeps its lines, a closed screen cancels its pending
frame, and the toolbar and the television's chrome rebuild only for what they draw. 10 000 events then one frame, same
harness: the Logs 496 → 75 ms, the Inspector 415 → 228 ms. Not measured on the phone or the TV.

## Cost

- builder: Grok 4.7 high in Cursor, two rounds.
- reviewer: domain review in agy (Gemini 4 Neon High), three should-fix and two nits, all fixed; the coordinator read the
  second round's code.
