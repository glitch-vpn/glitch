# B-0324: Geo files are capped at 40 MB and kept whole

Domain: data, vpn
Kind: decision
Weight: gets in the way
Found: 2026-10-28, the person's review of how strict the rules are against other clients
Related: B-0232
Milestone: B-0067 (M1)

## What happens

A geo file over 40 MB is refused, and a fetched file is kept whole.

## What should happen

The person, 2026-10-28: download up to 150 MB, keep only the categories the rules use, merged and deduplicated across every rule's files, and drop the original. The cost, a full download on each refresh even when a rule uses a few kilobytes, is accepted.
