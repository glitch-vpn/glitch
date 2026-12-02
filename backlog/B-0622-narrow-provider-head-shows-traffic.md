# B-0622: On a narrow phone the provider's head on Home with Play shows the expiry, not the traffic

Domain: app-ui
Kind: defect
Weight: cosmetic
Found: 2026-12-01, the coordinator, walking B-0605 at 300 dp
Related: B-0605

## What happens

On Home with Play at 300 dp wide, where the provider's head cannot hold the traffic and the expiry
together, it keeps the expiry.

## What should happen

It keeps the traffic, as LM9 and LM25 draw it (the person, q65, 2026-12-02).

## Card
Goal: At 300 dp, the provider's head on Home with Play shows the traffic where the traffic and the expiry
do not both fit.
Out of scope: any other width; the desktop and the tablet.
Domains: app-ui — the provider head of Home with Play (`lib/features/home/presentation/provider_servers.dart`,
`ProviderTopBlock` / `ProviderPaneHead`, and whatever decides which figure gives way).
Contract: none.
Design: LM9, LM25 (`design/cross-platform/screens/L-play-home.jsx`); the pages win.
Copy: none.
Flows: the flow sections `dart run tool/areas.dart --files <changed files>` names.
Done when: a test at 300 dp shows the traffic and not the expiry when both do not fit, and both when they
do; `flutter analyze` clean; areas `--check` and the area tests pass; the narrow-phone goldens that moved
are redrawn and looked at.
Base: oss at 599f69361

## Done
3c5df038e — the phone's head ran its facts in the name's column, 124 wide at 300, so the traffic did
not fit and the expiry stood alone; the facts now run under the buttons across the head's width, as
K42 draws them. At 300 the traffic shows and the expiry gives way; from 360 both show; the portrait
tablet, which shares the head, shows its expiry and update time whole. 36 goldens redrawn.

## Cost
- fullstack, Sonnet, the type's effort: 135k tokens, 60 tool calls, 17 min. The coordinator read the
  code diff whole and looked at lm9; no blocking findings. Whole suite at the merge: 7497 passed.
