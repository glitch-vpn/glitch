# B-0263: The pages draw no flag slot for a server without a country, nor F5 under a balancer

Domain: design, app-ui
Kind: decision
Weight: cosmetic
Found: 2026-10-26, B-0254/B-0256
Related: B-0254, B-0256
Milestone: B-0071 (M5)

## What happens

A server with no country code — a user's own config, a link whose name carries no flag — shows a grey
placeholder box in the flag slot (`lib/core/ui/country_flag.dart`) in K10, K11, K12 and F5. The pages
draw a flag image only. F5 (`SelectServerBtn`, `design/cross-platform/system.jsx`) has no balancer
variant either; the app draws `vpn_lock` 16 in `fg` there, as K10's and K11's Auto rows do.

## What should happen

The person decides what the slot shows for a server without a country (nothing, a glyph, or the box),
and the pages draw it with F5's balancer variant; the code follows.

## Decided, 2026-10-26

The person (q42): a server without a country shows the neutral glyph `public` in `muted-fg` in the flag
slot, in K10, K11, K12 and F5; F5 under a balancer shows `vpn_lock`. The pages draw both, then the code.

Drawn on 2026-10-26: `Flag` in `kit-servers.jsx` holds the slot with `public` (12 in rows, 16 in F5) in
`muted-fg` when a server has no country, with a «my · no country» specimen on K11's card; F5's
`SelectServerBtn` takes `balancing` and draws `vpn_lock` 16 in `fg` in the slot.

## Done

6a0b0e4: a server without a country draws `public` in `muted-fg` in its flag slot (12 in rows, 16 in
F5), the slot keeping its width; F5 with no server draws it too. Not walked live.
