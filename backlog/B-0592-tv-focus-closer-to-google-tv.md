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

The design is final in d053875a: B is the stage's default, so every TV frame draws it, and TV104 and
TV105 show the first and the last shelf tile focused at the column's edges, ring whole. The mascot's
visor ring is 2 as well, so the TV has one focus width (the person confirmed, 2026-12-01).
