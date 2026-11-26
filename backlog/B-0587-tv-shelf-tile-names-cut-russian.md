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

## Card

Goal: Approve the K33 shelf layout where Favourites, Auto and All providers fit in every shipped
locale, and a provider name from data can still run under the D-pad.
Out of scope: Flutter, golden tests, translations and approval of the proposal.
Domains: design and app-ui. This iteration draws review frames in the TV view from the K33 Home shelf.
The app-ui implementation follows the person's approval.
Contract: K33's existing shelf tile, with room for the app labels and a separate behavior for
data-derived titles.
Design: TV81–TV82 on K32's existing 960 × 540 TV stage. Show the Russian shelf with Favourites
selected and both built-in tiles at rest, then show a long data-derived provider title in focus.
Copy: Existing localized labels in the shelf as review samples.
Flows: none (design review).
Done when: The proposed frames are linked for review, are marked `proposal B-0587`, and render in
dark and light. Confirm the built-in labels fit in every locale with the icons and selection in place.
Base: oss at 65d87228.

## Design proposal for approval

- **TV81** — Russian shelf with the D-pad on the mascot. The Auto caption and the selected Favourites
  title are readable beside their icons, the check and the ping.
- **TV82** — The D-pad is on a long subscription name mid-marquee. The head shows the full name.

Use 172 × 72 tiles with 12 horizontal and 8 vertical padding. The Auto caption can wrap onto a second
line with the ping beside it. Only long data-derived titles run on focus. The default manual group
name is an app label, while a name chosen by the user is data.

Both proposals were rendered in dark and neutral light. All six locales fit with the selection check
present, including the default manual group. TV82 keeps the full ring inside the TV safe area.
