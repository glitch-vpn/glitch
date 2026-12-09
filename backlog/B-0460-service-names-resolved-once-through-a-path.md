# B-0460: Service names are resolved once, through the path the person chooses

Domain: vpn, data, app-ui, copy, design
Kind: idea
Weight: gets in the way
Found: 2026-11-15, the person, after B-0456
Related: B-0456, B-0457, B-0359, B-0380

## What happens

The names the app and the core resolve for their own work — a server's host and SNI, a subscription's
host, a DoH/DoT resolver's host (for a WireGuard outbound on mihomo it bootstraps through the system
resolver, B-0456's documented class) — are looked up wherever each piece of code happens to look them up:
some through the system resolver from the device, some inside the tunnel. «Download updates» (B-0359)
already chooses a path for subscription updates (direct, or through a server).

## What should happen

The person, 2026-11-15: ideally DoH/DoT and every server's and subscription's SNI and host are resolved
through one setting — today's «Download updates», renamed to fit (or a different shape, not yet decided).
nekobox has «resolve servers' and subscriptions' SNI once through the connection». Proposal to discuss:
one setting for the app's own traffic (subscriptions, geo files, resolvers' and servers' names) with the
path it takes — direct, or through a server — and the names resolved once per session along that path and
handed to the core as addresses (with the SNI kept), so nothing service-side asks the system resolver.

## How to see it

A WireGuard link on mihomo with a DoH resolver given by name; a server link by hostname; a subscription
refresh — each name's lookup path today.

## Notes

Needs: a name for the setting (copy), where the resolution runs (app or core; the core already resolves
server hosts for xray's `preResolveIPv4`), what «once» means across reconnects and roaming, and the design
of the setting and its sheet.

## Evidence

2026-11-16, the phone walk of core v0.2.19: on mihomo, a session with the server addressed by name
resolves the name plain to `1.1.1.1:53` over Wi-Fi from the app's uid. This happens in a burst at connect
and once a minute after that, and the log says `[DNS] resolve <server host> … from udp://1.1.1.1:53`. The
direct resolver the user set is not used.

## Decided, 2026-12-05 (q108–q112, the person)
- Design B: one setting for the app's own traffic (subscriptions, routing profiles, geo files, resolvers' and servers'
  names, the release check), resolved in the core along the chosen path, with one disclosed exception for the first
  hop (analysis: the session scratchpad's `b0460/report.md`).
- The first hop's name is resolved through the user's DNS (an IP-addressed DoH or DoT, directly, outside the tunnel),
  else the subscription's DNS, and through the device's resolver only when the user's DNS is the system's (the
  person's point: the device's resolver is the worst bootstrap — the ISP sees it and may spoof it). One disclosed
  lookup is acceptable.
- The daily release check follows the same path.
- When the chosen path does not answer, the app's own traffic waits (no fallback to direct), and the user gets a
  toast that the chosen server does not answer, with an action that opens the setting with it highlighted.
- «Direct» on Windows means the physical network, bound to its interface, whatever the tunnel's routes.
- Later, after v1 (the person): resolve every host once and keep the address across sessions (the SNI stays the
  name), re-resolving only when the stored address fails to connect. v1 builds B so its per-session cache can
  become that store without a rework.

## Design approved, 2026-12-05 (q115, q116)
- K50 and flow R (RM1–RM5, RS1–RS4, RP1, TV148–TV151), drawn on branch `worktree-agent-a85349192c6675cec`. The
  English name stays «App's own traffic»; the Russian is «Трафик приложения» (the person). The line under it names
  what a user recognises: «Subscriptions, geo files and server names» / «Подписки, геофайлы и имена серверов» (the
  person asked for subscriptions and geo files by name; the coordinator kept it concrete instead of «and the rest»).
- The default stays «Through a server — Auto». With no subscription and no server yet, Auto has nothing to go
  through and the app's own traffic goes directly, so the first subscription can be fetched; once a server exists,
  Auto applies. A server the user chose explicitly that is gone or does not answer makes the traffic wait, with the
  toast (q111). The old «Download updates» frames (NM17–NM22, NP15–NP17) give way to these.

## Plan and the coordinator's decisions, 2026-12-05
The build plan (contract, parts, risks): the session scratchpad's `b0460-plan/plan.md`, by Cursor's GPT-6.2 Sol. The
core changes: a per-session resolver with the bootstrap rule, the xray and mihomo adapters, Windows «Direct» bound to
the physical interface, the service's part; then the plugin; then the app's migration and transports, the copy and
K50. The biggest risk is an engine or a Windows redial resolving a name outside the chosen path: walks capture packets
for both the DNS path and the dial. Decided from q108–q116:
- A user who chose «Direct» for downloads keeps «Direct» after the upgrade (an explicit choice is kept).
- With the user's DNS on automatic (the system's), the first hop is looked up through the device's resolver (q109).
- When Auto's first candidate's name does not resolve, the next candidate is looked up by the same first-hop rule —
  the same disclosed exception, not a fallback to direct.

## Core A landed, 2026-12-05
libglitchcore main at 64df37d (13 commits, behind the disabled `ownTrafficV1` capability): the policy, the first
hop's bootstrap rule, the per-generation cache, the authenticated relay and the path-unavailable result. Built by
Codex (four rounds), reviewed by Gemini and Claude (through agy, then Cursor); the core's gate passed outside the
sandbox. Clear before the capability is enabled (Core B/C or the plugin): `activePolicy` stays set if a lent server
stops lending without an invalidation (`path.go:71-76`); `RegisterOwnTrafficBackend` attaches the process to the live
service's event stream (`owntraffic.go:37`); the reopen branch skips the resolvability check (`path.go:347-359`); an
older client DLL relays the new frame as status code 0. Reviews: the session scratchpad's `b0460-core-a/`.

## Core B, in review, 2026-12-05
Branch `b0460-core-b` in libglitchcore: Core A's four leftovers fixed with tests, and xray's own connects routed
through Core A behind the capability. Built by Cursor's GPT-6.2 Sol, finished by Gemini 4 Neon in agy when Cursor's
limit ran out; the core's gate and CI's extra variants (service integration, `with_tun2socks`) passed. Claude's review
found no blocker; its should-fix items went back to Gemini. Two of them the coordinator decided, from the plan:
- A later chain hop's name is resolved through the previous hop, never by the device's resolver, under «Direct» too:
  the previous hop is its transport, and the local network must not learn the exit server's name.
- Server dials accept private, loopback and 100.64/10 addresses as the tunnel does today (a server on the user's own
  network); rejecting such answers stays with origin requests (subscriptions, geo files and other downloads).
An established engine transport is not closed when the own-traffic generation changes (the plan); only later lookups
and redials take the new one.

A second Claude review and Grok's found more, and the third round (Gemini) answers them. A later hop's name now goes
to the previous hop as a name and that server resolves it, so a chain needs no DoH and works under «Direct»: the
coordinator chose this over the in-path lookup of the round before, open to the person's objection. The first hop's
answer is kept for the whole generation (q109). xhttp with `extra` is managed in full, `downloadSettings`' own address
and h3 included, and one outbound that cannot be managed fails alone. The same round fixes a defect of the released
core, in its own commit: a link's xhttp `extra` was decoded twice, so a `+` in it became a space and a `%` dropped the
whole `extra` without a word; it is decoded once now, and an invalid one is an error.

Left for the platform step: on Windows the app's `OwnTrafficCommand` never reaches the service, so the policy the
service's engines use is never the app's until that IPC lands.

## Core B landed, 2026-12-06
Pushed to libglitchcore `main` at `bd2c329` after eight rounds (builders Gemini, then GPT in Codex and Cursor;
reviewers Claude, Grok, GPT and Gemini, two or three a round, each on a model other than the builder's), the core's
gate with `go test -race` added, and CI.

Round 6 changed how a managed socket's life ends, as the coordinator decided after three rounds of races: no flow
decides it. Shared xhttp and gRPC connections are dialled under one request and handed to others, and nothing xray,
net/http or quic-go offers marks that handoff reliably. A socket now closes on its own TCP I/O error, after the setup
budget with no reply where the server speaks during the handshake (TLS, REALITY, QUIC, WebSocket, HTTPUpgrade, gRPC),
after QUIC's idle timeout with nothing received, when the runtime collects one xray dropped (the session holds it
weakly), and at session release. A socket left by a failed handshake closes seconds later instead of at once, as with
the capability off.

The branch also fixes the released core, each in its own commit: xhttp `extra` was decoded twice (a `+` became a space,
a `%` dropped it); `u.Query()` silently dropped a pair holding a raw `%` or `;`, now read through one reader in every
link parser; a `downloadSettings` with no address crashed the core on its first dial; an `env:` address in `extra`
made the core dial a value from the machine's environment (B-0664).

Clear before the capability is enabled: the recursion guard for lookups through `ActiveServer` still has gaps the
last reviews measured (a cycle across two endpoint keys, a retry after a failed dial, a gRPC connection that keeps its
first flow's identity, a rejoin on the same key that drops the other family's answer). Each ends at the lookup
timeout (5 s) and fails closed, nothing leaks, and no shipped code sets `ActiveServer` yet. Three rounds of dynamic
detection kept finding new paths, so settle it with a structural rule before then (an instance never resolves its own
server names through itself, or a lookup's carrier dial uses only resolved endpoints) rather than another detector.
Reviews and briefs: the session scratchpad's `b0460-core-b/`.
