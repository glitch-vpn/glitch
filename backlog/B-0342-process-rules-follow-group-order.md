# B-0342: Process rules follow the order of the rule groups

Domain: vpn, data
Kind: idea
Weight: gets in the way
Found: 2026-11-05, the person, on the line «The first group that applies wins» under the routing groups
Related: B-0341, B-0331, B-0320, B-0246

## What happens

On the desktop bridge the core resolves `process:` rules from one flat map, `block` > `direct` > `proxy`,
whatever group or tier a rule came from (`docs/map/vpn.md`, *Both rule sets always reach the engine*). A
lower group's `process → block` beats a higher group's `process → direct`, and a process rule decides
before any other group's rule for the same flow — so the line the routing screen shows, that the first
group that applies wins, is untrue for process rules.

## What should happen

The person, 2026-11-05: make the line true. A process rule takes its place in the order: a flow from the
app meets every group above the one that names it, and the first group that names the app decides its
outcome among process rules.

## Notes

A shape that fits both engines: the core already tags a process flow when it enters the engine (the
force-proxy and force-direct inbounds of B-0331). Tag it with the tier of the group that named it as well,
and give each such inbound the tiers above that group followed by the process outcome — inbound conditions
on xray, `IN-NAME` sub-rules on mihomo. Between two process rules for the same app the app picks the first
group's, as it does for Android's `app:` rules. xray's own `process` matcher does not help on the bridge:
the engine sees tun2socks, not the app.

Built on B-0246's single sing-tun layer. sing-tun has no process lookup of its own (the spike): xray keeps
the core's `procname` and needs tier-aware tags; native mihomo already reads `PROCESS-NAME` in rule order,
so its half is to keep a process-direct app meeting every block.
