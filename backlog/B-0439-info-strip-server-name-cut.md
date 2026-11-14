# B-0439: The desktop Info strip cuts the server's name short

Domain: app-ui, design
Kind: defect
Weight: gets in the way
Found: 2026-11-14, the person's walk of the desktop app (M9, B-0401)
Related: B-0401

## What happens

On the desktop's Info page the connection strip shows only a very short server name before cutting it.

## What should happen

A long server name shows in full or nearly so (the person: at least about 200 characters).

## How to see it

Windows, advanced shell, connected to a server with a long name: Info.

## Evidence

The person's report, 2026-11-14.

## Notes
The person, 2026-11-14: the name takes all the strip's free width, the other figures keep theirs; a longer name ends in an ellipsis, shows whole in a tooltip on hover and is copied whole.

## Done

8da3d282, 7c8aad9d, 4df6d62a: the server's name takes the strip's free width, ends in an ellipsis with the whole name in a tooltip, and the strip stays inside the window at its narrowest in every locale. Walked on the M9 walk at d653cd77 (phone and Windows, 2026-11-14) with a 200-character name.
