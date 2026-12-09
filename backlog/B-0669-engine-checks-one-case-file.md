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
Both reviewers approved the core's round 2 (409d645). One contract point for the plugin and the app: `laterHop` is
decided apart from `carried`, so a verdict can refuse a link for the pool (`carried: false`) and still say
`laterHop: true` — a named hop keeps the link's own fingerprint where the pool applies the request's. The app's policy
reads the two separately. Round 3 makes a raw INI answer `protocol` on xray (it said `malformed`), aligns the core's
own `detail` texts, and completes the core's docs.

## Card (app)
Goal: the app decides which engine carries each link from the core's verdicts (plugin 0.2.43 `GlitchVpnCore.checkLinks`
over core v0.2.42), not from a copy of the core's rules: `xrayCarries`, `mihomoCarries` and their readers of queries,
`extra` and addresses leave `lib/data/vpn/engine_support.dart`; `lib/data/vpn/xray_xhttp_extra.dart` and
`httpProxyPinIsReadable` go; `_xrayChainProtocols` becomes the verdicts' `laterHop`.
Out of scope: the group rules themselves (`selectEngine`, `poolEngine`, the pinned engine, `sessionEngine`,
`asPoolLink`) keep their behaviour; no new screen or string unless a refusal code needs words the app does not have
(then the copywriter, before the code that shows it).
Domains: data — a verdict source and the policy over it (`engine_support.dart`, `route_targets.dart`,
`active_connection.dart`, `vpn_service.dart`, `diagnostics_run.dart`); app-ui only through the callers that read it
(`auto_left_out.dart`, `rule_support.dart`, the diagnostics controller).
Contract: one mechanism. A Riverpod verdict source fed by the links of the config groups and the fingerprints in use,
asking `checkLinks` in batches and caching by (link, fingerprint) in memory for the plugin version that answered; the
existing selection functions read a verdict lookup where they read the link today, so their shape and their callers'
stay. `carried` and `laterHop` are read apart (a link refused for the pool may still be a later hop). Until the core has
answered for a link nothing calls it left out; a connect waits for the answer for the links it starts with; no fallback
copy of the rules is kept. A check that fails as a whole (`LINK_CHECK_FAILED`) is a connect error shown as today's
engine errors are, never a silent fallback.
Design: none. Copy: none expected (see Out of scope).
Flows: from `dart run tool/areas.dart --files` on the changed paths; the engine selection is a high-risk area.
Done when: the pin is plugin v0.2.43; the old engine-support tests become policy tests over stub verdicts
(`debugCheckLinksJsonProvider`), with a test that a connect waits for the check and one that a failed check is an error;
`flutter analyze` clean; areas `--check` and the named tests pass, the whole golden folder if anything drawn moves;
`dart run tool/merge_task.dart <branch> --dry-run --no-tests` passes.
Base: oss after the plugin's tag v0.2.43.

## Decision, 2026-12-07 (the app step's reviews)
Both reviewers found that the app judged a chain's first hop by `carried` alone, while xray refuses a chain unless
every hop is one it can chain; a socks first hop would have failed the whole start. The coordinator decided that on
xray a first hop counts only with `carried && laterHop`.
Weighed: putting a list of chainable protocols back in the app would be the copy of the core's rules this card
removes; the exact answer belongs to the core (B-0680). The stand-in is stricter than the core — a first hop with an ECH
lookup or a browser dialer goes to block — but it can never send a start the core refuses, which is the failure that
costs a user their connection.


## Done
Core: libglitchcore v0.2.42 (`5306b57`), the `CheckLinks` export with its case file, checked against the full start
build. Plugin: glitch_vpn_core_plugin v0.2.43 (`514e8ad`), `GlitchVpnCore.checkLinks` and `LinkEngineVerdict.tryFromMap`.
App: `e8fbf88db..040360902` on oss, merged 2026-12-07. The app asks the core per link and engine; `xrayCarries`,
`mihomoCarries` and `xray_xhttp_extra.dart` are gone; a connect waits for the check (15 s at most) and a refused check is
an error; a rule's mark stays while verdicts reload. The first merge stopped on the settings tests, which hung for ten
minutes: the verdict source keeps the stored groups' drift query alive past the tree, and the test hosts now stand in for
those groups. `tool/areas.dart` named both tests for the changed files; the last rounds had not run the whole list.
Left: the core's exact first-hop verdict (B-0680), and timing the check on the TV stick.

## Cost
Core: fullstack (GPT-6.2 Sol in Cursor), four rounds; domain-reviewer (Claude Opus in Claude Code) and (Gemini 4 Neon
High in agy), two reviews and four rechecks between them. Plugin: two rounds in Cursor; Claude and Gemini, a review each
and a recheck. App: a first build in agy (Gemini 4 Neon High) that stopped at its five-hour quota, a round in Codex
(GPT-6.2 Sol) that stopped when the workspace ran out of credits, then two rounds of GPT-6.2 Sol in Cursor; reviews by
Claude, Gemini and Grok, a style review (Gemini 4 Neon Medium), and one rerun of the merge.
