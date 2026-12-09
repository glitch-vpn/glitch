# B-0359: «Through a server» for subscription and geo updates needs a way through the core

Domain: vpn, data, app-ui
Kind: idea
Weight: gets in the way
Found: 2026-11-05, the B-0315 build
Related: B-0315, B-0065
Milestone: B-0072 (M6)
Lands in: libglitchcore, glitch_vpn_core_plugin, then this app

## What happens

B-0315's «Through a server» cannot be built in the app: on Android the plugin always excludes the app's
own package from the tunnel, the only loopback SOCKS is a whole core session (`connect(proxyPort:)`,
`BUSY` while a tunnel runs), and with no tunnel there is no way to fetch through a link without a session
the home would show as connected. On Windows the app's own HTTP enters the tunnel when one is up.

## What should happen

The app can fetch a subscription or a geo file through a chosen server, with or without a tunnel up,
without the home showing a connection: a core and plugin call for it (a loopback inbound beside the
session, with per-session credentials as B-0065 requires, or a headless fetch through a link). Until it
lands the choice is not drawn.

## Decisions, 2026-11-06

The person: a loopback SOCKS listener the core opens for the length of a download, with credentials of its
own, and the app's existing `socks5` route dials it (option A of the survey: HTTP stays in Dart, so
redirects, conditional requests, size caps and `address_policy` have one implementation). Android and
Windows both, in v1: a Windows user is not left without it. «Until it lands the choice is not drawn» means
the row's «Through a server» is not drawn until this works, not that it moves past v1.

## Survey, 2026-11-06

- **The core already dials through a link with no session.** `internal/pinger` builds a standalone xray
  instance (`xraydialer.NewProbe`) or a mihomo proxy adapter per link and dials through it: no TUN, no
  inbound, no lifecycle events. `MeasurePings` is an export that needs no session and, on Windows, no
  service IPC. The new call is the same builder behind a listener.
- **The new call needs two C exports.** `libglitchcore`'s `CLAUDE.md` calls a new export a last resort:
  an `EngineStart` opt is a session, which is the thing to avoid (`BUSY`, a connected home). It changes
  `libglitchcore.h`, so the plugin regenerates `bindings_generated.dart`. Both run in the client process
  like `MeasurePings`, so there is no `dispatchCommand` case on Windows.
- **Android**: the app's package is outside the tunnel, so the core's own dial to the server leaves on the
  device's network with a tunnel up or not. The listener is on loopback, which the VPN does not touch.
- **Windows**: nothing excludes a client process from the TUN. With no tunnel, or a proxy-mode session, the
  relay's dial leaves on the machine's own network. With a tunnel up it enters the TUN like any other
  process's and leaves through the session's server (a session reaches its own server by a host route, so
  nothing loops), which is how `measurePings` runs there too. Binding the relay's outbound to the physical
  NIC was built, reviewed and dropped: the mihomo bridge answers the system's DNS with fake-ip addresses
  (`198.19.0.0/16`), the relay resolves a link's server name through that DNS, and a socket bound to the
  NIC cannot reach a fake address (from the code; not walked, since the installed service is the person's).
  Without the bind the same fake address is the other half of the trap: the relay resolved its xray server's
  name once, on opening, and a mihomo session that restarts hands that fake address to another name, so a
  link that sends its login in the clear (vless without TLS, socks, http) would send it to that host. So a
  relay resolves the server's name at each dial (`BuildConfigResolvingAtDial`; mihomo does already), and
  while a session runs the bridge maps the fake address of that dial back to the name. What a Windows walk
  with a tunnel up has to show is a download that arrives, nested through the session's server, and one more
  after a disconnect and a connect to another server with the relay still open.
- **xray's process globals**: `xraydialer.NewProbe` hands the system dialer back to the running session;
  the relay's instance goes through it.
- **Not a new HTTP stack in the core**: no `FetchThrough`. A download is one more `HttpClient` on the
  `socks5://user:password@127.0.0.1:port` the relay names, which `ProxyAddress` and
  `connectThroughSocks5` already carry.

## The future proxy mode, 2026-11-06

The person asked that this not collide with a proxy mode (B-0030): the core's `proxyPort` session, a
loopback SOCKS or mixed port for other apps, no TUN, no `VpnService`. Read against the core:

- **Shared ground, none in conflict.** Proxy mode is an engine session: `EngineStart` with `proxyPort`,
  in-process on Windows (`engineStart` skips the service for it), one engine at a time. The relay is not a
  session: it takes no `coreMutex` start, sets no `sessionGen`, emits no 500–507 and no 302/303, starts no
  stats. So it runs with no session, with a tunnel, and with a proxy-mode session alike, and creates no
  interface in any of them.
- **The name.** The plugin's `proxyPort`, `proxyAuth`, `proxyCredentials` and `_activeProxyUser` are proxy
  mode's, session-scoped and cleared at its end (the plugin's rule 4). The relay is therefore not called a
  proxy: the exports are `OpenLinkRelay` and `CloseLinkRelay`, the plugin's call `openLinkRelay`, the app's
  `UpdateRelay`. Its login is never kept in the plugin's session fields and a session's end or start does
  not close it: a download in flight survives a connect.
- **The port.** The relay binds port 0 and takes the system's; proxy mode's is the user's, and a relay
  alive at that instant could hold it. A relay lives for a download, so a start that finds its port taken
  fails as it does for any other program; the card does not reserve a range.
- **Windows.** A tunnel that comes up or goes down during a relay changes the route of the next dial and
  nothing else; with a proxy-mode session or none the relay leaves on the machine's own network.
- **Process globals.** xray: `xraydialer.NewProbe` keeps the session's dialer, proxy mode included.
  mihomo's dial settings are process globals too, and a session's start or stop rewrites them: a relay
  open while one happens is a test (`connect`, `disconnect` and a proxy-mode start during a relay), and
  the ping has the same exposure.
- **What proxy mode may reuse.** The relay's SOCKS5 server and its login generator may serve proxy mode's
  authenticated listener later; the package is written so the listener takes a dial function and nothing
  of the pinger.

## Card
Goal: A user who picks «Through a server» in Advanced › Connection › Download updates has subscriptions, routing profiles and geo files downloaded through that server, on Android and on Windows, with or without a tunnel, and the home never shows a connection for it.
Out of scope: proxying anything but these downloads; the Windows `measurePings` fault if the walk finds one (filed instead); a UDP or BIND SOCKS command.
Domains: libglitchcore (a package that opens a loopback SOCKS5 listener over a link's dial, two exports `OpenLinkRelay` and `CloseLinkRelay`, tests, a smoke subtest), glitch_vpn_core_plugin (the Dart call, the FFI wrapper, the example app, tests), vpn (`VpnService` opens and closes a relay and never lets the plugin type out of `lib/data/vpn/`), data (`UpdateRouteChoice.server` and the chosen server's id, schema step v30, a route that opens a relay per download batch and closes it, the resets of B-0315's card, and Simple mode's fallback of «Simple mode, 2026-11-06»), app-ui (the row's third choice and the server picker, K15, NP15–NP17, NM17–NM22).
Contract: core request `{link, engine?, timeoutMs?, idleSec?}`, answer `{id, port, user, pass, engine}` or `{error}`; `CloseLinkRelay(id)`; the listener binds `127.0.0.1` on port 0, takes one random login per relay, speaks SOCKS5 `CONNECT` with a domain name and refuses anything else, and closes on `CloseLinkRelay` or after `idleSec` without a connection, posting nothing when it closes itself, so a later connection to its port is refused; `timeoutMs` bounds a dial on mihomo only, since xray connects on the first byte and an unreachable server shows there as a closed connection after the reply. Plugin: `GlitchVpnCore.openLinkRelay(link, engine)` returning a relay with `port`, `user`, `password` and `close()`; the password is in no log and no exception message, in none of the session's proxy fields, and the plugin's status, notification and `VpnService` are not touched.
Design: K15, NP15–NP17, NM17–NM22 exist on `design/cross-platform/screens-settings.jsx` (NM19 the choice with a server, NM20 the picker, NM21 and NM22 the two reset toasts). The pages win.
Copy: merged (`settings.updates.*`); a missing string is reported, not written.
Flows: from `dart run tool/areas.dart --files <changed>`; a Windows walk with a tunnel up (UC-03 needs elevation, so the person's session), and AF-02 on d3c7fce1 with the tunnel up.
Done when: in the core, `CGO_ENABLED=0 go test -tags=with_gvisor ./internal/...`, the `no_xray` and `no_mihomo` matrix, the integration smoke with a subtest that a client without the login is refused and one with it fetches through a loopback proxy server, `go vet` of the root package; in the plugin, `flutter analyze` and `flutter test` with the example app exercising the call; in the app, tests with a fake relay for each route, migration validated to v30, goldens looked at; on d3c7fce1 and on Windows a download through a server with a tunnel up reaches the provider and the home shows no connection; a loopback scan during the relay shows one listener that refuses an anonymous client; the relay is opened with no session, with a tunnel up and with a proxy-mode session up (`connect(proxyPort:)` from the plugin's example), and in each the phone's `dumpsys connectivity` and the Windows adapter list show no interface or VPN network the relay made; a `connect`, a `disconnect` and a proxy-mode start during an open relay leave its download finishing.
Base: oss at 96b70335.

## Simple mode, 2026-11-06

The person: Simple downloads directly, and falls back to Auto through a server only when the direct download
is not available. Whose servers: a provider's subscription, and the geo files and routing profile that
provider names, fall back through Auto across that provider's servers; what is the user's own (a
subscription or config the user added, the geo addresses the user set) falls back through Auto across the
user's own servers. Advanced › Connection › Download updates is the explicit choice and never falls back
(`RoutedHttpClient`: a chosen route does not change).

Reading to confirm: «not available» is a failed dial, a TLS failure or a timeout. An HTTP answer, even a
403 or a 404, is the provider's answer and is not retried through a server. A subscription's token goes only
through that same provider's servers, never through another provider's or the user's, and never to a
server of the user's for a provider's address.

What it changes in the card: data owns the policy (a route that tries direct, then each server of the pool
by ping, one relay per attempt, and stops at the first answer); the core and the plugin need nothing more.
An empty pool (a provider with no server yet, no own server) leaves the failure as it was.

## Card, the app part, 2026-11-09

Goal: «Through a server» in Download updates works as K15, NP15–NP17 and NM17–NM22 draw it, and Simple
mode falls back to Auto through the owner's servers when a direct download is not available.
Out of scope: the Windows walk with a tunnel up (B-0380); a proxy mode; any change to the core or the
plugin.
Domains: vpn (done: `VpnService.openRelay`, `ServerRelay`, `RelayFailure`, commit `e61ec52f`), data, app-ui.
Base: oss at `e61ec52f` (data); app-ui builds on the merged data.
Copy: merged (`settings.updates.server`, `providerReset` with `$provider`, `ownReset`); a missing string is
reported, not written.

### Contract between data and app-ui

- `UpdateRouteChoice` gains `server`. `AppPreferences.updateServer` is the `ServerSelection`
  (`lib/data/repositories/server_selection.dart`: `SelectedServer`, `SelectedBalancer`, `SelectedAllProviders`)
  that «Through a server» goes through, non-null exactly when `updateRoute` is `server`.
  `SettingsRepository.setUpdateServer(ServerSelection)` writes the choice and the selection in one write,
  as `setUpdateRoute(proxy, proxy: …)` writes its address: the choice is stored only with a server to go
  through, so a row picked in the panel and not yet given a server stays a state of the panel.
- A reset is a one-shot event for the UI: `Stream<UpdateRouteReset>` from `updateRouteResetsProvider`, with
  `UpdateRouteReset.providerAuto(String providerName)` and `UpdateRouteReset.directly`. A provider's server
  the refresh no longer lists resets to that provider's Auto (`SelectedBalancer`) and emits `providerAuto`;
  a server of the user's own that is deleted, or a provider deleted, resets to `directly` and emits
  `directly`. The reset is applied where the server goes (the refresh, the delete), at launch, and before a
  download reads the choice, so the stored choice never names what is not there.
- The UI never builds a relay, a link or a route: it writes `setUpdateServer` and shows the selection's
  label as the home does (`SelectServerButton`).

### Data

1. Schema v30 (the `codegen` skill's drift steps): `update_server_id` (nullable, foreign key to servers, set
   null), `update_balancer_provider_id` (nullable, foreign key to providers, set null),
   `update_all_providers` (bool, false), and `update_server_provider_id` (nullable, foreign key to
   providers, set null: the provider of the chosen server, which is what a reset to «that provider's Auto»
   reads once the server row is gone), with the CHECK the selection columns have, a migration test from
   v29 and the validated schema.
2. `ServerRelayRoutes` in `lib/data/net/`: turns a link into a `ProxiedUpdates` through
   `VpnService.openRelay`. It keeps one open relay per link and reuses it for less than `ServerRelay.idle`
   (45 s), opens a new one after that or after a refused connection, closes the one it replaces and all of
   them when disposed, and shares one in-flight open between concurrent requests. A refusal
   (`RelaysNotInBuild`, `RelayRefused`) is `UnusableUpdateRoute`. The relay's address goes through
   `ProxyAddress.parse` and is never logged or put in `toString`.
3. The route source answers, for `server`: `SelectedServer` through that server's link; `SelectedBalancer(p)`
   and `SelectedAllProviders` through the best server of the pool (that provider's servers, or every
   provider's and the user's own) by `VpnService.measurePings` on the pinned engine, trying the next at
   most three times on a transport failure; none alive is `UnusableUpdateRoute`. A route never falls back
   to direct (`RoutedHttpClient`).
4. Simple mode: where the stored choice is `directly` and the interface is Standard (the flag the shell
   reads; Advanced's `directly` is strictly direct), a download that ends in a transport failure (dns, tls,
   timeout, unreachable; never an HTTP answer, a 403 and a 404 included) is tried again through the owner's
   servers, best by ping, at most three, and stops at the first answer. The owner is the provider for a
   provider's subscription and for the geo files and the routing profile it names, and the user for what
   the user added (a subscription or config of their own, the geo addresses they set): the pool is that
   owner's servers only, so a provider's token never goes through another provider's or the user's server.
   An empty pool leaves the failure as it was. `SubscriptionTransport.get` and the geo transport take the
   owner; the callers pass it.
5. Tests with `FakeVpnService.openRelay` and a fake transport: each route, the reuse window, the in-flight
   share, the refusals, the attempts and their stop, the owner's pool, the resets and the migration.
   `docs/map/data.md` says what it now does (the paragraph «A download goes the way the user chose» and the
   enum that has no value for «Through a server»).

### App-ui

The third row of `UpdatesChoices` (`updates_panel.dart`) with its `SelectServerButton` on a surface2 plate
under it, inset to the label; a tap replaces the panel's content with the home's choose-provider picker
under ← (K10, and K11 for a provider's servers) and a choice returns to the panel with `setUpdateServer`;
the row's value `updateRouteLabel` and the desktop's row; `UpdateRouteReset` shown as the warning toast
over Settings (NM21, NM22) once the panel is closed or on the next refresh; goldens for NM19–NM22 and
NP16, NP17 in the three shells and the themes, each looked at; the `glitch-design-system` skill's «Review
rules»; `docs/map/app-ui.md` updated.

Done when: `flutter analyze` is clean; the areas' tests of `dart run tool/areas.dart --files <changed>`
pass; `dart run slang` leaves the tree unchanged; drift's schema steps are run and the migration test
passes; on d3c7fce1 the phone walk below passes; on Windows a download through a server arrives with no
tunnel and beside a proxy-mode session.

### Phone walk (d3c7fce1, by the coordinator)

Pick «Through a server» in Settings › Connection › Download updates and a provider's server; refresh the
subscription and read the relay in logcat and the core's `dumpsys connectivity` (no VPN network made);
the same with a tunnel up (the app's package is outside it, so the download leaves on Wi-Fi); pick Auto;
delete a own server that was chosen (NM22); switch to Standard, block the provider's address and see the
fallback arrive; a kill of the app with a relay open leaves nothing listening.

## Progress, 2026-11-06

Released, by the coordinating session, on the person's word: libglitchcore `v0.2.15` (CI green on five jobs,
release built), glitch_vpn_core_plugin `v0.2.16` (CI green, bindings regenerated from the released header
and identical to the local ones), and this app's pin on `v0.2.16` (`90a40394`), walked on d3c7fce1: a debug
build over the last kept the configs, the server sheet pinged the provider at 25 ms, a connect through Auto
reached `tun0` and disconnecting removed it.

- **libglitchcore**: `internal/linkrelay` (the SOCKS5 listener and the registry), `pinger.NewDialer` over one
  `dialFor` that `Measure` shares, `xrayconfig.BuildConfigResolvingAtDial`, the exports `OpenLinkRelay` and
  `CloseLinkRelay`, the `linkRelay` capability, tests, a smoke suite beside xray and mihomo sessions, the
  accept-loop paragraph in `docs/code-style.md`, the license guard of the CI covering the new package.
  Gate: the tag matrix, `-race`, the whole smoke suite, the service tests and `go vet` of the root package
  with and without `service`. `TestSmoke_XrayStopDuringStartEndsTheSession` failed once in four full runs and
  passes alone and in the other three; it races a stop against a start and uses no relay; not measured on the
  base.
- **glitch_vpn_core_plugin**: `openLinkRelay`, `closeLinkRelay`, `linkRelaySupported` (read without the
  session path), `LinkRelay`, the regenerated bindings (two functions), tests, the example's card, the wiki.
  `flutter analyze` is clean except `example/lib/live_test_runner.dart`, an untracked file of someone else's
  that reads a `CoreVersions.amneziawg` the plugin lacks. Walked on the real DLL built from this core: the
  relay opens, carries a GET through a SOCKS server on xray, refuses a wrong login, closes, ignores a second
  close; the example app itself was not run (it relaunches elevated).
- Reviewed by separate agents in each repository against that repository's own reviewer roles; their
  findings are fixed. The core's commits are `ecfa994`, `166a994` and `9b21e54`, the plugin's `c1a33d3`,
  `17174f8` and `3d8d01b`.

## Done, 2026-11-09

The app part is on `oss`, `e61ec52f` to `86754e68`: `VpnService.openRelay`, schema v30 and the stored
server, `ServerRelayRoutes`, the owner's pool and Simple mode's fallback, the resets in the writers'
transactions, the third row, the server picker and NM19–NM22 with their goldens. `docs/map/vpn.md`,
`data.md` and `app-ui.md` say what it now does.

Verified: `flutter analyze` is clean, `dart run tool/areas.dart --check` passes, and the whole suite passes
(3993 tests, one skipped, goldens included).

On d3c7fce1 (debug build over the configs): the row and the picker draw as the design has them; a refresh
through a server opens a relay, and the core closes it after its idle time; the same with a tunnel up
(the download leaves on the device's network, the app's package being outside the tunnel); Auto; deleting a
 chosen server shows NM22 and the choice reads «Directly».

On Windows, no tunnel (debug build, a scratch SOCKS server and a scratch subscription server on loopback,
both stopped after): with «Through a server» on a server of the user's own, the refresh of the
subscription reached the SOCKS server as `CONNECT <host>:<port>` and then the web server as one `GET`, and
the home showed no connection. Deleting the chosen server reset the choice to «Directly»; the scratch
entries are deleted.

Not walked: Windows with a tunnel up (B-0380, the person's session, since it needs elevation and the
installed service); the relay beside a proxy-mode session; a `dumpsys connectivity` or adapter-list comparison with a relay open (no VPN network was looked for); Simple mode's fallback on a blocked provider
(tests only, since no address is blocked from here); a kill of the app with a relay open, which ends the
listener with its process (inferred, since the relay lives in the app's process). The person's call is open on B-0381, where a user's own proxy at a local address is
judged by the same rule as a provider's.

Known and accepted: an explicit server choice carries every owner's download, so a token in a plain-http
address is visible to the server the user chose. It is the exposure an http address has on any path, and the subscription already carries its own http mark, so the panel adds no warning (B-0382, not wanted).

## Cost

Three repositories, run by the coordinating session: libglitchcore `v0.2.15`, glitch_vpn_core_plugin
`v0.2.16`, then this app, with a separate reviewer in each (the findings are fixed in the commits above)
and two worktree agents for data and app-ui. The costly parts were the relay's lifetime under xray (the
connection ties to its dial context) and the Windows NIC-bind that was built and dropped.
