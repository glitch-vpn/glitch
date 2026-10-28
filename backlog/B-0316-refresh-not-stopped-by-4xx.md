# B-0316: Automatic refresh stops after three days of 401, 403 or 404

Domain: data
Kind: decision
Weight: gets in the way
Found: 2026-10-28, the person's review of how strict the rules are against other clients
Milestone: B-0067 (M1)

## What happens

After 401, 403 or 404 the automatic refresh stops after three days (`responses.md`), though a 403 is often a censoring middlebox, and blocks last longer.

## What should happen

401, 403 and 404 slow the refresh to once a day and never stop it; only 410 stops it. The published pages say so.

## Done

482c3daf..d84f8b46 on oss; the provider page says so (docs repo).
