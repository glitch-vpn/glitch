# B-0451: A drawer narrows every simple-shell screen, not only the home

Domain: app-ui, design
Kind: defect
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

## Decision

The person, 2026-11-14: the content moving left beside an opening drawer belongs to the simple shell's
home page only. On every other screen nothing narrows or moves: the drawer lies over the page. That also
leaves Standard's segments the page's full width, so they stand whole.

## Card
Goal: In the simple desktop shell, a drawer narrows and slides the body only on the home page; on every other screen it lies over the page.
Out of scope: the advanced shell (it does not narrow); the phone.
Domains: app-ui — `lib/app/shell/glitch_shell.dart` (`_DrawerStrip`, the drawer progress from B-0442) and how it knows the home page is showing.
Contract: none
Design: F12 and the simple shell's frames; the home frames keep their slide (B-0442).
Copy: none
Flows: the simple shell on Windows: a drawer on the home page (slides) and on Settings (lies over), walked after the merge.
Done when: a widget test: the home body narrows with the drawer and a settings body keeps its width with a drawer open; the B-0442 test still passes; `settings_overflow_test.dart`'s drawer case reflects the full width; analyzer clean; goldens redrawn only where a non-home simple frame with a drawer moved.
Base: oss at the brief

## Done

036b6b04: in the simple shell the drawer strip narrows only the home; every other page stays whole under the drawer. Walked at ec1a318b on the phone and Windows, 2026-11-15.
