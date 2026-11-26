# B-0587: The TV shelf's tiles cut short Russian names until focused

Domain: app-ui, design
Kind: defect
Weight: cosmetic
Found: 2026-11-26, the walk of B-0586 on the Mi TV Stick
Related: B-0586, B-0566, B-0469

## What happens

On Home in Russian the shelf's tiles draw «Избранн…» (Favourites, with its star and the selection's
check) and «Все провай…» (Auto's second line) until the focus reaches them and the name runs. A word as
short as «Избранное» should not need to run. B-0586 made Tektur's and Fira's Medium roles draw at 500,
a little wider than the Regular the app drew before, which may have made it worse; not compared with
the commit before.

## What should happen

A shelf tile's name fits in every shipped locale for the names the app itself writes (Favourites, Auto,
All providers), and only a name from data runs under the focus.

## How to see it

The stick in Russian, Home. B-0586's walk: `qa-type/t-home2.png` in that run's scratch.

## Notes

Design first: K33's tile — its width, what the star and the check take, and whether the app's own names
get a shorter form or the tile more room.
