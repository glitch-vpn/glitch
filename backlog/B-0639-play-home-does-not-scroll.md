# B-0639: Home with Play throws the list back to the top while it is scrolled

Domain: app-ui
Kind: defect
Weight: gets in the way
Found: 2026-12-03, the person, on the phone (`app.glitch.vpn.debug`, a debug build of f76add8df)
Related: B-0605

## What happens

With Home style «List» (Home with Play, K42) on the phone, dragging the server list on Home moves it, and
it is brought back to the top (the person: «я пытаюсь листать, а он меня вверх возвращает»). Not checked
on the desktop.

## What should happen

The list stays where the person scrolled it, under a finger, a wheel and a trackpad, until they scroll it
again.

## How to see it

Phone, Settings › Home style › List, a provider with more servers than the screen holds; scroll the list
down on Home and let go.

## Card
Goal: Home with Play's list stays where it is scrolled, under a finger, a wheel and a trackpad.
Out of scope: anything else on K42.
Domains: app-ui — `lib/app/play_home.dart` and what it composes.
Contract: none.
Design: K42 as drawn.
Copy: none.
Flows: the sections `dart run tool/areas.dart --files <changed files>` names.
Done when: a widget test drags the list with a touch pointer, lets time pass (pings, the clock, live
updates) and finds it still scrolled (it fails before the fix), the same with a mouse wheel on the desktop
layout; named tests pass; `flutter analyze` clean;
`tool/merge_task.dart <branch> --dry-run` passes.
Base: oss at 5495363f0

## Done
bc9a3740d — the country strip brought the marked country into view with `Scrollable.ensureVisible`, which scrolls every ancestor, so Home's own list went back to the top; the strip now scrolls only itself. A test drags the list and lets the updates run.

## Cost
- fullstack, Sonnet: 133k tokens, 65 tool calls, 30 min; no review findings.
