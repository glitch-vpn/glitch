# B-0312: A provider's routing profile with one bad entry is refused whole

Domain: data
Kind: decision
Weight: gets in the way
Found: 2026-10-28, the person's review of how strict the rules are against other clients
Related: B-0082
Milestone: B-0067 (M1)

## What happens

One unusable matcher (a bad regexp, a `geoip`/`geosite` code the files lack) refuses the whole provider profile, which also drops the provider's blocks. It contradicts the rule that one bad entry never discards a good batch (`docs/map/data.md`, *Failures*).

## What should happen

Only the bad entry is dropped; the rest of the profile applies, and the subscription's status line says how many entries were left out. The published pages say so.

## Card
Goal: A provider's routing profile with a bad entry applies without that entry; the rest of the profile stands.
Out of scope: showing the count on the subscription's status line (UI, with B-0340/B-0341); the published pages' text (the coordinator, docs repo).
Domains: data — profile parsing and delivery keep the good entries and record how many were dropped, stored with the group so the UI can show it later
Contract: the dropped count on the stored group (name it in the domain's words)
Design: none
Copy: none
Flows: from `dart run tool/areas.dart --files <changed>`
Done when: tests for a profile with one bad rule, one bad geo address and one bad resolver each keep the rest; areas' tests, `flutter analyze` clean; docs/map/data.md says the new rule
Base: oss at 14ef9f86

## Decisions, 2026-11-05

The person: a profile is never refused whole for a bad geo address. The rules reading that file fall
back to the default geo database rather than being dropped (a category the default lacks is then a bad
entry of its own). The published pages are rewritten at the pre-release, not now.
A dropped `proxy` or `reject` exception may leave a broader `direct` matching more: the person accepts it
as the provider's mistake (2026-11-05).

## Done

963c220e (schema v22, `rule_groups.dropped_entry_count`), 04f4cd5b, e3ed922d, e5875fa4, 75aa6d57. A
provider's profile keeps its good entries; a bad one is dropped and counted with the group. A bad geo
address is dropped alone and its rules read the default geo files. The count is not shown yet
(B-0340/B-0341). The published pages are rewritten at the pre-release. Whole suite green (3229).

## Cost

- fullstack (Sonnet, the type's effort): about 275k tokens over three rounds, about 36 min.
- domain-reviewer (Opus, xhigh): 192k tokens, 11 min; 1 blocking finding (the /0 spelling).
- security-reviewer (Opus): 271k tokens over two rounds, 11 min; 1 critical (the /0 spelling), then
  1 critical in kind (a cover with a hole in unrouted space).
