# B-0387: The About section's engine versions do not fit their rows

Domain: app-ui
Kind: defect
Weight: gets in the way
Found: 2026-11-11, the person on the phone, `lib/features/settings/presentation/about_tab.dart`
Related: none

## What happens
The core reports each engine's version as its Go module version: Xray-Core as a pseudo-version such as
`v1.260327.1-0.20261021115930-1b1647cd9ddf`, Mihomo as `v1.19.33` or an alpha pseudo-version. The About
row held the name, `ver. …` and the copy button on one line, so the long version overflowed.

## What should happen
The version is the row's second line under the name, wrapping at its tokens and never cut or shortened,
with the copy button on the name's line (F19's value row). Copy takes the full string.

## How to see it
Settings › About on the phone, or the About tab on either desktop shell, with an engine that reports a
pseudo-version.

## Evidence
`libglitchcore` `go.mod`, stamped by its `Makefile` (~84) and `internal/core/api.go`. The goldens in
`test/golden/about_golden_test.dart` drew made-up short versions (`1.260204.0`, `1.19.15`) and never showed it.

## Notes
The pages' K20 and NM2 drew one line per version and no versions on the phone at all.

## Card
Pages first (K20, NM2), then the app on both shells; the goldens and widget tests draw real-shaped versions.

2026-11-11, the person: the About list shows only the version itself under each name, no «ver.» / «Версия» word before it; the block is already «About». A missing version stays «—».
