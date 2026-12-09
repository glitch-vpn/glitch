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

Answered by the person on 2026-10-21: the two files of a half are merged into one, so every tag of
both sets reaches the engine. Where they cannot be merged — the same tag in both with different
content — the provider's wins when «Provider's» is chosen. Nothing in the interface says which file
won.

## Notes

Merging is the only answer that keeps every tag of both sets. The geo build already slims each file to
the tags a session references, so a merge is a step in that build, not a change in the core.

## Scope, 2026-10-20

This card is the merge step in the geo build, and the rule it settles written into
`docs/map/vpn.md`, *Both rule sets always reach the engine*, in the same commit. B-0131, which would
have drawn the answer on the provider's group, is withdrawn: the answer is silent.

## Done

905c4eb: `GeoPipeline.buildAssets` slices each file a session's included groups name to its own tags and `geoMerge` merges the slices of each half in group order into one `geoip.dat` and one `geosite.dat`, with earlier slices winning on a shared tag.
