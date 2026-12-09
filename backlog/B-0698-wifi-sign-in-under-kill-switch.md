# B-0698: Signing in to a public Wi-Fi while the kill switch holds

Domain: vpn, app-ui, design
Kind: idea
Weight: gets in the way
Found: 2026-12-09, the person (q158, q165)
Related: B-0186, B-0179

## What happens
With the kill switch on, a hotel's or a café's Wi-Fi sign-in page cannot be reached: the block lets nothing out
outside the tunnel, and the tunnel cannot come up before the sign-in. The user turns the kill switch off to sign in.

## What should happen
Nothing yet: the person decided (q165) to leave it to turning the switch off by hand, and to add a way through only if
users ask for it.

## Notes
Drawn once and removed (B-0186, round 2): a row under the switch that opened a two-minute window letting Windows'
check and a browser reach the portal, with a countdown and «End now», closing by itself. Detecting the portal on its
own was turned down (q158): it needs a probe outside the tunnel, new traffic under AGENTS.md's hard rules. On the
phone the block is Android's own lockdown, which the app cannot open a gap in.
