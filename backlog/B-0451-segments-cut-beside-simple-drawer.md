# B-0451: Two-choice segments are cut when a drawer narrows the simple shell's settings

Domain: app-ui, design
Kind: decision
Weight: cosmetic
Found: 2026-11-14, the B-0448 walk at b4035140
Related: B-0448, B-0442

## What happens

The simple desktop shell narrows its body beside an open drawer (B-0442), so Settings → Routing
(Standard) with «Add rule» open leaves the page about 260 px. The toolbar wraps and the tab strip falls
to icons, but the two segments themselves cannot stand whole in 260 px in German («Alles über das V…»,
«Nur Ausgewählt…»), Russian («Только выбран…», and Priority's «Правила пров…») and Turkish.

## What should happen

A decision for the person. Options:
- a two-choice segmented control that does not fit stands as a short vertical list of the same choices
  (radio rows) at that width (recommended: no label is cut and nothing else moves);
- each segment's label takes two lines at that width;
- in the simple shell a drawer opened from Settings lies over the page instead of narrowing it.

## How to see it

Windows, simple shell, language Deutsch: Settings → Routing → «Regel hinzufügen».

## Evidence

`de_drawer.png`, `ru_drawer.png`, `tr_drawer.png` in the session scratchpad's `B-0448-qa/`.

## Notes

The frames: K16's Standard toolbar and Priority row, K14's segmented control.
