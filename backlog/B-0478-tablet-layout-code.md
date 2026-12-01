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

## Built, 2026-12-01

Four commits on a branch (6cb93066 the shell's two questions, 7c79eea8 Home, 9ba1710c Settings and Info,
a913d44a the drawers), walked on `Medium_Tablet_API_34`: rotating switches the shell live and keeps the
open tile and the choice. The coordinator's call: the TV Home's parts take no density prop, since
`TvHome` is tied to D-pad focus; the tablet shares the parts that carry no focus (`TvHero`,
`TvServerList`, the pane head, the list layout, the shelf tiles) and builds the touch ones. A fix
round removes the copies it made of the TV pane, the Info page and the golden fixtures, and follows K36
where it deviated; sharing the Settings section waits for B-0593's rebuilt TV Settings.

## Done

18d4a8a7..84462ded (twelve commits). The shell chooses the tablet from 840×480 on a touch device and
switches live without losing the open tile, the choice or the Settings section; Home is the TV's page
at touch density, Settings and Info are a list and its detail, and every container is the F12 drawer
under the status bar and over the keyboard. `isDesktop` is split into `isWide` and `isDesktopScope`
(§3.23). The Settings section, the pool pane, the shelf's tile, fade and thumb and the Info toolbar are
shared with the TV and the phone, and the parts Home shares are named for Home. Goldens cover TB1, TB2,
TB6, TB9, TB11, TB13–TB17, TB20–TB25. Walked on `Medium_Tablet_API_34` before the last fix round. The
whole suite passed at the merge (7317 tests).

## Cost

Five builder rounds (the first ran to 640k tokens of context; later rounds fresh), two design runs
(TB24, TB25 and the section order) and two reviews.
