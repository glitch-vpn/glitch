# B-0238: Settings section titles are drawn in the overline style without its capitals

Domain: app-ui
Kind: defect
Weight: cosmetic
Found: 2026-10-26, the build of the add stepper (B-0112); `settings_screen.dart` `_SectionLabel`
Related: B-0019
Milestone: B-0401 (M9)

## What happens

`_SectionLabel` draws a section title with the overline type role but in the case it is written in.

## What should happen

The overline role is set in capitals (`T.overline` on the pages; B-0019's type scale), and every
overline, Settings' included, draws through one place that applies it.

## Done

Already true on oss before M9: 07584315 draws every section caption through `GlitchSectionTitle`, which
upper-cases it (`test/core/ui/glitch_section_test.dart`).
