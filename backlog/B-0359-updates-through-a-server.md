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
- **Windows**: nothing excludes a client process from the TUN. A session reaches its own server through a
  host route (`lastServerIPv4s`) and binds a direct outbound to the physical NIC
  (`physicalInterfaceName()`, `IP_UNICAST_IF`); a probe built the pinger's way does neither, so with a tunnel
  up a dial to any other server enters the TUN and leaves by the session's server. The listener's outbound
  binds the physical NIC the same way (`sockopt.interface` on xray, `interface-name` on a mihomo proxy
  map), whether or not a tunnel is up. Not yet run: whether `measurePings` under a tunnel on Windows has
  the same fault, which is a defect of its own if so (file it then).
- **xray's process globals**: `xraydialer.NewProbe` hands the system dialer back to the running session;
  the lease's instance goes through it.
- **Not a new HTTP stack in the core**: no `FetchThrough`. A download is one more `HttpClient` on the
  `socks5://user:password@127.0.0.1:port` the lease names, which `ProxyAddress` and
  `connectThroughSocks5` already carry.

## Card
Goal: A user who picks «Through a server» in Advanced › Connection › Download updates has subscriptions, routing profiles and geo files downloaded through that server, on Android and on Windows, with or without a tunnel, and the home never shows a connection for it.
Out of scope: Simple mode's behaviour (waits on the person, below); proxying anything but these downloads; the Windows `measurePings` fault if the walk finds one (filed instead); a UDP or BIND SOCKS command.
Domains: libglitchcore (a package that opens a loopback SOCKS5 listener over a link's dial, two exports `OpenLinkProxy` and `CloseLinkProxy`, tests, a smoke subtest), glitch_vpn_core_plugin (the Dart call, the FFI wrapper, the example app, tests), vpn (`VpnService` opens and closes a lease and never lets the plugin type out of `lib/data/vpn/`), data (`UpdateRouteChoice.server` and the chosen server's id, schema step v30, a route that opens a lease per download batch and closes it, the resets of B-0315's card), app-ui (the row's third choice and the server picker, K15, NP15–NP17, NM17–NM22).
Contract: core request `{link, engine?, timeoutMs?, idleSec?}`, answer `{id, port, user, pass, engine}` or `{error}`; `CloseLinkProxy(id)`; the listener binds `127.0.0.1` on a random port, takes one random login per lease, speaks SOCKS5 `CONNECT` with a domain name and refuses anything else, and closes on `CloseLinkProxy` or after `idleSec` without a connection. Plugin: `GlitchVpnCore.openLinkProxy(link, engine)` returning a lease with `port`, `user`, `password` and `close()`; the password is in no log and no exception message.
Design: K15, NP15–NP17, NM17–NM22 exist on `design/cross-platform/screens-settings.jsx` (NM19 the choice with a server, NM20 the picker, NM21 and NM22 the two reset toasts). The pages win.
Copy: merged (`settings.updates.*`); a missing string is reported, not written.
Flows: from `dart run tool/areas.dart --files <changed>`; a Windows walk with a tunnel up (UC-03 needs elevation, so the person's session), and AF-02 on d3c7fce1 with the tunnel up.
Done when: in the core, `CGO_ENABLED=0 go test -tags=with_gvisor ./internal/...`, the `no_xray` and `no_mihomo` matrix, the integration smoke with a subtest that a client without the login is refused and one with it fetches through a loopback proxy server, `go vet` of the root package; in the plugin, `flutter analyze` and `flutter test` with the example app exercising the call; in the app, tests with a fake lease for each route, migration validated to v30, goldens looked at; on d3c7fce1 and on Windows a download through a server with a tunnel up reaches the provider and the home shows no connection; a loopback scan during the lease shows one listener that refuses an anonymous client.
Base: oss at b12066f9.

## Waiting on the person
Simple mode: B-0315's first text had Simple always try «Through Auto across all of the user's servers»; the decision of 2026-11-05 put the setting in Advanced › Connection alone. Whether Simple downloads directly or through a server of its own choosing is not settled.
