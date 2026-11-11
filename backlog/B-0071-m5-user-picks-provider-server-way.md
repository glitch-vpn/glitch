# B-0071: M5: A user picks a provider and a server the way flow S draws it

Domain: app-ui, copy, data, vpn
Kind: idea
Weight: blocks a release
Found: 2026-10-20, the v1 implementation plan
Related: none

## Goal

Flow S, Server selection, on every shell and the phone.

## Done when

SS1-SS4, SP1-SP2 and SM1-SM4 match; the K12 table and the K5 column on the advanced shell; a live
connection names the right server under a balancer and after a reattach.

## Depends on

B-0069; B-0079; B-0004 and B-0007 come off their branches.

## Cards

- B-0115 Copy for flow S
- B-0052 The connected mascot is drawn in `fg` in the light themes too
- B-0007 Land the deadline, usage and ping formatting as pure, tested logic
- B-0116 The server button and the status bar
- B-0004 Order the providers in the picker by their last use
- B-0117 The provider choice
- B-0118 The server choice and its subscription summary
- B-0057 The ping and protocol badges draw colours K8 does not
- B-0119 The advanced servers table
- B-0050 Whether a folded group in the advanced servers table stays folded after a restart
- B-0120 The advanced details column
- B-0033 What a free resize of the desktop window does is undecided

2026-10-26, the phone walk of M5: under a provider's Auto and Auto across all providers, K9 named the first server for about 15 s while traffic left through another (the core named its fallback tag before measuring). Fixed in core 7cbdff3 (the selection names no server until traffic identifies one; the app shows the pool meanwhile); it reaches the app with the next core tag. Reattach (the activity finished, the service alive, reopened) named the same node and the running timer.

## Done, 2026-11-11

Every card of the milestone is closed; the items that need an administrator moved to M11 (the person, 2026-11-11).
