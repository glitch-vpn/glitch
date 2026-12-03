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

## Card
Goal: while the desktop window is not seen (hidden to the tray, minimised), the interface schedules no
frames and runs no animation; shown again it draws at once in the current state. The VPN, the tray, the
notifications and the core are untouched.
Out of scope: the logo's and the mascot's own drawing (B-0638, closed); the phone and the TV, whose systems
already stop drawing in the background; what closing the window does (B-0147).
Domains: platform — the window's visibility (`lib/app/desktop_window.dart`, `window_manager`'s events, what
the Windows embedder reports as `AppLifecycleState`); app-ui — one place at the root that stops tickers and
frame-driven timers while hidden (a `TickerMode` over the app, and the timers that tick a clock on screen).
Contract: one provider or listenable of «the window is seen», read by the root; no check in each widget.
Design: none.
Copy: none.
Flows: the desktop tray sections `dart run tool/areas.dart --files <changed files>` names.
Done when: tests show tickers off while hidden or minimised and on after show or restore; the named tests
pass; `flutter analyze` clean; `tool/merge_task.dart <branch> --dry-run` passes; walked on Windows: hidden
to the tray and minimised, the process's CPU falls to near idle and the frame timeline shows no frames;
shown again, the window draws the current state at once (connected, a recording's clock, the logo moving).
Base: oss at bcdf53aa0

## Done
eb926fd5d — `windowSeenProvider` (window_manager's hide, show, minimize and restore, and the lifecycle where a platform reports hidden) drives one `TickerMode` at the app's root; the recording's clock redraws on return. The Windows embedder reports no lifecycle change on hide and only `inactive` on minimise. Debug run on Windows: hidden 241 → 0 frames a second, minimised 117 → 0, CPU to zero; shown again it draws at once.

## Cost
- fullstack, Sonnet: 151k tokens, 90 tool calls, 35 min; the coordinator read the diff.
