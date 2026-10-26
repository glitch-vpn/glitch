# B-0052: The connected mascot is drawn in `fg` in the light themes too

Domain: app-ui
Kind: defect
Weight: cosmetic
Found: 20 Oct 2026, the person's answer on the UI-kit's F4; `lib/core/ui/connect_button.dart:84-85`
Related: B-0018
Milestone: B-0071 (M5)
Depends on: B-0018
Size: M

## What happens

`ConnectButton` paints the connected mascot in `colors.fg` in every theme.

## What should happen

F4 sets it per theme, through `--mascot-connected-fill`, `--mascot-connected-ring` and
`--mascot-connected-art`: in `DarkTheme` the glitch layer alone, in `fg`; in the three light themes a
dog in `accent-bg-green` with a 1px `accent-green` outline under the live glitch layer. Frame SS2 shows
both.

## How to see it

Connect in Light Neutral and compare with SS2 in light-neutral (`tool/design/shot.ps1 -Query
"screen=SS2&w=900&h=730&r=16&theme=light-neutral"`).

## Notes

The three variables are derived from tokens on the pages, not tokens of their own; whether they become
theme fields or stay in the widget is the builder's call against `docs/map/app-ui.md`, *Tokens, never
literals*. The connect-button goldens move in the light themes.

## Scope, 2026-10-20

It also draws K9, the line under the mascot, in its four states.

## Done

bac0f71, 3679f33: K9 under the mascot (status, the live node by `liveNode()`, the phone's timer and traffic), `_ConnectionInfo` and `ConnectionInfoPanel` deleted, the gallery draws the real select-server button, Details addresses copy through the F1 icon button, the connected mascot in each theme as the pages draw it. Not walked live. Left: B-0254.
