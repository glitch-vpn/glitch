# B-0666: The app does not know three links core v0.2.39 refuses on xray

Domain: vpn
Kind: defect
Weight: gets in the way
Found: 2026-12-06, the coordinator, bumping the plugin pin to v0.2.41 (core v0.2.39)
Related: B-0460, B-0664

## What happens
Core v0.2.39 refuses on xray an xhttp link whose `extra` is not JSON, whose `downloadSettings` lacks an address, a
port or an xhttp transport, or whose `extra` holds an `env:` value. One refused link fails the whole xray pool, and
the app's own checks (`xrayCarries`, `engineCarries` in `lib/data/vpn/engine_support.dart`, `narrowToEngine` in
`lib/data/repositories/active_connection.dart`) do not know these three, so `auto`, Auto across providers and
Favourites' Auto put such a link into an xray pool and the whole connect fails instead of leaving that link out.

## What should happen
The app's checks refuse the same links the core refuses, by the same rules: `auto` moves such a group to an engine
that carries it or to none, a pool leaves the link out and names it as left out, and a pinned engine keeps the rest.
What mihomo does with the same `extra` is checked against the core's mihomo parser, not assumed.

## How to see it
A subscription with two VLESS xhttp servers, one with `extra={"downloadSettings":{"port":443}}`; connect Auto across
the provider on xray.

## Evidence
`docs/map/vpn.md`, the paragraph on what xray refuses; libglitchcore commits `e5d0d55`, `ab42bc8`, `5fda65a`.

## Notes
Before v0.2.39 the first link crashed the core on its first dial, and an `extra` that was not JSON was dropped
silently, so such links never worked; the change is that one of them now fails its pool.

## Card
Goal: the app refuses on xray exactly the links core v0.2.39 refuses there, so `auto`, Auto across providers and
Favourites' Auto leave such a link out instead of failing the whole pool: an xhttp link whose `extra` is not JSON
(decoded once; a doubly encoded one is read when the once-decoded text is not JSON), whose `downloadSettings` lacks
an address, a port or an xhttp transport, or whose `extra` holds an `env:` value in a field xray expands from the
environment. The app reads a link's query as the core's shared reader does (pairs split on `&` only, standard
decoding, a `%` that is no escape kept), so a raw `%` or `;` neither drops a pair nor reads differently on the two
sides. mihomo: whatever the core's mihomo parser does with the same links, the app's `mihomoCarries` says the same.
Out of scope: the managed path's own refusals (capability off); any other engine rule.
Domains: vpn — `lib/data/vpn/engine_support.dart` and the readers it uses; `docs/map/vpn.md`'s paragraph on what
xray refuses (drop «the app's checks below do not know these three yet (B-0666)»).
Contract: libglitchcore v0.2.39 — `internal/xrayconfig/xrayconfig.go` (`parseXHTTPExtra`, `validateXHTTPDownload`),
`internal/xrayconfig/xhttp_environment.go`, `internal/sharelink/sharelink.go` (`ParseQuery`), and the mihomo side in
`internal/mihomoconfig/`. The rules are the core's, case for case; a disagreement found is reported, not invented.
Design: none. Copy: none (a link left out is already named as left out).
Flows: the flow sections `dart run tool/areas.dart --files <changed files>` names.
Done when: a test per rule and per engine, with the core's own cases (a raw `+`, `%` and `;`, a doubly encoded
`extra`, `downloadSettings` with each field missing, `env:` at each place xray expands it, and ordinary links unchanged);
`narrowToEngine` leaves such a link out of an xray pool in a test; `flutter analyze` clean; areas `--check` and the
named tests outside `test/golden` pass; `dart run tool/merge_task.dart <branch> --dry-run --no-tests` passes.
Base: oss at f58d14543
