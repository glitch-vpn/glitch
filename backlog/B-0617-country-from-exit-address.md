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

An online lookup service is refused by the no-phone-home rule. The exit's address is better than the
server's own: a server behind a CDN resolves to the CDN's country, its exit does not.

The person, 2026-12-02 (q63): an online echo that names the country is preferable, since the trouble
with a bundled database is not its size but its freshness — a small provider's hoster buys a subnet, and
the databases catch up with where the server really is only months later. The review found that a held
geoip file carries only the codes some rule reads, so the local lookup finds almost nothing. Proposed:
the core's echo asks Cloudflare's trace (`ip=` and `loc=`), with ipify only when it fails, and the
country is refreshed on every answer rather than learned once.

## Card
Goal: A server whose name carries no flag gets its country the first time it carries a session: the
exit's IPv4 (or IPv6 when only that is known) from the core's echo is looked up in the geoip file held
on the device, and the two-letter country found is stored as the server's country.
Out of scope: fetching a geoip file when none is held (waits on the person, q63 on the questions page:
the built-in v2fly file is 22.7 MB); a pool or Auto session, whose carrying member the app does not
know (`LiveBalancedPool`); any change to how a country is drawn; an online lookup of any kind.
Domains: data — the refresh in `ConfigRepository` (`config_repository.dart` ~376 writes
`Value(fresh.countryCode)` when `namedByProvider`) keeps a stored country when the fresh name carries
no flag, and takes the fresh one when it does; a setter that stores a learned country only on a row
whose country is null. vpn — a lookup over a GeoIPList buffer (`lib/data/geo/geo_dat.dart` already
frames its records): the first record whose tag is a two-letter country code and whose CIDRs hold the
address; tags that are not countries (`private`, `cloudflare`, `google`, `telegram` and the like) are
skipped. The session side — on an echo answer (`ExternalAddressesController` in
`lib/data/live_session.dart` listens to `onExternalIpChanged`) while the live session is
`LiveSavedServer` whose server has no country, read the held geoip blob, look up, store.
Contract: none. One mechanism: the country stays `servers.country_code`, the one column every reader
already draws; the learned country is written there, so no reader changes and no schema change.
Design: none.
Copy: none.
Flows: the flow sections `dart run tool/areas.dart --files <changed files>` names.
Done when: `flutter analyze` clean; `dart run tool/areas.dart --check` passes; the area tests pass;
new tests show: a lookup over a made-up GeoIPList finds the country for an IPv4 and an IPv6 address,
skips a non-country tag that also holds it, and finds none for an address outside every record; an
echo answer stores the country on a flagless saved server, leaves a flagged one alone, and does
nothing for a pool or with no geoip file held; a refresh keeps a learned country when the fresh name
has no flag and replaces it when the name gains one. `docs/map/data.md` (the emoji paragraph and the
refresh rule) and `docs/map/vpn.md` (the echo bullet) say what is true now.
Base: oss at 0082d7ae1
