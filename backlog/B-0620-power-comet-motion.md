# B-0620: Power Comet's comet turns again, and finishes its lap before Connected

Domain: design, app-ui
Kind: idea
Weight: cosmetic
Found: 2026-12-02, the person
Related: B-0599, B-0618

## What happens

The Orbit power button (K40) is flat and still in every state since B-0599: the comet that ran around
its ring was removed when the button stood only under Reduce motion. Before that, the switch from
Connecting to Connected was jerky: the comet showed for a fraction of a second and was replaced by the
Connected ring.

## What should happen

The person, 2026-12-02: as the «Power Comet» look of the connect button (B-0618), outside Reduce motion
the comet runs again while connecting; on Connecting → Connected it flies on around the ring to its
starting point, and only then does the ring turn Connected. The point is that the motion completes, as a
loading bar runs on to 100 %; the comet speeds up to close the lap quickly, so Connected is not held back.
Under Reduce motion nothing moves.

## Notes

The comet's earlier drawing and the rejected stepped versions are in K40's rules and the
glitch-design-system digest (`areas/shell.md`, *Motion and cost of a frame*). The smooth comet was
rejected for the mode only, where it cost a frame per vsync.
