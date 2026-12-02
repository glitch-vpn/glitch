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
