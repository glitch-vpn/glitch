# B-0669: The app asks the core which engine carries a link, instead of keeping a copy of its rules

Domain: vpn
Kind: debt
Weight: gets in the way
Found: 2026-12-06, the build and review of B-0666
Related: B-0666, B-0305, B-0667, B-0668

## What happens
`lib/data/vpn/engine_support.dart` is a second copy of what the core's parsers refuse, so `auto` and the pools leave
out what an engine would refuse. Each core change has to be mirrored by hand, and B-0666's builder found older
differences still standing: on xray the header and skip-verification guards, Trojan's security default, VLESS's DNS and
encryption checks; on mihomo VLESS encryption and VMess outside xhttp. One refused link fails a whole pool, so each
difference is a pool that fails instead of leaving a link out.

## What should happen
Decided by the person on 2026-12-06 («if it makes the code simpler, yes; make sure mihomo comes out the same»): the
core answers, for a list of links, which engines carry each one and why not, from the same path an engine start takes
(xray's and mihomo's own config builds, without starting an engine), exported through the plugin; the app calls it and
the second copy in `lib/data/vpn/engine_support.dart` (`xrayCarries`, `mihomoCarries`, its own readers of queries,
`extra` and addresses) goes. Before v1. mihomo must come out exactly as a mihomo start would.

## How to see it
B-0666's reviewer ran the core's own functions and the app's code over 107 raw queries (`cases.json` with a Go and a
Dart runner, session scratchpad `b0666-review/`): the shape of the shared test.

2026-12-06, the review of B-0662's app step: the core lets a VLESS link through without TLS when its `encryption` is
anything but none (VLESS encryption; `internal/xrayconfig/xrayconfig.go` ~277 at v0.2.40), and the app never reads
`encryption`, so such a link to a public address stays off xray. The app is stricter there, which is safe.

## Notes
The core is a pinned dependency: the case file lives in the core, and the app reads it at the pinned version, or each
side keeps a copy checked against the other's tag; decide when the card is taken.

## Plan, 2026-12-06 (read at core v0.2.40, xray 919d0ae8eb54, mihomo v1.19.34)
Where engines refuse a link: xray in the core's build (`xrayconfig`), in xray's own conf Build (REALITY keys and
transports, link `fp`, `pcs`, VLESS flow and UUID, SS empty password) and at `core.New` (an invalid SS-2022 key); mihomo
in the core's build (`mihomoconfig`) and in `config.ParseRawConfig` → `adapter.ParseProxy` (REALITY pbk/sid, long flow,
SS cipher, hy2 obfs/pin/hop, TUIC pin, WireGuard keys/reserved/address). Engine start refuses nothing per link. Some links
are refused by nothing and fail at dial (B-0667, B-0668, an unknown fp falling back to plain TLS, a bad VLESS pin): the
core's builder refuses those itself first. The app's copy misses many real refusals on both engines (each fails a pool)
and is stricter in a few places.
Export: `CheckLinks(requestJSON)` in `main.go`, in the calling process, capability `linkCheck`; input
`{"links":[...],"fingerprint":""}` (the fingerprint is the one setting that changes a verdict); output per link per
engine `{carried, laterHop, code, detail}` with codes `not_in_build`, `protocol`, `malformed`, `unsupported`, `unsafe`,
`invalid`, `engine` (an engine refusal the core gave no reason for: a core gap). The same path as a start:
`xrayconfig.CheckLink` = outbound build + `ApplyFingerprint` + `Build()` + `core.New`, never started; `mihomoconfig.CheckLink`
= the shared proxy build + `ParseProxy` + `Close` (as the pinger does). A case file in the core (seeded with the 107
queries of B-0666's review and every refusal above), each verdict checked against the full start build; a benchmark
(under 1 ms per link per engine). No network, no lookup, no engine start.
App: the group rules stay (`selectEngine`, `poolEngine`, the pinned engine, `sessionEngine`, `asPoolLink`); verdicts
come from a provider fed by the config groups and the fingerprints in use, cached by (link, fingerprint); a connect
awaits a fresh check. `engine_support.dart` loses `xrayCarries`, `mihomoCarries` and every reader; `xray_xhttp_extra.dart`
and `httpProxyPinIsReadable` go; `_xrayChainProtocols` becomes `laterHop`; the tests become policy tests over verdicts.
Order: B-0667 and B-0668 in the core first, then this card's core part and a release, then the plugin (ffigen, a
`checkLinks` wrapper), then the app.
Decided by the coordinator, open to the person's objection (2026-12-06): a new export rather than a flag on
`MeasurePings`; names are not looked up (as the app does today); nothing is shown as left out until the core answers,
a connect waits for the answer, and no fallback copy is kept.

## Review, round 2 (2026-12-07)
Both reviewers approved the core's round 2 (bc20bc2). One contract point for the plugin and the app: `laterHop` is
decided apart from `carried`, so a verdict can refuse a link for the pool (`carried: false`) and still say
`laterHop: true` — a named hop keeps the link's own fingerprint where the pool applies the request's. The app's policy
reads the two separately. Round 3 makes a raw INI answer `protocol` on xray (it said `malformed`), aligns the core's
own `detail` texts, and completes the core's docs.
