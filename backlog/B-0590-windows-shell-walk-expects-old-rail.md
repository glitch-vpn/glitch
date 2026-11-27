# B-0590: The Windows shell walkthrough expects an older rail and Info in simple mode

Domain: repo, app-ui
Kind: debt
Weight: cosmetic
Found: 2026-11-27, the B-0587 Windows walk, `docs/qa/agent-flows.md` AF-01/shells
Related: B-0587

## What happens

AF-01/shells asks for screenshots of Info in both Windows shells and expects a 76-wide rail.
The simple shell offers Home and Settings. The rail is 56 wide in both modes.

## What should happen

The walkthrough uses the shell's current frame and rail from K2 and checks Info in advanced mode.

## Evidence

The B-0587 live window measured 744 × 730 in simple mode and 1180 × 730 in advanced mode.
The rail occupied 56 logical pixels in both. Info was available in the advanced rail.
These dimensions match `docs/map/app-ui.md` and `design/cross-platform/cards/K2-rail.jsx`.
