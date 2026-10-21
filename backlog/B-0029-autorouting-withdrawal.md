# B-0029: A withdrawal published at an autorouting address does nothing

Domain: data
Kind: defect
Weight: cosmetic
Found: 2026-08-17, backlog "a withdrawal published at an autorouting address"
Milestone: B-0067 (M1)
Size: S

## What happens

`off` in a body fetched from an `autorouting` address maps to "no profile", so the group delivered
before stays. A provider keeps a working retraction on the subscription's own response, so this is
contract fidelity rather than a hole: if the pages make the address the source of truth, users keep
rules the provider retracted.

## What should happen

`off` at the address withdraws the group, as it does on the subscription's response; or the pages say
the address cannot withdraw. Read the pages first.

## Scope, 2026-10-20

It closes against the page with no code: `routing.md` says «`off` served at an `autorouting` address
leaves the delivered group standing», which is what the app does.

## Done

Closed on 2026-10-21 with no code: `routing.md` in `glitch-vpn/docs` says «`off` served at an
`autorouting` address leaves the delivered group standing», which is what the app does.
