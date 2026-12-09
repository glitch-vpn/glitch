# B-0042: The tray, autostart and the update check are not built

Domain: platform, release, app-ui
Kind: debt
Weight: blocks a release
Found: 2026-10-20, the restructure; nothing in `lib/` or `pubspec.yaml` provides them
Related: B-0009
Milestone: B-0075 (M11)
Depends on: B-0147
Size: M

## What happens

v1 ships on Windows with a tray and a start at sign-in, and both channels check GitHub Releases for a
newer version. None of the three exists: no tray, no autostart, no update check. Battery optimisation
on Android is not ported either.

## What should happen

The tray on Windows: connect, disconnect, show and quit, ported from git history deliberately and
rewired to tokens and Riverpod (`docs/map/platform.md`, *Ported from history*), once B-0147 settles what
closing the window does. Walked live (UC-05).

## Notes

Until the tray lands, closing the window quits the app (B-0009).

## Scope, 2026-10-20

This card is now the tray only. What closing the window does is B-0147, the start at sign-in B-0148,
the update check B-0149, and Android's battery-optimisation request B-0151.

## Built, 2026-12-05
The Windows tray, closing to the tray with the one-time notice, quitting that stops the VPN through the service and
waits for its stop (also on Windows shutdown and sign-out), launch at sign-in with and without the service, and the
two switches in Settings › General merged at 7570d72d (Cursor's GPT-6.2 Sol, three rounds of Gemini review). Left:
the live walk (UC-05: tray clicks, the notice, sign-in, UAC on a machine without the service) and the core's own
stop when the app's pipe closes (libglitchcore).
