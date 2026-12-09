# B-0025: Where the app still diverges from the published contract

Domain: data, vpn
Kind: debt
Weight: blocks a release
Found: 2026-08-21, the contract audit (38f–38p)
Related: B-0022, B-0023, B-0024, B-0026
Milestone: B-0077 (M12), pre-release
Size: S per line; 38j and 38k M

## What happens

Each line is app work against `docs/providers/` in `glitch-vpn/docs`, not a page to edit:

| | The contract says | The app does |
|---|---|---|
| 38f | `per-app-proxy-list` becomes `app:` rules in the provider's group | Not read |
| 38g | A profile's `name` is required, shown, and the key a later profile replaces by | Optional, stored, never shown; replacement is per subscription |
| 38h | At least one rule list is non-empty | An empty profile is accepted, and is how a group is emptied |
| 38j | A geo tag is checked against the file on import, a missing one marked | Checked against the inventory recorded at download, on the routing screen; an unfetched source reads as unverified |
| 38k | A refused entry is named in the error | Three failure channels are dropped and nothing is shown |
| 38l | `fallback-url` is not stored | Persisted on the subscription row, cleared by a later response that omits it |
| 38m | Redirects followed: 301, 302, 307, 308 | 303 is followed too |
| 38n | — | A slice failure connects with no geo databases at all, and no page says so |
| 38o | Unknown profile fields are ignored | A stray PascalCase key switches the document to the other shape, yielding an empty group |
| 38p | A body line carries the link form | The body line takes all four forms, as the header does |

## What should happen

Each line becomes a fix with a test, or — where the page is stale against a decision settled later —
the decision found first and the page corrected as one of the three legitimate edits
(`docs/map/data.md`, *The published pages are the spec*). The audit walks every claim on every page
to a test or a fix.

## Scope, 2026-10-20

Each line is fixed with its test inside B-0067: 38g with B-0026, where the page is corrected (B-0199)
and `name` is shown; 38h after 38g; 38l is the page's to correct, not the app's (below); 38k names every refused entry on a status line; 38j checks a geo tag when the
profile arrives. The audit of every claim is B-0080, B-0081, B-0082 and B-0083.

## Evidence

2026-10-21, B-0080, for 38k: the refresher hands on only a count (`RefreshOutcome.skipped`), passed on at `home_notifier.dart:393`; each entry's reason exists in `parseSubscriptionBody(...).failures` and never reaches the user. `subscription.md` does not say what range `profile-update-interval` has: the app takes any positive whole number.

2026-10-21, B-0080: a skipped test in `test/conformance/subscription_page_conformance_test.dart` holds this card's claim and reaches the missing API through `as dynamic` (a guessed name); the card that fixes it replaces that call with the real one and removes the skip.

## 38l, 2026-10-21

`responses.md` says the fallback is tried on every failed fetch, refused connections and timeouts
included, which needs the address from an earlier response: the app is right to keep it.
`subscription.md`'s «Not stored» is reworded with B-0199 as «never replaces the subscription's
address», and the conformance test skipped under this card is rewritten to that.

## 38k, 2026-10-23

Done on oss: `_attachProfile` (`subscription_refresher.dart`) surfaces a refused provider profile on
`RefreshOutcome.profileRefused` (`RoutingLinkProfileRefused`, `RoutingLinkRuleRefused`,
`RoutingLinkGeoAddressRefused`), `HomeController.refreshSubscription` hands on `RefreshRefusals`, and
`_refreshSubscription` (`home_screen.dart`) names each refused server entry with its reason
(`addConfig.rejectedEntry`) alongside any refused profile on the warning status line.

38h (an empty profile refused) and 38j (a geo tag checked on arrival, stored on the rule, schema v12, back-filled on upgrade) are done on oss, 2026-10-21.

## 2026-10-27

Done on oss: 38m (4f787aa8, only 301, 302, 307 and 308 are followed, on the subscription and the geo
transport), 38o (dbd20f60, a document with any of the native keys is read as native, so an unknown
PascalCase key no longer empties the group), 38p (6a372350: the page now names four forms for the body
line, as the app reads; the test follows the page), 38l (377ba70b, test only). 38h stands (an empty
profile is refused; withdrawal is `off` or `routing-enable`). Left: 38n in work (the page says a missing
tag reaches the engine as nothing; today the whole slice is dropped), 38f (`per-app-proxy-list`, size
M), 38g (show the profile's `name` on the group, with B-0026).

## 38n, 2026-10-27

The pinned core fails the start on a well-formed geo code the file lacks (mihomo's rule parse loads the
matcher, xray's router build loads the code; B-0218 covers only a malformed code). So the app slices
each file to the tags it holds and, at session assembly, drops every rule whose tag the sliced file
lacks — beside the dropping of a stored keyword that reads as another matcher (c4100ae) — so the core
never receives it; the routing screen keeps marking it (38j). Only the rule goes, never the geo set; an
unparseable file still fails. `an unsound slice names the file that lacks the tag` and `a slice that
re-reads to the wrong tag set blocks activation` in `geo_pipeline_test.dart` change with it.

## 38n, done 2026-10-27

ae183bde..e76c4632: each geo file is sliced to the tags it holds, a rule whose tag its own group's file
lacks is dropped before the core sees it, and a connect whose user geo rules have no files is refused.
Walked on d3c7fce1 (xray): a user's `reject geosite:category-ads-all` refuses its domains, a rule naming
a missing tag drops only itself, and an install over an older build rebuilds the slice (AF-03). mihomo
is covered by the core-side probe, not walked live: the phone has no mihomo server.

## 38f, decided by the person 2026-10-28 (q54)

Read `per-app-proxy-mode` and `per-app-proxy-list` together, as Happ sends them; only `bypass` acts: the
listed apps become `app:` rules with the outcome direct in the provider's group; `on` and `off` do
nothing. The list is Happ's: comma-separated, spaces and [brackets] trimmed; an entry that is not a
valid Android package name is dropped and named on the status line. A response without the header
removes those rules from the group. Android only; on Windows the list is kept and has no effect.
`routing.md` says so in the same change.

## 38f, done 2026-10-28

defacc0b..e35fe2a6: `per-app-proxy-mode: bypass` with `per-app-proxy-list` puts the listed apps as
`app:` direct rules, marked (schema v20), in the provider's group; Android only; bounded (500 apps, a
package name of 255, the whole list `providerAppListTextLimit`) and read in linear time; a dropped entry
is named; a group switched off or a failed write keeps the old validators so the list is read again.
Security-reviewed twice with probes; the conformance test runs. `routing.md` in the docs repository
says so (local commit ad25c04). Whole suite green (2989).

## Card
Goal: Every line of the table above is fixed with a test, or settled as the page's to correct.
Out of scope: 38g and 38h (they wait on B-0026/B-0199 — report what they need); the published pages themselves (rewritten at the pre-release — list the corrections they need instead).
Domains: data (subscription and profile intake, the refresher, redirects, the geo slice failure)
Contract: none
Design: none — where a line needs something shown (38k's named entry, 38n's warning), report the screen and copy it needs rather than drawing it
Copy: none in this card
Flows: from `dart run tool/areas.dart --files <changed>`
Done when: 38f, 38j, 38k (data half), 38m, 38n (data half), 38o, 38p each fixed with a failing-first test, or argued as the page's to correct; the skipped conformance test (B-0080) unskipped with the real API; areas' tests and analyze clean
Base: oss at the commit the launch names

## Audit, 2026-11-05

Every data line was already fixed before this card was taken again: 38f e35fe2a6, 38j (checked on
arrival, schema v12), 38k (`RefreshRefusals`, named on the status line), 38l kept by design, 38m 4f787aa8,
38n ae183bde and e76c4632, 38o dbd20f60, 38p 6a372350 (the test follows the corrected page); the
conformance suites pass (1414). Left: 38g's label — the provider group shows its profile's `name`
(B-0026, decided) — lands with B-0341's group rows; 38h and the page corrections wait for the
pre-release: `subscription.md`'s «Not stored» for `fallback-url` becomes «never replaces the
subscription's address»; publish the local `routing.md` rewording (docs ad25c04); `routing.md` says an
empty profile is refused and a provider withdraws by `off` or `routing-enable: 0`; `name` is not the
replacement key (B-0199); `profile-update-interval`'s range is stated or left open.

## 38g, checked 2026-11-10

On d3c7fce1 the provider's group is labelled by its profile's name (`glitch-ru-direct`), as
`RuleGroupWithRules.label` takes `group.name` first. Its scope line read that name as the servers' owner;
fixed in `400f25b6`, it now reads «Серверы Glitch VPN». 38g's app half is done; what is left
here is the published pages.

## Evidence, 2026-12-08 (B-0689, the rename)
The published pages (`glitch-vpn/docs`) fall behind the client in more than this card lists, and the person put their
rewrite after the features are finished and walked: «документация у нас вообще не написана ещё… щас ничё не трогай там».
What the rewrite must carry from B-0689: the client is Glitch, never Glitch VPN, which is the person's provider; the
link scheme is `glitch://` (`glitchvpn://` belongs to the old proprietary app, and the client refuses it); a sample
provider is «Example VPN». Not to promise until a walk confirms it: Clash YAML subscriptions. Not built: xray-JSON
subscriptions (B-0178). Nothing is changed in `glitch-vpn/docs` before then.
