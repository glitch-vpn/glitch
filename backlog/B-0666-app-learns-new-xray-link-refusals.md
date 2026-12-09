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
`docs/map/vpn.md`, the paragraph on what xray refuses; libglitchcore commits `6d2200b`, `b10595f`, `c454948`.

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
Base: oss at 3217bedf4

## Done
`d2dadcbed..bf603b756` (five commits), merged with the whole suite. The app reads a link's query as the core's shared
reader does and refuses on xray what core v0.2.39 refuses there: an xhttp `extra` that is not JSON (a doubly encoded one
read), a `downloadSettings` without an address, a port or an xhttp transport or with a mistyped field (`finalmask`'s
`quicParams` typed as xray's struct), an `env:` value where xray expands it, and JSON nested past Go's 10000 levels. A
Claude reviewer ran the core's own functions and the app's code over 147 raw queries: all agree. `auto` moves such a group
to mihomo when it carries the whole group, and a pool leaves the link out and names it. Found on the way: B-0667
(mihomo drops an xhttp link's extra), B-0668 (splithttp on mihomo dials TCP), B-0669 (no shared cases between the app's
checks and the core's parsers).

## Cost
fullstack (GPT-6.2 Sol in Cursor), two rounds; domain-reviewer (Claude Opus), review about 147k tokens and 47 calls,
recheck about 163k and 5 calls.
