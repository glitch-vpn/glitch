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

## Done

9a1e52f4 (K32 draws `<LogoText />`; `LogoText` lost its `still` option; the K32 rules and the design
skill's TV area say the mascot's cycle is the only motion of the focus at rest, not the only motion),
3fa207b6 (`tv_lead_head.dart`'s `GlitchAnimator` runs; `docs/map/app-ui.md` says the wordmark animates
on every home; `tv_home_idle_test.dart` pins one ticker at rest for the wordmark, a second for the
focused mascot's cycle, and none added by a running name while it waits, with its precondition
checked), ebf9fd7a (112 TV goldens, 28 subjects in four themes, changed only inside the wordmark's
line: the review's pixel diff of all 112 found every changed pixel in x 138–266, y 36–67; three runs
drew the same frames). Every commit analyzed and passed the areas check; the whole suite passed at
ebf9fd7a (6878 tests). Not walked on the stick yet: it goes with the TV fixes' walk.

## Cost

| Agent | Model, effort | Tokens | Tool calls | Minutes | Blocking findings |
|---|---|---|---|---|---|
| fullstack, three rounds | Sonnet, own | about 110k | 66 | 24 | 0 (two should-fix, four nits) |
| domain-reviewer | Opus, xhigh | 189k | 70 | 14 | — |
