# B-0262: The DNS card does not show when a linked group's resolvers or domain strategy are in force

Domain: app-ui, design, copy
Kind: defect
Weight: gets in the way
Found: 2026-10-26, the security review of B-0249
Related: B-0249, B-0128, B-0129, B-0126
Milestone: B-0072 (M6)

## What happens

A group made from a routing link carries resolvers and a domain strategy. They are in force when that
group stands above the user's default group or the default group is switched off (B-0249). The DNS card
(`dns_card_body.dart`) shows only the app's setting and the providers' groups, so it then shows values
the session does not use, and choosing them there changes nothing.

## What should happen

The DNS card names the group whose resolvers and domain strategy are in force, the way it does for a
provider's group under «Use the provider's settings», and says where to change it. The pages draw it
first (K16/NS3/NP4 and the phone's DNS screen).
