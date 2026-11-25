# B-0560: A body swapped inside an open container gets no initial focus

Domain: app-ui
Kind: defect
Weight: cosmetic
Found: 2026-11-24, the domain review of B-0473's scanner run S2
Related: B-0473

## What happens

`GlitchInitialFocus` focuses its target only when it mounts. When a container's body is swapped while
it stays open, the new body gets no initial focus and the focus falls to the fallback node. Add
configuration's step-1 config field is focused when Add configuration opens, but not after ← from its
own scanner (AM34) or after ← from Send to TV. `LinkForm` works around this by requesting focus after
its first frame.

## What should happen

A swapped-in body takes its initial focus as a freshly opened one does, through one mechanism rather
than a request in each body.

## How to see it

Phone: Add configuration, tap QR beside Paste, then ←. The field is not focused and the keyboard does
not come up. The review's probes P8 and P9.

## Done

`GlitchInitialFocus` takes the container's `bodyKey`. When it changes, the container places the focus as it does
at open: at once if only the container itself had placed it, and otherwise when the old body lets go of it (a
sheet's body fades out first). `findFirstFocus` now ignores the current focus, since it returned the node already
holding it. Tests: `test/core/ui/glitch_initial_focus_swap_test.dart` (sheet and drawer, over a focused body and
over one with nothing to focus), and the focus checks after ← from the scanner (`qr_scanner_test.dart`) and from
Send to TV (`send_to_tv_test.dart`).

The focus a swap moves lands only on a node of the body (`GlitchContainerBody`), never on the footer's actions: a key
held on Connect would otherwise press the Send that replaced it. Where the body has nothing to focus, it stays on the
container's own node. A container held by a link from outside cannot take focus (`ExcludeFocus`), so it places it the
same way when the hold ends (`GlitchInputHeldScope`), and Esc closes a Receive from TV a link opened on the desktop.
Tests: `test/app/link_from_outside_focus_test.dart`.

A body names the node that starts its focus with `GlitchInitialFocusTarget`, and the container focuses it ahead of
the first node in traversal order wherever it places initial focus: at open, after a swap and after a hold ends.
`LinkForm` names Address, which sits below the Scan QR link, and no longer requests focus itself; a link from outside
that fills the open stepper's Send to TV on the phone ends on Address (`link_from_outside_focus_test.dart`).
