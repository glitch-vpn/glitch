# B-0009: Land the shell model, the window sizing and the three-shell golden harness

Domain: app-ui, platform
Kind: debt
Weight: gets in the way
Found: 2026-10-20, the uncommitted work's analysis (W1, W16)
Related: B-0003, B-0020, B-0034, B-0035, B-0036

## What happens

The uncommitted work replaces the width-breakpoint `LayoutMode` with `ShellMode` — mobile 390×844,
desktop simple 900×730, desktop advanced 1180×730 — chosen by the user and persisted (B-0003's v8),
never by the window's width. `ShellModeScope` is an `InheritedWidget` above `MaterialApp`, read as
`context.shellMode`. The window opens at its shell's frame, uses the frame as size and minimum, draws
its own minimise and close as callbacks, and serialises its `window_manager` calls. The golden harness
gains `goldenShells` and `test/support/home_harness.dart`, so screens are drawn per shell.

## What should happen

Take the model, the scope, `shellModeProvider`, `window_sizer`, `desktop_window.dart`'s own controls and
the serialised resize, `goldenShells` and the home harness, with their tests. Leave the top bar's
mode toggler and its SIMPLE / PRO labels: the design puts the setting in Settings as «Standard /
Advanced» (B-0020).

Fix before landing:

- No drag area exists anywhere in `lib/` while the title bar is hidden, so the frameless window
  probably cannot be moved. Walk AF-01/window on a live run.
- `closeWindow()` calls `windowManager.close()`: decide what closing does — quit, or the tray — before
  it ships (B-0042).
- `lib/app/home_shell.dart` lines 82–87 state one comment twice.
- Five `core/ui` widgets read `context.shellMode` where the style guide's own rule says a kit widget
  takes its variant as a parameter: settle which holds before landing B-0011.

## Notes

The rules this carries are in `docs/map/app-ui.md`, *The shells*, and `docs/map/platform.md`,
*Windows*; the matrix is the `goldens` skill.

## Done

`cc80f33`, `771c070`, `8ccbbf5`, `36d2ed2`: `ShellMode` from the stored setting; the window at its shell's frame with its own controls and a drag area over the empty bar; close quits; resizes queued and recovering from a failure; the golden matrix by shell. Launched on Windows at scale 1.5, the client is 900×730 before the setting arrives.

## Cost

From the agents' notifications.

| Role | Model | Effort | Tokens | Tool calls | Minutes | Blocking findings |
|---|---|---|---|---|---|---|
| domain-dev | opus | medium | 428k | 270 | 43.6 | 0 |
| domain-reviewer | opus | high | 123k | 30 | 4.4 | 0 (3 should-fix, fixed) |
