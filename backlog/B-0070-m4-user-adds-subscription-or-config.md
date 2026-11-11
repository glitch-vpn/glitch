# B-0070: M4: A user adds a subscription or a config the way flow A draws it

Domain: app-ui, copy, data, platform
Kind: idea
Weight: blocks a release
Found: 2026-10-20, the v1 implementation plan
Related: none

## Goal

Flow A, Add Config, on every shell and the phone.

## Done when

AS0-AS7, AP0-AP6 and AM0-AM7 match in goldens; a `glitchvpn://` link opened from outside and a scanned
QR reach the same stepper through a confirmation; the agent flows for A are written and walked on both
platforms.

## Depends on

B-0067 (B-0022's data half, B-0049's answer), B-0069; B-0150 for links from outside.

## Cards

- B-0110 Copy for flow A
- B-0111 An empty home offers one way in
- B-0112 The add stepper, in its drawer or sheet
- B-0113 Closing a checked subscription asks first
- B-0049 A subscription whose first fetch fails is still shown as added
- B-0024 There is no QR scanner, and `mobile_scanner` is a dependency nothing uses
- B-0200 The pages draw a subscription's details, when it is added and from the provider's menu
- B-0201 A subscription's details, when it is added and from the provider's menu
- B-0198 The pages draw the drawer that merges a routing link into the user's rules
- B-0114 A link from outside opens a confirmation that shows what it adds

## Done, 2026-11-11

Every card of the milestone is closed; the items that need an administrator moved to M11 (the person, 2026-11-11).
