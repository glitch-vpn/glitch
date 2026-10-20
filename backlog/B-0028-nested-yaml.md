# B-0028: Deliberately nested YAML parses superlinearly

Domain: data
Kind: defect
Weight: cosmetic
Found: 2026-08-12, backlog item 46
Related: B-0006
Milestone: B-0067 (M1)
Size: S

## What happens

A body of tens of thousands of nested lists parses superlinearly and yields no servers. Measured: a
real 8 MB subscription parses in about a second; nesting 4000 deep costs 32 ms and climbs. The worker
isolate, an `on Object` boundary that turns a dead worker into a transient failure, and one in-flight
isolate per provider already contain it.

## What should happen

A shape guard before `loadYaml` refuses a document nested past what any real subscription holds.
