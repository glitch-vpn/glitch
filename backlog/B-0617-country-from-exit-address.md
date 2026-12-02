# B-0617: A server with no flag in its name learns its country from the exit's address

Domain: data, vpn
Kind: idea
Weight: gets in the way
Found: 2026-12-02, the person, walking an AmneziaWG config whose name carries no flag
Related: B-0469

## What happens

A server's country comes only from a flag emoji in its name (`docs/map/data.md`, the paragraph on
emoji). A config the user pasted, or a provider's server named without a flag, shows no country
anywhere, though the core already reports the exit's address on every connect.

## What should happen

The first time a server with no country carries a session, the exit's address the core reports is
looked up in a geoip file on the device, and the country found is stored on the server. Nothing leaves
the device for it. A flag in the name still wins.

## How to see it

Add an AmneziaWG config named without a flag to My servers, connect, and look at the row.

## Notes

A lookup service the app called on its own would break the no-phone-home rule; the echo the core already
sends through the tunnel is the exception that rule names. The exit's address is better than the server's
own: a server behind a CDN resolves to the CDN's country, its exit does not.

The person, 2026-12-02 (q63): an online echo that names the country is preferable, since the trouble
with a bundled database is not its size but its freshness — a small provider's hoster buys a subnet, and
the databases catch up with where the server really is only months later. The review found that a held
geoip file carries only the codes some rule reads, so the local lookup finds almost nothing. Proposed:
the core's echo asks Cloudflare's trace (`ip=` and `loc=`), with ipify only when it fails, and the
country is refreshed on every answer rather than learned once. The person agreed the same day: the
request goes through the tunnel, so Cloudflare is reached from the exit, not from the user's network.

## Card
Goal: The core's echo names the exit's country with its address, and a server whose name carries no flag
shows that country, refreshed on every answer. A flag in the name still wins.
Out of scope: any lookup the app makes itself; the diagnostics' check addresses; how a country is drawn.
Domains:
- core (`libglitchcore`, `internal/core/ipresolve.go`): the echo asks Cloudflare's trace by address —
  `https://1.1.1.1/cdn-cgi/trace` for IPv4, `https://[2606:4700:4700::1111]/cdn-cgi/trace` for IPv6 —
  reading `ip=` and `loc=`; only when that fails in a round, ipify (`api.ipify.org` / `api6.ipify.org`) as
  today. `loc` values that are no country (`XX`, `T1`) report none. The IPv6 decision keeps its meaning: a
  family's echo «reached its host» when either host answered. The event (`externalIPState`) gains the
  country per family. The plugin's echo address options go if nothing but tests uses them (delete rather
  than deprecate); a test seam stays inside Go.
- plugin (`glitch_vpn_core_plugin`): `VpnExternalIp` carries the country per family; the echo address
  parameters of `connect()` go with the core's.
- app (after the release): the B-0617 branch drops the local geoip lookup (`geoipCountryOf`,
  `ExitCountryLearner`, `heldIpDigests`); the learner stores the echo's country — the IPv4's, else the
  IPv6's — on the carrying saved server on every answer, where the server's name carries no flag; the
  refresh rule and the learn-only-on-an-echo-answer shape stay. CLAUDE.md's hard rule and
  `docs/map/vpn.md` name the trace and the fallback.
Contract: `VpnExternalIp` with `ipv4Country` / `ipv6Country` (two-letter, upper case as Cloudflare gives
it, null when unknown), merged into the plugin and released before the app part starts.
Design: none.
Copy: none.
Flows: the app's flow sections `dart run tool/areas.dart --files <changed files>` names; the core's own CI.
Done when: the core's gate (gofmt, vet, `go test` of the compositions CI runs) passes with tests for the
trace parse, the `XX`/`T1` cases, the fallback after a trace failure, and the IPv6 decision unchanged; the
plugin's tests pass; a Windows build of the core on a local link (`LIBGLITCHCORE_LOCAL`) is walked
connected, showing the exit's country in the event; then the release chain; then the app part's tests.
Base: libglitchcore main at 224aef5 (v0.2.35), plugin main at 6087f2f (v0.2.38), oss at d75d806f3

## Done
libglitchcore v0.2.36 (1ef443f, fa02395): the echo asks Cloudflare's trace by address and reads the
exit's address and country, with ipify only when the trace does not answer; the IPv6 decision keeps its
meaning. glitch_vpn_core_plugin v0.2.39 (6f700c9, aaa6edc, 2243f12): `VpnExternalIp` carries the country
per family, two upper-case letters or null; the echo address parameters are gone. The app: a07cfe6d6
pins v0.2.39 and names the trace in CLAUDE.md's hard rule; 7d7f468d0 stores the echo's country on the
carrying saved server whose own link names none, on every answer, and keeps it across a refresh whose
name brings no flag. Walked on the phone with a local core build: the flagless AmneziaWG server took
the Netherlands from its exit, kept it across a reconnect, and a flagged provider server kept its flag.
The first attempt, a local geoip lookup, was dropped: a held geoip file carries only the codes rules
read, and the person preferred the echo's freshness (q63).

## Cost
- fullstack, Sonnet, the type's effort: four rounds, last context 203k tokens, about 105 tool calls,
  35 min in all (geoip lookup, review fixes, the switch to the echo, a per-connection test).
- domain-reviewer, Opus, xhigh: 192k tokens, 89 tool calls, 18 min; 1 blocking (a re-pick stored the
  previous pick's country).
- domain-dev for the core and plugin, Sonnet: 199k tokens, 53 tool calls, 24 min, with a review round.
- security-reviewer, Opus: 113k tokens, 38 tool calls, 11 min; no blocking findings, three fixed.
- qa, Opus, medium: Windows 138k / 52 calls / 6 min, blocked (no proxy mode, connect needs elevation —
  the coordinator's brief was wrong); the phone 187k / 68 calls / 12 min, six checks passed.
- Whole suite at the merge: 7507 passed.
