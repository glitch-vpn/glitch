# B-0628: On the phone, App theme, Interface scale and Mimic to app open in a sheet

Domain: design, app-ui
Kind: idea
Weight: gets in the way
Found: 2026-12-02, the person
Related: B-0618, B-0625

## What happens

On the phone, Settings › Interface draws App theme's swatches, Interface scale's slider and Mimic to
app's tiles inline in the list, as K43's tiles were before the person's review.

## What should happen

The person, 2026-12-02: «Настройки "Тема", "Масштаб" и "Маскировка под приложение" — нужно тоже убрать
в шит на мобиле, на десктопе можно оставить на экране.» Each becomes a value row that opens its choice in
a sheet on the phone, as Home style and Connect button do (K43; the rule «A setting's own controls»); the
desktop keeps them inline.

## Notes

The person approved the round (q71, 2026-12-02): on the phone App theme opens four choice rows with a
swatch and a name (NM56), Interface scale four rows with «Aa» at each size, closing before the app
rescales (NM57, NM58), Mimic to app its 96-wide tiles (NM59, NM60); on the desktop K43's tiles stand
inline and the drawers NS19 and NS20 are gone, and Interface scale is a 160-wide select that closes
before the app rescales (NS17, NS18, NP37, NS21). The rule: the input decides — a touch shell opens a
short choice in a sheet, the desktop keeps it inline while its tiles fit one row.

## Card
Goal: On the phone (and the portrait tablet, which takes the phone's blocks) App theme, Interface scale
and Mimic to app are value rows showing the value in force, each opening its control in a sheet; the
desktop is unchanged.
Out of scope: the desktop and the TV; what the settings do.
Domains: design first — the three rows and their open sheets on the phone, in dark and one light theme,
with how Interface scale behaves while the sheet itself rescales (its stops 0.75–1.5 make a tap a whole
step); then app-ui on a card of its own, reusing B-0625's value rows and `ThumbnailTile` for Mimic's
tiles.
Contract: none.
Design: K14, K43's «Строка и шторка», the Mimic card; the pages win.
Copy: none expected; the row values use the existing names.
Flows: none yet.
Done when: the frames exist with ids, K14's rules say what the phone does, and the design index is
regenerated.
Base: oss at the merge of B-0625
