# B-0159: Every dependency's licence is checked, and none phones home

Domain: release
Kind: debt
Weight: blocks a release
Found: 2026-10-20, the v1 implementation plan
Related: none
Milestone: B-0076 (M10)
Depends on: B-0024, B-0140, B-0146
Size: S

## What happens

The audit CLAUDE.md asks for has not been run over the whole tree.

## What should happen

Every entry of `pubspec.lock` and the plugin's native libraries checked for its licence and for traffic
of its own.

## Notes, 2026-11-16 (B-0158)

The app's licences list carries the core, its engines, Wintun, the fonts, the icons and the Flutter
packages, but not the engines' transitive Go modules, whose MIT and BSD notices must travel with copies.
The core's release generates one notices file for them (for instance with `go-licenses`), and the app
registers it as one more entry; checked here with the rest of the audit.
