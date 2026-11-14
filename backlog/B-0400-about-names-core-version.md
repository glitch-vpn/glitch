# B-0400: About names the core's own version beside the engines'

Domain: app-ui, copy, design
Kind: idea
Weight: cosmetic
Found: 2026-11-14, the person
Related: B-0074
Milestone: B-0401 (M9)

## What happens

About (K20, desktop and phone) shows the app's version and the engines' (Xray-Core, mihomo). Since
libglitchcore v0.2.17 the core reports its own release tag (`CoreVersions.core`, plugin v0.2.18), which
the diagnostics report writes; About does not show it.

## What should happen

The person, 2026-11-14: About shows a «Core» line, first in the engines' block, copied with the rest. It
fits the block as it stands — no wrap, no smaller type (`docs/map/copy.md`, *A translation fits the
design*); the design draws it first.

## How to see it

Settings → About, on the desktop and the phone.

## Evidence

`CoreVersions.core` in the pinned plugin; `lib/features/settings/presentation/about_tab.dart`.

## Notes

An older core answers null: the line is then left out, not drawn with a dash.

## Done

The rebased 990fed01: `aboutVersionEntries` orders app, Core, Xray-Core, Mihomo for the desktop tab and the
phone's section; the Core line is left out when the core answers null. The About goldens redrawn on every
shell.
