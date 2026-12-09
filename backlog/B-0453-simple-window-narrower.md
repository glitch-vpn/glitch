# B-0453: The simple window could be narrower now that settings stand in one left column

Domain: app-ui, design
Kind: idea
Weight: cosmetic
Found: 2026-11-14, the person, after B-0434
Related: B-0434, B-0442, B-0451

## What happens

The simple desktop window is 900 × 730 (`ShellMode.desktopSimple.frame`, the pages' simple frame). Since
B-0434 the settings stand in a 640 column at the left, so settings need about 744 (56 rail + 24 + 640 +
24) and leave about 150 empty on the right.

## What should happen

The simple window is as narrow as its screens allow without cutting anything: measure the narrowest width
at which every simple screen holds — the home with and without the servers drawer (the drawer is 364 and
narrows the home's body, so 744 would leave about 324 for the mascot and the server button), settings,
the add-config flow, a subscription's details — and, if it is clearly under 900, change the frame on the
pages and in `ShellMode.desktopSimple.frame`, redrawing the simple goldens.

## How to see it

Windows, simple shell: Settings, the empty band to the right of the column.

## Evidence

The person's remark, 2026-11-14.

## Notes

The window's size is the shell's frame (`desktop_window.dart` reads it); the golden harness pumps at it.

## Measured

2026-11-14 (56cc7c92, b6883b6f): the narrowest width at which every simple screen holds in six locales is
886-889, bound by the home under the open servers drawer (the body is W - 56 - 364; the select-server
button's title is cut in German below it, in five locales below 870). Settings hold at 700. The frame stays
900; `test/app/simple_window_width_test.dart` guards it. A narrower window needs the home under the drawer
to hold in less: a narrower drawer, or a different home layout beside it. Waiting on the person.

## Decision

The person, 2026-11-15: on the simple home the content slides left with the drawer but does not shrink —
the drawer simply lies over it. The home then no longer binds the window's width, so the simple frame
narrows to what the other screens need (settings' 640 column whole).

## Done

aa9fe996..c3c1831a: the simple home slides under the servers drawer without shrinking; the simple window is 744 (the person's choice), guarded by `simple_window_width_test.dart` in six locales; the simple frames of Advanced routing, a page the simple window never shows, are no longer drawn. Walked at c3c1831a on Windows: 744 x 730 at launch and after a mode round-trip, its minimum holding, every simple screen whole in English and German, no overflow.
