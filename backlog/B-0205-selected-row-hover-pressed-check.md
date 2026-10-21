# B-0205: A selected row's hover and pressed do not follow PICKED, and it has no check

Domain: app-ui
Kind: debt
Weight: cosmetic
Found: 2026-10-21, B-0018's builder, `GlitchSurface` and `server_row.dart`
Related: B-0018, B-0118
Milestone: B-0069 (M3)
Size: S

## What happens

A selected (green) row's hover and pressed fills are `colors.border`, where PICKED mixes the pointer's
tint into the green on hover and rings it in `strong-muted` when pressed. The trailing `check` in
`accent-green` on a selected server row is missing.

## What should happen

The selected row's states are PICKED's, and the selected server row carries its check.

## Done

846e855: A chosen row's hover and pressed mix the pointer's tint into the green, ringed in accent-green as rowLook draws; a chosen server row ends in a check (F5). Read by the coordinator against the card and its tests (no separate review: no high-risk area).
