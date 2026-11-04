# B-0332: The advanced Geo files block makes the user scroll a one-line field

Domain: design, app-ui
Kind: defect
Weight: gets in the way
Found: 2026-11-04, the person, on Cross-platform NP8 and K17
Related: B-0324
Milestone: B-0072 (M6)

## What happens

On the advanced desktop (NP8) the Geo files card puts geoip and geosite side by side, each a one-line
config field with the refresh button beside it, so a long address has to be scrolled inside the field.

## What should happen

The person, 2026-11-04: the address field wraps over as many lines as it needs, and the refresh leaves
the field's row so the field takes the full width — on the desktop the two files stack, geoip over
geosite, as the phone already does with the refresh in each file's header. Simple keeps hiding the block.
The B-0324 switch (background downloads wait for Wi-Fi, on by default) joins the same card. Drawn on the
pages first (K17, NP8, NM), then built.
