# B-0621: After an add on the TV, focus sits on the add tile and Down does not leave it

Domain: app-ui
Kind: defect
Weight: gets in the way
Found: 2026-12-02, the B-0613 walk on the stick, base a2fc84de5
Related: B-0469

## What happens

After Add on the TV's add flow, Home comes back with focus on the shelf's «+» tile, and D-pad Down does
nothing; it took Right, Down and Left to reach the server list. Not yet checked against K33.

## What should happen

Focus after an add lands where K33 says, and every D-pad direction from the add tile goes where the
design sends it.

## How to see it

On the stick, the add tile › Type a link › a made-up well-formed link › Add; then press Down.

## Notes

Whether Down from «+» has a target at all depends on what the list under the shelf shows while «+» is
focused; check the design before treating it as a defect.
