# B-0053: Which geo file wins when the user puts the provider's rules first

Domain: vpn, data
Kind: decision
Weight: gets in the way
Found: 20 Oct 2026, the restructure audit; `docs/map/vpn.md`, *Both rule sets always reach the engine*
Related: none
Milestone: B-0067 (M1)
Size: M

## What happens

Where two included rule groups name a geo file for the same half, the user's file wins and a
provider's tags missing from it drop silently: the core takes one `geoip.dat` and one `geosite.dat`.
That was settled while «When rules disagree» could only mean "mine first". With «Provider's» chosen,
the provider's rules are read first, but their tags may still be missing from the file the session
loads.

## What should happen

Waiting on the person's choice: with «Provider's» chosen, does the provider's file win that half, does
the user's still win, or are the two merged into one file per half?

## Notes

Merging is the only answer that keeps every tag of both sets. The geo build already slims each file to
the tags a session references, so a merge is a step in that build, not a change in the core.

## Scope, 2026-10-20

This card is the answer, and the merge step in the geo build if merging wins. Drawing the answer on the
provider's group is B-0131.
