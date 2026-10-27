# B-0200: The pages draw a subscription's details, when it is added and from the provider's menu

Domain: design
Kind: idea
Weight: blocks a release
Found: 2026-10-21, the person, on what a user sees of the addresses a provider names
Related: B-0201, B-0202, B-0132
Milestone: B-0070 (M4)
Depends on: nothing
Size: M

## What happens

Nothing shows a user, in one place, what a subscription is: the address they added, the address its
routing profile is fetched from, where its geo files and resolvers come from. The provider's menu has
Account, Support and Delete.

## What should happen

The pages draw a subscription's details as a structured view, in each shell and on the phone: in the
add stepper once the subscription is checked, and behind a «Details» item in the provider's menu. It
shows the subscription's address (masked until revealed, with copy, since it is a credential), the
routing address the last response named, the geo addresses and resolvers its profile carries, and a
TLS fingerprint select for this provider («From the settings» by default). It goes to the design
through the coordinator (`docs/map/design.md`).

## Decisions, 2026-10-26

The person: the details read as a sheet of white text and must be easier to scan — each setting in a card on a surface, or another grouping the pages choose; the address is masked with the host visible, with show and copy; the TLS fingerprint lists the options of the active engine.

## Done

The pages draw the details (AS12, AP10, AM14, under step 4) with the decided sections, «Servers» and «Interval»; built in B-0201.
