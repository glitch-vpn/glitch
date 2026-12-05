# B-0062: The window's size depends on a window_manager check that is named backwards

Domain: platform
Kind: debt
Weight: cosmetic
Found: 2026-10-20, B-0009
Related: B-0009
Milestone: B-0075 (M11)
Size: S

## What happens

In `window_manager` 0.5.1, `IsWindows11OrGreater()` returns `dwBuild < 22000`
(`window_manager_plugin.cpp:31`). So the plugin takes its 1 px off the top of the client on Windows 11,
not on Windows 10. `lib/app/desktop_window.dart` mirrors that to hold the client at the shell's frame.

## What should happen

When `window_manager` is upgraded, re-read its `WM_NCCALCSIZE` handler before trusting
`desktop_window.dart`'s border, since a fixed check moves the client by a pixel. Report it upstream,
with the line.

## Scope, 2026-10-20

On the next `window_manager` bump.

## Done, 2026-12-05 — compensated, upstream
Checked by Cursor's Grok: the defect is window_manager's own (0.5.2, unchanged from 0.5.1): `IsWindows11OrGreater`
returns `dwBuild < 22000` (`window_manager_plugin.cpp:31`), and its `WM_NCCALCSIZE` adds 1 px to the top on Windows 10
rather than 11 (line 173). `lib/app/desktop_window.dart:29` and `:72` already compensate (border 8, top inset 1 when the
build is at least 22000), and the runner does not handle `WM_NCCALCSIZE` itself. Nothing to change here; if a later
window_manager fixes its check, the app's top inset would double and goes with that upgrade.
