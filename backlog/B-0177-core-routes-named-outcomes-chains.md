# B-0177: The core routes a rule to a named server or group, and chains servers

Domain: vpn
Kind: idea
Weight: blocks a release
Found: 2026-10-20, the v1 implementation plan
Related: B-0181, B-0182, B-0183
Milestone: B-0068 (M2)
Depends on: B-0181
Size: L
Lands in: libglitchcore, glitch_vpn_core_plugin, then a new ref here

## What happens

Tiers carry block, direct and proxy only, with one proxy pool per session.

## What should happen

Tiers gain named outcomes (`proxy:<group>`), and the core builds one outbound or group per name; a chain
is xray's `dialerProxy` and mihomo's `dialer-proxy`. The plugin's routing types carry both, and its
example app shows them.

## Plan, 2026-10-28 (read at core 2b3f5b6, plugin 5d236bf, app schema v20)

Contract. The app stores targets by id, the core never sees names: a user's server by `servers.id` (A2
makes a provider's rename keep the id: match by exact `rawLink`, then by the link without its name part
when unique on both sides; a changed credential or endpoint is another server); a user's group by
`providers.id` (that provider's balancer); a provider's own profile rule `proxy:<name>` by the delivered
link name, resolved at every connect against that provider's own servers only. A chain is 2–3 servers
(core cap 4), no server twice, hops are servers only (xray's `dialerProxy` takes outbound handlers only);
the last hop exits; no `app:` or `process:` matcher takes a named outcome. In-tier precedence: block >
direct > routes (in order) > proxy. A missing target — row gone, any hop gone, name unresolved, or the
session's engine cannot carry it — goes to the core as block at the same tier and the row is marked;
never Proxy or Direct, a chain never shortened; the core refuses a start whose route names an undefined
id (both engines fail closed there too).

Engines. xray: a server is an outbound `rt-<id>`, a group a balancer `rb-<id>` over `rg-<id>-<i>` (no tag
may start `proxy-`; ids `[a-z0-9]`; the observatory selector gains each group prefix; a group's
`FallbackTag` is its own member), a chain sets `sockopt.dialerProxy` on hop i to hop i-1 — never
`proxySettings` (removed); later hops are not pre-resolved and carry no `domainStrategy`; Windows /32
pins (`DialIPv4s`, B-0179's permit list) hold entry hops and directly dialled named servers only; stats
sum directly dialled tags; named tags stay out of `res.Servers`/`OutboundTags` and the pool's
fingerprint (each named link carries its own). xray chains only vless, vmess, ss, trojan. mihomo: extra
proxies, a group per target with the session strategy, `dialer-proxy` per hop (parse refuses a missing
one or a cycle); generated names after `ProxyNames(links)` and `reservedNames`; chain traffic counted
once; a UDP-based later hop's host is resolved locally (to verify). awg takes no routes.

Intent. Core opts gain `routingTargets` `{version:1, servers:[{id,link}], groups:[{id,servers}],
chains:[{id,hops}]}` and a tier field `routes:[{to,match}]`; per-session ids `^[a-z0-9]{1,16}$`; the core
refuses an unknown version, a duplicate or unknown id, an empty group or chain, a chain out of 2..cap, a
repeated hop, `process:` in a route, over caps (64 servers, 16 groups, 16 chains), a link the engine
cannot build. The tier decoder uses `DisallowUnknownFields` so an older core refuses `routes`; capability
feature `routeTargets`; core v0.3.0. Plugin: `VpnRoutingTier.routes`, `VpnRouting.targets`, unchanged
opts without them (byte-identical, tested), refusals `UNKNOWN_ROUTE_TARGET`, `ROUTES_NOT_SUPPORTED`,
`routeTargetsSupported()`; plugin v0.3.0.

App. Schema v22 (v21 drops `rejected_since`, B-0316): `RuleOutcome.route` (not proxy plus a column — `replaceUserRulesForOutcome(proxy)` would
drop them), `RuleTargets` (ruleId PK cascade, kind server/group/chain/providerName, providerId set-null,
name) and `RuleTargetHops` (ruleId, position, serverId set-null, label); migration creates the tables;
`ruleFault` refuses `app`/`process`→`route`; the text view leaves route rules alone; the profile parser
reads `proxy:<name>` (A3). Assembly (A4) resolves targets into links with their fingerprints, chooses the
engine over the pool's and the named links (pool first), turns a missing or uncarried target into block,
gives `ruleSupport` reasons, sends no routes to awg.

Cards, in order: D1 = B-0181 (draft routing.md, the person approves, publishes with B-0183); C1 routing
types, parse, validation (first); C2 xray and C3 mihomo builders (parallel, after C1); C4 wiring,
capability, smoke, core v0.3.0; P1 plugin (after C1's contract, tagged after C4); A1 schema v22 and A2
rename-keeps-id (now, parallel); A3 profile `proxy:<name>`; A4 assembly; A5 pin; B-0182 design (now —
needs only the semantics); B-0183 UI. Smoke for C4: the exit sees the connection from hop 1, never from
the client; with hop 1 down chained traffic fails and never goes via the pool or direct; a named server
reaches its own server, not the pool's exit — on both engines.

Questions for the person: q56–q61 on the questions page (2026-10-28). Decided by the coordinator: chain
cap 3 hops, groups are not chain hops (xray cannot), a named server the engine cannot carry blocks and
is marked, B-0181 moves to M6 and publishes with B-0183, route rules are left out of an export until
B-0041 is decided.

## Decided by the person, 2026-10-28

- A missing target (deleted server, server the provider dropped, chain that lost a hop) blocks what the
  rule matches, and the rule is marked in the list (q56).
- A provider's routing profile may name its own servers, `proxy:<server name>`, looked up among that
  provider's servers only; no groups or chains in a profile (q57).
- Several of a provider's servers with the name a rule gives form one group, balanced like any group
  (q58).
- With AmneziaWG pinned, the app connects and marks route and chain rules as not carried by the engine,
  as it does ordinary rules on awg (q59).
- A provider's change of a named server's key or address makes the target missing (q56); a rename keeps
  it (A2) (q60).
- A UDP-based hop (hysteria2, tuic, wireguard) after the first is allowed in a chain on mihomo; its
  host's DNS lookup leaving outside the tunnel is measured in C3's smoke and stated in the docs (B-0181)
  rather than refused (q61).

## q61 reopened, 2026-10-28

The person asked to reconsider the UDP later hop, since its DNS lookup outside the tunnel names the next
hop. Proposed, waiting on the person: a UDP-based later hop is allowed only when its address is an IP
literal (no lookup at all); one named by host is refused by the core and marked in the app.

The person decided q61, same day: every later hop's host name is resolved through the first hop, never
outside the tunnel, whatever the mix of names and addresses in the chain. A UDP-based later hop is then
allowed; C3's smoke shows no lookup of a later hop leaves outside the tunnel.
