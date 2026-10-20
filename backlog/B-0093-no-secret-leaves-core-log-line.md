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
