# B-0067: M1: Every subscription, profile and link behaves as the published pages say

Domain: data, vpn
Kind: idea
Weight: blocks a release
Found: 2026-10-20, the v1 implementation plan
Related: none

## Goal

The data layer does what `glitch-vpn/docs` publishes, claim by claim, before any screen is rebuilt on
it.

## Done when

Every claim on `subscription.md`, `routing.md`, `geo.md`, `deep-links.md` and `devices.md` has a test in
`test/conformance/` or a filed reason; B-0025's lines are closed; the private security cards of the data
layer are merged; `flutter test test/data test/conformance` is green.

## Depends on

Nothing. Runs beside B-0068. The screens of B-0022 and B-0023 wait for B-0069's containers; B-0087 waits
for B-0104.

## Cards

- B-0026 A provider's group is labelled with its profile's `name`
- B-0025 Where the app still diverges from the published contract
- B-0023 A provider's `new-url` and `new-domain` are read and acted on by nothing
- B-0022 A link opened from outside the app imports nothing
- B-0203 A .conf carrying only AmneziaWG's I1-I5 is read as WireGuard
- B-0204 A subscription can be renamed, where the page says its name is the provider's
- B-0206 Pasted text and a link from outside are parsed where they are handed in, with no size limit
- B-0207 `subscription.md` says a pinned awg ignores the whole profile, where app rules and a resolver still apply
- B-0208 A subscription that answers 304 leaves its autorouting address unread
- B-0209 The live server is looked up in a pool rebuilt from today's rows, not the one the connect passed
- B-0210 A non-ASCII host or an ss link over IPv6 never matches the host the core reports
- B-0220 The app accepts a rule the core now refuses
- B-0232 A delivered profile's geo files are fetched only from Settings
- B-0230 An https subscription can name an http resolver
- B-0231 A process rule reads as supported on mihomo on Android
- B-0233 A geo file behind a redirect is downloaded whole on every check
- B-0202 A subscription keeps the routing address it named last, and its own fingerprint
- B-0199 The published pages say a routing link merges into the user's rules, and `name` only labels
- B-0028 Deliberately nested YAML parses superlinearly
- B-0029 A withdrawal published at an autorouting address does nothing
- B-0079 The live server is named by the core's pool index, not its endpoint
- B-0080 Every claim on `subscription.md` has a conformance test
- B-0081 Every claim on `routing.md` has a conformance test
- B-0082 Every claim on `geo.md` has a conformance test
- B-0083 Every claim on `deep-links.md` and `devices.md` has a conformance test
- B-0001 (private)
- B-0043 (private)
- B-0044 The autorouting address is dialled even after the user switched the provider's group off
- B-0045 (private)
- B-0046 A provider's resolver can ask to be dialled outside the tunnel
- B-0053 The geo files of both rule sets are merged into one per half
- B-0084 The docs' landing page names every address the app dials
- B-0085 A provider's `announce` is read and kept for the notification centre
- B-0086 The published pages say the app shows a provider's announcement
- B-0087 The app pins the new plugin and lets a regexp hold a comma
- B-0181 `routing.md` names a server or group as a rule's outcome, and a chain
- B-0184 The app reads `vmess://` links
- B-0185 `subscription.md` lists VMess as supported
- B-0191 The app reads `tuic://` links
- B-0192 `subscription.md` lists TUIC as supported
- B-0193 The app reads `anytls://` links
- B-0194 `subscription.md` lists AnyTLS

## Done, 2026-11-10

Every card above is done or has moved: the published pages' corrections (B-0025's page lines, B-0181) are
in M11, made and published together before the release, the person's call. B-0025's app lines are all
fixed, the last, 38g, checked on d3c7fce1 with the scope line that read the profile's name fixed in
`9ff8c69b`. `flutter test test/data test/conformance`: 2284 passed, one skipped.
