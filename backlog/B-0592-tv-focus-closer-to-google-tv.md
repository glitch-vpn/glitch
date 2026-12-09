# B-0592: The TV's focus mark reads unlike Google TV's

Domain: design, app-ui
Kind: idea
Weight: gets in the way
Found: 2026-11-30, the person, after using Google TV on a 55" set
Related: B-0469, B-0579

## What happens

On Google TV the elements carry no border at rest; the focused one scales up slightly and gets a white
border, close to ours. Ours stands a gap away from the element and may read heavier.

## What should happen

The TV's focus reads like the platform's: no gap between the element and its border, a slight scale
on focus, a white border no heavier than Google TV's — measured on the stick and a large set.

## How to see it

Any TV screen with the D-pad on a tile, a row or a button.

## Notes

Design first: K32's focus language, the ring's offset and width, the scale and its motion, and what
the scale does to neighbours and to the lead column's edges. The logs and the Inspector read well on a
55" set and keep their layout (the person, 2026-11-30).

## The person's choice, 2026-12-01

Option B of the designer's proposal (q39): the ring flush on the element, 2 (2.5 dp), and only the
shelf's tile grows, to 1.04; rows, buttons and the power button don't scale, and the power button keeps
its 2 gap. The person: the edge crops on the proposal (×1.06 and ×1.1, shown as rejected) must not
happen in the app — goldens with the focus on the first and the last tile at the column's edges show
the ring whole, and the stick is walked.

The design is final in 90edcebf: B is the stage's default, so every TV frame draws it, and TV104 and
TV105 show the first and the last shelf tile focused at the column's edges, ring whole. The mascot's
visor ring is 2 as well, so the TV has one focus width (the person confirmed, 2026-12-01).

## Done

80aec336, 5210aa3a. On the TV the focus ring lies flush on the element, 2 wide (2.5 dp), and the shelf's
tiles, Add with them, grow to 1.04 over the state's duration on the shared curve, not under Reduce motion;
the power button and the visor keep their 2 gap. TV104 and TV105 are goldens with the ring whole at both
ends of the shelf; 352 TV goldens were redrawn. Walked on the stick: every ring flush and whole on the
shelf's ends, the countries, the server list, the pill, Settings, Info and the visor, the neighbours
still. The growth was seen on a build with the weak-device default off, since the stick's switch could
not be turned off (B-0607). Not judged: whether the growth runs smoothly on the stick, and how it reads
on a large set. The whole suite passed at the merge (7329 tests).

## Cost

One builder run, one fix run, two style reviews, one domain review and one walk.
