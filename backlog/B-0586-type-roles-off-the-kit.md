# B-0586: The app draws its type off the kit's scale: the screen title too large, every Medium as Regular

Domain: app-ui
Kind: defect
Weight: gets in the way
Found: 2026-11-26, the designer of B-0583, measuring TV36's title on the stick
Related: B-0583, B-0469

## What happens

`lib/core/theme/glitch_typography.dart` against the kit's role scale (the `glitch-design-system`
skill, *Typography*; the UI-kit page's type):

| Role | Kit | Code | What the app draws |
|---|---|---|---|
| `display` | Tektur 500 20/28 | Tektur 600 24/32 | larger and heavier |
| `label`, `labelS`, `overline` | Tektur 500 | Tektur 500 | Regular: no Tektur Medium is bundled |
| `rowTitle`, `micro` | Fira Sans 500 | Fira Sans 500 | Regular: no Fira Sans Medium is bundled |

`pubspec.yaml` bundles Tektur Regular and SemiBold, Fira Sans Regular, and JetBrains Mono Regular and
Medium. Flutter falls back to the nearest weight, so every button, tab, overline, status, row title
and badge draws at 400 where the pages draw 500, and the screen title is 24/32 semibold where the pages
draw 20/28 medium. The kit moved `display` to 20/28 after a9580ca4 (2026-10-21) and the code did not
follow. On TV36 in Russian that cut «Инспектор маршрутов» (B-0583).

## What should happen

The roles are the kit's: `display` Tektur 500 20/28, and Tektur Medium and Fira Sans Medium bundled so
500 draws as 500. SemiBold goes if nothing else asks for 600.

## How to see it

Any button's label on the phone against its frame; the phone's Info title («Connection info») against
IM1; TV36's title on the stick in Russian.

## Card

Goal: The app draws every type role as the kit does, so titles, buttons, tabs, row titles and badges
look as the pages draw them; and a TV screen's long title wraps in the band rather than being cut.
Out of scope: changing any role on the pages; the logo and the mascot's face.
Domains: app-ui — `lib/core/theme/glitch_typography.dart` (`display` → Tektur 500 20/28), `pubspec.yaml`
and `assets/fonts/` (Tektur Medium and Fira Sans Medium as static TTFs from their OFL sources, the
licences beside them; Tektur SemiBold removed if no role asks for 600), `lib/core/ui/tv_screen.dart`
(the band's title: `maxLines: 2` and an ellipsis after the second line, in its `Expanded`, per K32's
«Длинный заголовок полосы (B-0583)»), the licences list if it lists fonts.
Contract: none — the type roles stay where they are, read as `context.tokens.typography.*`.
Design: the role table of the `glitch-design-system` skill; K32's rules for the band; TV36, IM1, NM1.
Copy: none.
Flows: AF-01/shells (seen on the phone, the stick and Windows after the golden pass).
Done when: `flutter analyze` clean; `dart run tool/areas.dart --check`; the whole suite with every
moved golden redrawn and looked at by sampling each suite (the goldens skill); a test pins that the
bundled faces give 500 for every Medium role (a glyph's advance or a font-weight lookup, not a pixel
count); TV36 in Russian whole on the stick.
Base: oss at c2fbf378.

## Done

f5cef841 (Tektur Medium from hyvyys/Tektur v1.006 and Fira Sans Medium from Google Fonts v4.203,
both OFL 1.1, declared at 500), 3b9eaeed (`display` Tektur 500 20/28; Tektur SemiBold removed, no role
asks for 600), ca1d77c7 (the TV band's title wraps to a second line, then an ellipsis; B-0583's code),
7dace50c (a test pins that each Medium role draws a bundled 500 face), 747d26e9 (1194 of 1273 goldens
redrawn; a diff script flagged 2, both a menu a few pixels wider that still fits; samples opened on the
phone, the desktop and the TV). The whole suite passed at 747d26e9 (7002). Found: Tektur's 500 roles
had drawn from SemiBold, so buttons, tabs and overlines draw lighter now, Fira's 500 roles heavier, as
the kit draws both. Not yet seen on a device.

## Cost

| Agent | Model, effort | Tokens | Tool calls | Minutes | Blocking findings |
|---|---|---|---|---|---|
| designer (B-0583's decision, which found this) | Opus, own | 191k | 80 | 24 | — |
| domain-dev | Sonnet, own | 137k | 66 | 19 | — |
