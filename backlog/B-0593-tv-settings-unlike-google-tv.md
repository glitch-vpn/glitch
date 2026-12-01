# B-0593: The TV's Settings stand out from Google TV's

Domain: design, app-ui
Kind: idea
Weight: gets in the way
Found: 2026-11-30, the person, after using Google TV on a 55" set
Related: B-0469, B-0592

## What happens

The TV's Settings are a full-screen section in two columns. Google TV's settings are a plain list in
a panel at the right over the current screen, each choice opening the next level; ours stand out
there (the person: "the settings really stand out").

## What should happen

The TV's Settings follow the platform's pattern well enough to feel at home on Google TV, keeping
every setting the TV has today.

## How to see it

Settings on the stick against Google TV's own settings.

## Notes

Design first: K35 and the TV's Settings frames (TV23–TV28, TV37–TV48, TV60–TV68) against Google TV's
side panel and its levels; what moves, what stays, the typing overlay (K34) and the Reconnect toast.

## The person's choice, 2026-12-01

Option 2 of the designer's proposal (q40): the Settings section stays full screen with its navigation
on the left, the right column becomes a plain list, and a choice opens in place in that column. The
person: «option 2 is closer to Google TV after all; the drawer looks very outdated» — the right-side
panel (option 1) is rejected.

## Done

678fe3a3, with its loose ends settled in the tablet merge (619e9351). The TV's Settings are a full-screen
section whose main column is a plain list; a choice opens in place, → acts as OK on a › row inside a
Settings list only, and ← and Back return to the opening row. Connection mode and Proxy (TV42, TV43,
TV108) are built with B-0030, which brings the setting. Walked on the stick. The whole suite passed at
the merge (7224 tests).

## Cost

Two design runs, three builder runs and one review.
