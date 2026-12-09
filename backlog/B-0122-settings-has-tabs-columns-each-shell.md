# B-0122: Settings has its tabs and columns on each shell, and a settings home on the phone

Domain: app-ui
Kind: debt
Weight: blocks a release
Found: 2026-10-20, the v1 implementation plan
Related: none
Milestone: B-0072 (M6)
Depends on: B-0108
Size: M

## What happens

Settings is one scrolling list: Interface, then Connection.

## What should happen

K13's tabs General, Connection, Routing, DNS and About, with the page columns of each shell; F19 blocks
on the phone's settings home (NS1, NP1, NM1, NM2).

## Evidence

2026-10-21, the golden pass after B-0018/B-0019: the Routing and DNS rows' chevrons point left; the pages say no chevron points left.

2026-10-21, B-0108: K14's engine row of four segments at an 88 minimum does not fit a 358 column on the phone; the segmented control shrinks and ellipsises («AMNEZIA-…»). The settings screen decides between `fill` and a smaller item width.

2026-10-26, q37: the desktop's settings tabs (NS, NP) are redrawn as F19 titled sections, the rule the
phone already follows; today the pages draw them as rows without a surface.

2026-10-26, B-0261: the desktop settings card is capped at 520, so the balancer strategy selects are 230
wide instead of NP1's 360 to keep their titles on one line; the tabs' columns of NP1 give them back.

## Card
Goal: Settings has its tabs and columns on each shell and a settings home on the phone (K13), with General holding Mode «Standard / Advanced» (B-0020), the engine control (B-0059; always Auto in Standard, B-0323) and the interface rows, and Connection holding HWID, IPv6 and UDP as its own tab (B-0123).
Out of scope: the Routing tab's contents (B-0124, B-0126, B-0128, B-0129, after B-0341's data and vpn half), About's contents (B-0058), the TLS select (B-0133), Download updates and Wi-Fi only (B-0315), the notifications section (B-0134). Each of those tabs or rows keeps today's widget where one exists, or is absent.
Domains: app-ui (`lib/features/settings/presentation/`, the shells' navigation to Settings), data only for an engine-mode writer if none exists.
Contract: none.
Design: K13 (tabs, desktop rows, phone F19 group), K14 (General: Mode, Engine, language, theme, scale, Mimic), K15 (Connection), frames NS1, NS8, NP1, NP2, NP18, NM1, NM2, NM27 (from `docs/map/design-index.md`). The pages win where this card disagrees. The audit of 2026-11-05: `settings_screen.dart` is one column with Interface and Connection sections and Routing/DNS as expandable cards; `setDesktopAdvanced` has no caller; there is no `setEngineMode` writer.
Copy: merged in adc7f7a1 (`settings.tab.*`, `settings.mode.*`, `settings.engine.*`, section overlines, Connection descriptions).
Flows: from `dart run tool/areas.dart --files <changed>`.
Done when: each shell and the phone draw the tabs/home as the frames do, in both depths; switching Mode moves the desktop shell; the engine control writes and is always Auto in Standard; goldens for the new screens in the four themes on each shell, each image looked at; `flutter analyze` clean; areas' tests green.
Base: oss at aaa191b3
