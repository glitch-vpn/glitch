# B-0478: The app on a tablet uses the tablet layout

Domain: app-ui, platform
Kind: idea
Weight: gets in the way
Found: 2026-11-16, the person
Related: B-0477, B-0469

## What happens

Tablets run the phone shell.

## What should happen

The shell chooses the tablet layout by window width and orientation, not by platform, as B-0477 draws
it. A width change, such as rotating, a split screen or a foldable unfolding, switches it live without
losing the user's place. The goldens gain the tablet shell at a landscape size, and the emulator
`Medium_Tablet_API_34` walks it.

## Notes

The layout shares its structure with the TV shell (B-0469), so it is built after the TV's Home.

2026-11-23, the review of duplicated mechanisms: `isDesktop` is read as «not the phone» in about 20 features; the tablet splits it, so this card names the two questions it really asks (the layout's width, the pointer).

2026-11-24, B-0559: the tablet's server and provider menus offer «Send to TV» (K36, B-0559's design): `providerMenu` and `serverMenu` take `onSendToTv`, and the tablet passes it as the phone does.
