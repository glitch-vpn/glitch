# B-0093: No secret leaves the core in a log line

Domain: vpn
Kind: debt
Weight: blocks a release
Found: 2026-10-20, the v1 implementation plan
Related: none
Milestone: B-0068 (M2)
Depends on: nothing
Size: M
Lands in: libglitchcore, glitch_vpn_core_plugin, then a new ref here

## What happens

Nothing redacts at the source, and xray's `MaskAddress` is never set.

## What should happen

One scrubber on the core's single sink, before any payload is built, removes UUIDs, WireGuard and
Reality keys, passwords, URL userinfo and query tokens, and whole share links. The plugin asserts it
against recorded real lines, redacted before they are committed.

## Evidence

2026-10-21, core lane A2: `outboundFromLink` (`internal/xrayconfig/xrayconfig.go:180`, `parse link: %w`) and the url.Parse errors returned as-is in `mihomoconfig.go` (around :560 and :651) carry the whole link, credentials included, into the error event.

## Done

core main 6e96933: `logfmt.Scrub` runs on every line and error text before it leaves; url.Parse errors drop the link at the source; tested on recorded real lines and a smoke check that found 10 leaks before. Reviewed per commit by the core's own safety and style reviewers.
