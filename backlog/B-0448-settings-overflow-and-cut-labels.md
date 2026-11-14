# B-0448: A settings row overflows in German, a provider toggle sits off its column, «Приоритет» is cut

Domain: app-ui
Kind: defect
Weight: gets in the way
Found: 2026-11-14, the M9 walk at 379b6def
Related: B-0434, B-0401

## What happens

- Windows: after switching the language to Deutsch, `flutter run` printed «A RenderFlex overflowed by 28
  pixels on the right». The widget is not known; the settings tab strip became a segmented control with
  a fixed item width in B-0434, and German tab labels are long.
- Standard Routing: the provider group's row toggle ends 4 px further right than the other toggles of
  its column (8 inside the surface instead of 12), on Windows and the phone.
- Standard Routing in Russian: the «Приоритет» label beside its two segments is cut to «Приор…».

## What should happen

No overflow in any of the six locales in any shell; every toggle of a column ends at the same inset;
a label beside a control is never cut — the control gives way, or the label takes its own line, as the
pages draw it.

## How to see it

Windows, Settings, Language Deutsch, then walk the settings tabs and pages (and Mode). Standard Routing
with a provider group. Standard Routing on the phone in Russian.

## Evidence

The walk's report; `w9_*.png` and `p_*.png` in the session scratchpad's `B-0401-qa/`.

## Notes

The overflow needs reproducing first: pump the settings pages and the tab strip in all six locales at
the shells' minimum widths.

## Done

8160d9a6..adbab5f1 and ee699839..b4035140: the provider toggle ends at its column's inset; the Priority row,
Standard's toolbar and the provider row's tag wrap rather than cut; the settings tab strip falls to icons
alone with tooltips when its labels do not fit; `GlitchSegmented` gives segments their natural width when
they fit; one `measureLineWidth` for every layout that chooses by fit; a guard test pumps the settings
pages, the tab strips and the drawer-narrowed body in six locales. The 28 px overflow was Standard's
toolbar beside the drawer, found live and fixed. Walked at b4035140 on Windows: no overflow anywhere; the
segments still cut beside the drawer in three locales went to B-0451 for a decision.
