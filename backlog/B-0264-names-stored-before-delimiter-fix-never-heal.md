# B-0264: Server names stored before the flag-delimiter fix never heal while the provider answers 304

Domain: data
Kind: defect
Weight: gets in the way
Found: 2026-10-26, the phone walk after B-0256 (d3c7fce1)
Related: B-0258
Milestone: B-0071 (M5)
Size: S

## What happens

A refresh rewrites a kept server's name and country (5afeacb), but only when the response carries a
body (`subscription_refresher.dart`, `ApplyBody`). A provider that sends an `ETag` answers the stored
validator with 304, so the servers are never re-read: names stored before 62ea90c keep their leading
«| » for as long as the provider's list does not change, while «Updated» moves on.

## What should happen

A schema step clears the stored validators (`etag`, `last_modified`) of every subscription, so the next
refresh of each fetches the whole body and rewrites the kept rows. A migration test from v16.

## How to see it

The phone: a subscription added before 62ea90c whose provider sends an `ETag`; refresh in K11; the
names still start with «| ».

## Done

b62e5b3: schema v17 clears every subscription's stored `etag` and `last_modified`, so the next refresh
of each fetches the body and rewrites the kept rows' names; geo files keep their validators.
