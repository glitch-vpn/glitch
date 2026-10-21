# B-0054: A copy is confirmed by a toast, and the toast kinds are info, warning and danger

Domain: app-ui, copy
Kind: defect
Weight: cosmetic
Found: 20 Oct 2026, the person's answer on the UI-kit's F5 and F8; `lib/core/ui/glitch_toast.dart:11`
Related: B-0018, B-0051
Milestone: B-0069 (M3)
Depends on: B-0018
Size: S

## What happens

`GlitchToastType` is `info`, `warning` and `danger`. Three places confirm a copy with an info toast
saying "Copied": `advanced_main_body.dart:364`, `session_status_bar.dart:147`,
`desktop_settings.dart:274`.

## What should happen

A toast is one of three kinds by colour: `accent-green` for a success, `accent-yellow` for something
that needs attention, `danger` for an error (F8). Without an action it hides after 3s, and with one
after 5s; the action is the F1 secondary compact. A copy shows no toast: the copy icon turns into a
green check for 1s, then back (F1). The routing reconnect notice is a warning, and the undo after a rule
is deleted is a success (K16).

## How to see it

Copy a value on the About page or in the advanced servers table, and compare with F1 and K20.

## Notes

`copied` in the six locales is left with nothing to show once the icon carries the feedback: delete
the key. The toast and icon-button goldens move.

## Evidence

2026-10-21, B-0107: the toast messenger inserts one entry into the root overlay; a sheet or drawer pushed later stacks above it, where F9 puts toasts above containers.

## Done

97b7b6a: Toasts are success, warning or error (F8), with a compact secondary action, and sit above every container through a layer under the Navigator. The copy toasts and the `copied` key were already gone. Read by the coordinator against the card and its tests (no separate review: no high-risk area).
