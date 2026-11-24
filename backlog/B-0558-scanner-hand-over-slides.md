# B-0558: The scanner hands over by sliding one sheet out and the next in, where the pages crossfade

Domain: app-ui, design
Kind: debt
Weight: cosmetic
Found: 2026-11-24, the domain review of B-0473's one QR scanner (run S1)
Related: B-0473

## What happens

When the «Scan QR code» sheet (AM8) reads a code, the destination's sheet replaces it through
`_pushPanel`: the scanner slides down and the destination slides up. Flow A's step «QR · куда ведёт»
and F14 draw one sheet whose content crossfades in 200 ms with the height easing. It shows on the
top-bar path and on AM34 → Receive from TV; AM34 → an import or Send to TV already crossfade inside
the add stepper.

## What should happen

Either the sheet's content crossfades into the destination as the pages draw, or the pages draw the
slide. Decided with the design.

## Notes

The review's estimate of the swap: `_PanelRoute` takes a fixed builder, so it needs a route whose
builder can be replaced, and each destination's lifetime moved out of its awaiting `show*` function
into widgets (Add's flow registration and exit guard, Receive from TV's leave and dispose, the routing
import). One mechanism across three destinations, not cheap.

Also from that review, for the design: after a scan, a link the TV cut reads «TV not reached / Same
network on both devices», though the TV was reached.

## Decided, 2026-11-24 (the person)

Kept as it is: the slide looks fine, and the swap would rework three destinations for no gain. The
security review's probes found nothing left open by the slide. The pages are to draw the slide when the
design next passes there.

