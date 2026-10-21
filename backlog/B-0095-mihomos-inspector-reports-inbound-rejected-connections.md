# B-0095: mihomo's inspector reports the inbound and rejected connections

Domain: vpn
Kind: debt
Weight: blocks a release
Found: 2026-10-20, the v1 implementation plan
Related: none
Milestone: B-0068 (M2)
Depends on: nothing
Size: M
Lands in: libglitchcore, then a new ref here

## What happens

mihomo's inspector rows have an empty inbound, and a rejected connection is never reported.

## What should happen

`inbound` comes from the tracker's metadata; a REJECT match is reported as `status: rejected` with its
rule.

## Done

core main b1cc774: mihomo's inspector rows carry the inbound, and rejected connections arrive as `rejected` with the rule. Reviewed per commit by the core's own safety and style reviewers.
