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

## Card
Goal: A provider's `direct` that covers `0.0.0.0/0` or `::/0` is refused on any transport, not only from a routing link.
Out of scope: the http profile waiting for the user's tap — it needs a frame and copy, and goes with the routing redesign (B-0341).
Domains: data — the wide-CIDR rule applies to every provider profile, header or `autorouting`, http or https
Contract: none
Design: none
Copy: none
Flows: from `dart run tool/areas.dart --files <changed>`
Done when: tests for `0.0.0.0/0` and `::/0` direct from a header and from `autorouting` over https refused; areas' tests, `flutter analyze` clean; docs/map/data.md updated
Base: oss at 3a0677f4

## Done

70c7a33c, 6e9b359d, d67bebe3 (the wide-CIDR half). A provider's `direct` ip entries that name a
whole address family — any `/0`, or blocks whose union with unrouted space covers the family — and a
negated `geoip:` in `direct` are dropped on any transport; IPv4-mapped IPv6 literals are dropped from a
provider's `ip` rules. What a text check cannot stop is named in `docs/map/data.md`. The http profile
waiting for the user's tap moved into B-0341. Cost: shared with B-0312.
