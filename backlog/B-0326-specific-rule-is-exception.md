# B-0326: Inside a group, a broad category beats a single site by outcome

Domain: vpn, data
Kind: decision
Weight: gets in the way
Found: 2026-10-28, the person's review of how strict the rules are against other clients
Related: B-0320, B-0216
Milestone: B-0068 (M2)
Lands in: libglitchcore (the tier order), then the plugin, then this app

## What happens

Within a group `block` beats `direct` beats `proxy` by outcome, so «`geoip:ru` → direct» and
«`domain:vk.com` → through the VPN» in one group send vk.com direct, however the lines are placed; the
only way out is a second group above.

## What should happen

The person, 2026-10-28: a site named on its own inside a category with the opposite outcome is an
exception to it, whoever wrote the rules, with no dragging and no conflict marks. Inside a group the
matchers reach the engine sorted by how specific they are: `full:`, then `domain:` (longer first), then
`keyword:` and `regexp:`, then `geosite:`; for addresses, a bare IP or CIDR (narrower first) before
`geoip:`. At equal specificity `block` beats `direct` beats `proxy`, as now. Between groups the group
order still decides (B-0320). Per-app VPN flows keep their order (kill-switches, every tier's block,
local networks, proxy), the blocks inside it sorted the same way. Tests on both engines' real routers.

## Done

Released in core v0.2.9, plugin v0.2.9; the app pins it and refuses unpaired parentheses as the core does.
