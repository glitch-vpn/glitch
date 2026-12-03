# B-0644: The desktop app keeps drawing while its window is hidden or minimised

Domain: platform, app-ui
Kind: defect
Weight: gets in the way
Found: 2026-12-03, the person, after B-0638's measurements
Related: B-0638, B-0075, B-0147

## What happens

On Windows the app hides its window to the tray (`hideWindow`, `lib/app/desktop_window.dart`) or is
minimised, and Flutter goes on running the interface: the logo's and the mascot's tickers, the clocks and
every animation keep asking for frames, so a hidden app spends CPU on pictures nobody sees. On the phone this
does not happen: the system unloads the interface and draws nothing in the background.

## What should happen

The person, 2026-12-03: «Мы впн, а не игра которую надо держать активной». While the window is not seen —
hidden to the tray, minimised, or covered on a platform that says so — the app draws nothing and runs no
animation; the VPN, the tray, the notifications and the core go on. Shown again, the window draws at once in
the current state. One mechanism for every desktop (Windows now; Linux and macOS when they join), not a
check in each animated widget.

## How to see it

Windows, debug or profile: hide the window to the tray (or minimise it) and watch the process's CPU in the
Task Manager, or the frame timeline: frames keep coming.

## Notes

Not a change to the logo or the mascot (the person: no optimisation there). Candidates: the window's
visibility from `window_manager` (hide, show, minimize, restore events) driving a `TickerMode` around the app
and stopping frame scheduling; whether the Windows embedder reports `AppLifecycleState.hidden` on hide and on
minimise. Things that read the clock on a timer rather than a ticker (a recording's countdown, a
subscription's time left) need the same pause or must not schedule frames while hidden.
