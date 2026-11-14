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
