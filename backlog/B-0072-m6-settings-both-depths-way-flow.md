# B-0072: M6: Settings, in both depths, the way flow N draws them

Domain: app-ui, copy, vpn, data, design, platform
Kind: idea
Weight: blocks a release
Found: 2026-10-20, the v1 implementation plan
Related: none

## Goal

Flow N, Settings, in its Standard and Advanced depths on every shell and the phone.

## Done when

NS1-NS7, NP1-NP8 and NM1-NM8 match; Standard never rewrites what it cannot show; every rule an engine
ignores is marked on its row; a routing change says «Applies on next connection» with Reconnect.

## Depends on

B-0069; B-0089 for About; the answers of B-0041, B-0032 and B-0027.

## Cards

- B-0121 Copy for flow N
- B-0122 Settings has its tabs and columns on each shell, and a settings home on the phone
- B-0020 The shell's depth is a setting in Settings, «Standard / Advanced»
- B-0059 There is no engine control, and pinning one has two traps waiting
- B-0032 Changing the app's name and icon on the device needs artwork the design has not drawn
- B-0123 Connection settings: HWID, IPv6, UDP
- B-0124 Standard routing
- B-0125 The Add rule wizard
- B-0126 Advanced routing: ordered groups and the rules table
- B-0041 Import and export of a routing profile is undecided
- B-0127 A routing change offers Reconnect, and a removal offers Undo
- B-0021 A rule the engine does not honour looks like any other rule
- B-0027 The geo card shows the built-in address as though a provider set it
- B-0008 The split-tunnelling picker picks one value, where K18 manages a group's apps
- B-0128 Standard DNS
- B-0129 Advanced DNS
- B-0058 The About page shows no versions of the core and its engines
- B-0130 The phone's Routing and DNS screens, in both depths
- B-0132 The pages draw a TLS fingerprint select in Advanced › Connection
- B-0133 A user chooses the TLS fingerprint
- B-0134 The notification centre shows a provider's announcement, with a switch per provider
- B-0182 The pages draw a named outcome and a chain in advanced routing
- B-0183 An advanced rule routes to a named server or group, or through a chain
- B-0261 A balancer strategy per engine, two settings under engine Auto
- B-0262 The DNS card does not show when a linked group's resolvers or domain strategy are in force

## Done, 2026-11-11

Every card of the milestone is closed; the items that need an administrator moved to M12 (the person, 2026-11-11).
