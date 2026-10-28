# B-0322: A routing profile from an http subscription applies at once

Domain: data
Kind: defect
Weight: gets in the way
Found: 2026-10-28, the person's review of how strict the rules are against other clients
Related: B-0301
Milestone: B-0067 (M1)

## What happens

Over plain http a routing header altered on the way applies at once and can send everything direct (`0.0.0.0/0`); the wide-CIDR mark exists only for a routing link (`docs/map/data.md`).

## What should happen

The person, 2026-10-28: close it. A profile from an http subscription is not applied without the user's tap, and a provider's `direct` covering `0.0.0.0/0` or `::/0` is refused on any transport.
