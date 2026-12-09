# B-0425: A balancer's strategy is chosen in a sheet or drawer

Domain: app-ui, design
Kind: idea
Weight: gets in the way
Found: 2026-11-14, the person
Related: B-0411, B-0421
Milestone: B-0401 (M9)

## What happens

The balancer strategy of each engine (Xray, Mihomo; K14's strategy rows, shown as the engine choice allows) is
picked from a dropdown.

## What should happen

The person, 2026-11-14: the strategy is chosen the way Mode, the phone's Engine and the ping address are — the
row shows the strategy in force and opens an F6 sheet on the phone, an F12 drawer on the desktop, with the
strategies as choice rows (each with its one-line description if the pages give one). The pages draw it first
(K14's strategy rows and the frames that show them), then the code.

## Done

5f09d6a7: each engine's strategy row opens a drawer or sheet with the strategies as choice rows, a pick applying at
once; the dropdown and the phone's open-in-place row are gone. be29ec34 (the F18/F19 generators), 61876a2d (flow N:
one pair of Mode descriptions), cfa3037a (the digest), 9e6bf559 (a stale doc).
