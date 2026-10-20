# B-0137: The Routing Inspector

Domain: app-ui, vpn
Kind: debt
Weight: blocks a release
Found: 2026-10-20, the v1 implementation plan
Related: B-0063
Milestone: B-0073 (M7)
Depends on: B-0091, B-0094, B-0095, B-0195
Size: M

## What happens

Nothing shows where a connection went.

## What should happen

K24 (IP3, IM4): `setConnectionInspector(true)` while its tab or screen is open and off on leaving; the
RULE column only while the engine reports a rule (mihomo); the outbound tag in its outcome colour.
