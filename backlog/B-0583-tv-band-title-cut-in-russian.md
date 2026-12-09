# B-0583: A TV screen's title is cut in Russian while room beside the way back goes unused

Domain: app-ui, design
Kind: defect
Weight: gets in the way
Found: 2026-11-26, the person on the Mi TV Stick, measured in B-0577's QA walk
Related: B-0469, B-0577, B-0586

## What happens

On TV36 in Russian the band's title «Инспектор маршрутов» is drawn «Инспектор маршрут…». `TvScreen`
(`lib/core/ui/tv_screen.dart:205-245`) puts the way back in a lead-wide box (`TvLayout.leadWidth`, 244)
and the title in an `Expanded` after the gutter, in `typography.display`, with the actions at the end.
On the stick (960×540 logical, layout scale 1.25):

| Element | Text | Box |
|---|---|---|
| Way back | «Инфо» | x 48, width 107, in a lead box 305 wide |
| Title | «Инспектор маршрутов» | x 383–727, width 344, ellipsis |
| Send | «Отправить» | about x 756–912 |

The 228 px between the way back's end (155) and the title's start (383) stay empty. Any screen with a
long title and an action — German, Russian — may cut the same way.

## What should happen

The design says how a band title behaves when it is longer than its place (K32's band): the title
whole in every locale the app ships, the band's alignment kept where the pages want it.

## How to see it

The stick in Russian: Info › Routing Inspector. Screenshot: B-0577's QA scratch `tv-36-headband.png`.

## Notes

Design first: the designer decides (the title starting after the way back, a smaller type step for a
long title, or another way) and draws TV36 in Russian and German; then the code follows in `TvScreen`
for every TV screen.

## Decided, 2026-11-26

c2fbf378 (K32's rule on a long band title, «Длинный заголовок полосы»): the title starts at the main column's edge in the kit's
`display`; a name from data wraps to a second line in the same place, and only the second line ends in
an ellipsis. The cut on the stick came from the code drawing `display` at 24/32 semibold where the kit
has 20/28 medium (B-0586); in the kit's role every shipped title fits one line. The code is built with
B-0586.

## Done

c2fbf378 (the rule in K32), ca1d77c7 (the band's title wraps to two lines, with B-0586's `display` at
the kit's 20/28 medium, which alone makes TV36's Russian title fit one line). Not yet seen on the stick.
