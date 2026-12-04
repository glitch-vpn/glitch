# B-0655: On the phone's Home with Play the provider's name and its chevron sit off the icon buttons

Domain: app-ui
Kind: defect
Weight: cosmetic
Found: 2026-12-04, the person, on the phone
Related: B-0605, B-0639

## What happens

On the phone, Home style List (Home with Play, K42): the provider's name with its dropdown chevron is not
aligned with the icon buttons on the right (Update, Ping, Options), and the chevron reads larger than the Ping
and Update glyphs.

## What should happen

The name and chevron sit on the icon buttons' centre line, and the chevron is drawn at the size K42 gives it,
no larger than the neighbouring glyphs — as K42 draws the head.

## Card
Goal: the provider head of Home with Play on the phone matches K42: one centre line for the name, the chevron
and the icon buttons; the chevron's size from K42.
Out of scope: the desktop and tablet heads unless they share the fault (check them).
Domains: app-ui — Home with Play's provider head (`lib/app/play_home.dart` and what it composes).
Contract: none.
Design: K42 (the head: the name, the chevron, Update, Ping, Options; read the sizes off the frame).
Copy: none.
Flows: the sections `dart run tool/areas.dart --files <changed files>` names.
Done when: measured against K42 (the chevron's glyph size, the centre lines); a widget test of the alignment if
it can be held; the `play_home_*` goldens redrawn and read; `flutter analyze` clean; `tool/merge_task.dart
<branch> --dry-run --goldens` passes.
Base: oss at the commit this card lands on

## Done
7b67a8a18 (the buttons centred on the name, on the phone, the tablet and the desktop), 05dcda90a (the chevron at the system's chevron size, 12, on K42 and in code).

## Cost
- fullstack, Sonnet: 155k tokens, 104 tool calls, 14 min.
