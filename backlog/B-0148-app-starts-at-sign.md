# B-0148: The app starts at sign-in

Domain: platform
Kind: debt
Weight: blocks a release
Found: 2026-10-20, the v1 implementation plan
Related: none, B-0697
Milestone: B-0075 (M11)
Depends on: B-0042
Size: S

## What happens

Nothing starts the app at sign-in.

## What should happen

A start at sign-in that works with the service and without it (UAC), ported from history and walked live
(UC-05).

2026-11-16, the person: a switch «Launch at system start» in Settings › Interface, off by default (B-0147).
On Android the person asks whether the same can be done; B-0474 holds what Android allows.

## Built, 2026-12-05
The Windows tray, closing to the tray with the one-time notice, quitting that stops the VPN through the service and
waits for its stop (also on Windows shutdown and sign-out), launch at sign-in with and without the service, and the
two switches in Settings › General merged at 7570d72d (Cursor's GPT-6.2 Sol, three rounds of Gemini review). Left:
the live walk (UC-05: tray clicks, the notice, sign-in, UAC on a machine without the service) and the core's own
stop when the app's pipe closes (libglitchcore).

The walk runs in the Windows virtual machine of B-0697, never on the host.
