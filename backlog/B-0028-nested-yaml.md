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

## Card
Goal: A YAML document nested past what any real subscription holds is refused before `loadYaml`, with
the same failure a malformed document gets.
Out of scope: The worker isolate and its boundary, which already contain it.
Domains: data (`lib/data/sources/clash_document.dart`).
Contract: none.
Design: none.
Copy: none.
Flows: UC-06.
Done when: a test feeds a document nested past the limit and gets the refusal in bounded time; a
real-shaped large document still parses; `flutter test test/data/sources` green; `flutter analyze`
clean.
Base: oss at the commit that added this section.

## Done

a352c99. The defect the card measured was the smaller one: past about 5000 levels `loadYaml` overflowed
the stack, and `StackOverflowError` escaped the parser's `on YamlException`. The overflow is caught and
refused as a malformed document; below it reading costs tens of milliseconds on the worker. A 129-line
shape scanner was built first and replaced, because any place it read YAML differently would have
refused a real subscription.

## Cost

fullstack (Opus, medium): 144k tokens, 85 tool calls, 17 min over two rounds. No review: four lines of
code, read by the coordinator.
