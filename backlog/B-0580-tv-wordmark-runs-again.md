# B-0580: The TV's wordmark runs its glitch again

Domain: app-ui, design
Kind: defect
Weight: cosmetic
Found: 2026-11-25, the person, after B-0578's measurement
Related: B-0575, B-0578, B-0579

## What happens

B-0575 stopped the GLITCH wordmark in the TV's lead column on every TV (`GlitchAnimator` with
`animate: false` in `lib/app/shell/tv_lead_head.dart`; `<LogoText still />` in K32, 975ade5e), on the
reading that it cost the stick a frame. B-0578 found that the cost is the stick's whole-page raster,
not the wordmark's drawing. The person, 2026-11-25: stopping it everywhere was a mistake; it runs again
on every TV now, and B-0579 decides later where it stands still.

## What should happen

The wordmark in the TV's lead column runs its glitch as the top bar's does on the phone, on every TV.

## How to see it

Home on the TV: the wordmark above the navigation pill.

## Card

Goal: The GLITCH wordmark in the TV's lead column runs its glitch again, on every TV.
Out of scope: choosing by the device's resources (B-0579); the mascot's frame cycle; the stick's
whole-page raster (B-0578); the running name's timers from B-0575, which stay.
Domains: app-ui — `tv_lead_head.dart` lets its `GlitchAnimator` run and its comment says only why it
is the top bar's wordmark and seed; design — K32's `TvLeadHead` draws `<LogoText />`, and the `still`
option of `LogoText` in `design/cross-platform/kit-shell.jsx` goes, having no other user.
Contract: none — the same `GlitchAnimator` the top bar runs.
Design: K32 (`design/cross-platform/cards/K32-tv-shell.jsx`), as it was before 975ade5e; then
`python -I tool/design/design_index.py`.
Copy: none.
Flows: AF-01/shells, AF-02/connect (walked later with the TV fixes).
Done when: `flutter analyze` clean; `dart run tool/areas.dart --check` passes; the tests
`dart run tool/areas.dart --files lib/app/shell/tv_lead_head.dart` lists pass;
`test/features/home/tv/tv_home_idle_test.dart` pins what is true now (the wordmark asks for frames at
rest, a running name waits on its timers between slides), not the old contract; goldens that moved are
looked at and redrawn only where the wordmark moved them.
Base: oss at 782d333a.
