# B-0261: A balancer strategy per engine, two settings under engine Auto

Domain: app-ui, data, vpn, design, copy
Kind: decision
Weight: gets in the way
Found: 2026-10-26, the person's answers (q39)
Related: B-0257, B-0059, B-0122
Milestone: B-0072 (M6)
Size: S

## What happens

The app keeps one balancer strategy (B-0257). Under engine Auto the setting lists xray's strategies; a
pool that runs on mihomo finds no xray name in mihomo's list and runs mihomo's own (`url-test`), and
nothing on screen offers mihomo's strategies.

## What should happen

Decided by the person on 2026-10-26: each engine keeps its own balancer strategy. Under engine Auto
Settings shows two selects, one per engine, each listing that engine's strategies; with an engine
pinned, only that engine's select. A connect runs the strategy of the engine it starts. The stored
strategy is kept as xray's, mihomo's starts empty (the engine's own), with a schema step after B-0249's.

The pages draw the two selects first (NP1, NM2, and the desktop's Connection), and the copywriter
names them; an Auto row's caption names the strategy of the engine its pool runs on.

## Drawn, 2026-10-26

NP1 (General, beside Engine) and NM2 (end of CONNECTION) draw «Xray balancer strategy» and «Mihomo
balancer strategy» (proposed labels, waiting on the person); K14 draws a pinned mihomo with its row
only. The phone has no engine control, so it always shows both rows. A pinned AmneziaWG shows xray's
row: it balances on xray's list (`balancerStrategyFor`). The glitch-design-system skill's K14, K15 and
F18 bullets still say one strategy; the next design-system sync carries them.

## Copy, 2026-10-26

Approved (т33): «Xray balancer strategy» / «Стратегия балансировщика Xray», «Mihomo balancer strategy» /
«Стратегия балансировщика Mihomo».

## Done

ce1057d..d5e4766: schema v18 keeps mihomo's strategy beside xray's (the stored one); a connect runs the
strategy of the engine it starts (awg on xray's); Settings shows «Xray balancer strategy» and «Mihomo
balancer strategy» under engine Auto, only the pinned engine's row otherwise; an Auto caption names the
strategy of its pool's engine (`autoPoolEngine`). The desktop select is 230 wide, not NP1's 360, while
the settings card is capped at 520 (B-0122). Not walked live.
