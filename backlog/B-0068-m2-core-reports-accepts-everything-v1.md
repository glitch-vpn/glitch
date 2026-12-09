# B-0068: M2: The core reports and accepts everything the v1 screens draw

Domain: vpn
Kind: idea
Weight: blocks a release
Found: 2026-10-20, the v1 implementation plan
Related: none

## Goal

One core tag and one plugin tag carry what the v1 screens need from the engines, each change tested in
its own repository and shown in the plugin's example app.

## Done when

A core tag (`v0.2.0`) and a tagged plugin version carry every card below; the app pins that plugin (with
B-0087) and its vpn tests pass.

## Depends on

Nothing. Runs beside B-0067. Gates B-0073, B-0074 and the installer in B-0076. Each card's `Lands in:`
names its repository; a change comes back here as a new ref.

## Cards

- B-0013 The plugin comma-joins a single routing tier, so a regexp may not hold a comma
- B-0088 The core drops its legacy rule keys, and a comma cannot break a mihomo rule line
- B-0089 The core's versions never throw, and include mihomo's
- B-0090 `connect()` refuses with a code
- B-0091 Log lines and connection events carry the core's time, level and component
- B-0092 Every engine's log line arrives with its real level
- B-0093 No secret leaves the core in a log line
- B-0094 xray's access log runs only for the inspector, and every detour form is read
- B-0095 mihomo's inspector reports the inbound and rejected connections
- B-0096 Downloaded and uploaded mean the same on every engine
- B-0097 The exit-address echo bypasses the routing rules
- B-0098 A failed ping run says why
- B-0099 The Windows build carries the service binary
- B-0065 (private)
- B-0066 (private)
- B-0100 AmneziaWG refuses proxy mode in the core
- B-0101 IPv6 travels through the Android tunnel
- B-0102 A system start or always-on never leaves a tunnel with no engine
- B-0103 The notification's words come from the app
- B-0177 The core routes a rule to a named server or group, and chains servers
- B-0173 The core connects VMess links
- B-0176 AmneziaWG 3.x configs connect
- B-0179 The core blocks traffic outside the tunnel on Windows
- B-0174 The core connects TUIC links
- B-0175 The core connects AnyTLS links
- B-0196 The core's mihomo is five releases behind
- B-0211 A raw WireGuard config in a balanced group makes the whole pool one link to the core
- B-0215 (private)
- B-0221 (private)
- B-0216 A per-app «proxy» rule sits at a different place in the rule order on each engine
- B-0217 xray's liveness probe follows the routing tiers
- B-0218 The core drops an invalid geo code and misreads a keyword
- B-0219 A fake-ip filter entry with a partial wildcard fails the whole start on mihomo
- B-0222 The core sometimes cannot reserve a local SOCKS port
- B-0223 A VLESS or Trojan link with allowInsecure fails to start on xray
- B-0224 A link with kcp, h2 or quic connects as plain TCP on xray
- B-0225 The pinger picks the engine by scheme alone
- B-0226 The core's log pipeline has a few edges left after its rework
- B-0227 mihomo on Android fails to start without a geo assets directory
- B-0228 mihomo's TUN never answers AAAA
- B-0229 The plugin's Android service has small edges
- B-0234 A failed mihomo start on Android leaves the tunnel up with no engine
- B-0104 Release core v0.2.0 and a tagged plugin

## Notes

The person, 2026-10-21: the coordinator pushes the core's and the plugin's commits and tags itself
(their releases run in CI), reviews every change to them closely because both are public, and bumps
the app's pin.
The person, 2026-10-26: the same holds for the tun2socks fork (`glitch-vpn/tun2socks`): the
coordinator changes it, pushes and tags it, and keeps it level with upstream's newest release.

## Plan, 2026-10-21

Read against core `4cd4f64` and plugin `dbad2a6`. Lanes run in git worktrees of each repository
(`<repo>-wt/<lane>`), one branch per lane; the coordinator reviews, merges to `main` and pushes.

- Core lanes. A: B-0088 (core half) → B-0196 → B-0174 → B-0175 → B-0173. B: B-0092 → B-0093 → B-0094 →
  B-0095 → B-0096. C: B-0065 → B-0097, then B-0066. D: B-0100 → B-0211 → B-0176 (after B-0196). E: B-0179.
  F: B-0177, after B-0181's page lands.
- Plugin lanes. P1 (Dart): B-0013 → B-0089 → B-0090 → B-0098 → B-0091 → B-0099. P2 (Android, on the
  phone): B-0103 → B-0101 → B-0102. P3: the contract caught up in one pass (B-0088's `bypassCountries`
  removed, the example app's plumbing for the core's new reports, `CoreVersions.mihomo`).
- Shared files that serialise: `go.mod` (B-0196 → B-0176); `logging.go` (lane B); `engine_mihomo.go`,
  `xray.go`, `mihomoconfig.go`'s `proxyFromLink`; `service_windows.go` (B-0066 first); the plugin's
  `lib/glitch_vpn_core.dart` and `example/lib/main.dart` (two plugin lanes, serial inside).
- Corrections to the cards: B-0088 also removes the plugin's `bypassCountries` (breaking) and refuses a
  start that carries legacy keys rather than ignoring them; B-0089's mihomo version is already reported,
  the plugin maps "unknown" to null; B-0093's recorded-line test belongs in the core; B-0096 and B-0097
  are M; B-0100's refusal goes in `HandleAwgStart`; B-0102 is L and needs a headless entry in the
  plugin and the app; B-0103 also covers the English default notification texts; B-0173 includes
  `serverinfo.FromLink` (base64 JSON); B-0176 checks upstream's module path first, and mihomo's
  AmneziaWG options take the 3.x keys too; B-0179 needs persistent filters and a disarm command;
  B-0211 may be solved in the app by encoding a raw config as `awg://` before pooling.
- Build and test: core `CGO_ENABLED=0 go test -tags=with_gvisor ./internal/...` (plus the tag matrix,
  smoke and the service job as `ci.yml` has them), `GOTOOLCHAIN=auto`; natives only from `make build`
  in Docker, one at a time. Plugin `flutter analyze && flutter test`, the example app with
  `LIBGLITCHCORE_LOCAL=<core worktree>/build_output/ffi`. A test that touches engines calls
  `SetServiceIPC(false)`: the installed service runs here. The core's `.gitignore` has `*build*`.
- Release: a core `v*` tag runs `release.yml` (test, `make build`, GitHub Release); `main` must be green
  first. The plugin has no release workflow and no tags; its CI's bindings check reads the released
  core header named in `pubspec.yaml`, so the core release exists before the plugin's pin bump is pushed.
- What only the person can do: B-0179 and B-0066 are tested elevated.

## Resumed, 2026-11-15

The person: take M2, security first, agents on Fable. B-0065, B-0343 and B-0346 were fixed in the core (v0.2.6, v0.2.12) and walked on the phone; a regression walk on the current build (core v0.2.17, plugin v0.2.19) and an audit of both repositories for the same classes run now. B-0065's Windows walk needs a connected, elevated session (the person, with M12).

## Done, 2026-11-16

Core v0.2.18 and v0.2.19, plugin v0.2.20 and v0.2.21, app pins d2f79879 and aa4a202d. The security pass
came first: a regression walk of the cards already fixed, an audit of the core and the plugin for the same
classes, and fixes for what it found. Each fix was reviewed by a separate agent before its push, and the
core's commit messages say what is true now. Names resolve through the tunnel on both engines and in
both DNS modes. The Windows tunnel carries IPv6 and keeps private ranges inside. The Windows service
admits only its user and owns its home. A desktop app sent direct keeps its address blocks on mihomo.
The phone walks passed on both engines.

Carried on: the Windows walks of B-0065, B-0066, B-0306, B-0458 and B-0462 need an elevated, connected
session, so they go to M12 (B-0077). B-0197 is done on the history once v1.0.0 works, so it goes to M10
(B-0076). B-0290 waits in Later on the person's decision. B-0274 closed as upstream's race. Filed along
the way: B-0460, B-0461, B-0463, B-0464, B-0465.

## Cost

This window's last rounds, from the notifications:
- domain-dev (Sonnet) on B-0462's findings: 130k tokens, 10 tool calls, 8 min.
- The core reviewer (Opus), two rounds: 137k tokens, 53 calls, 12 min; then 207k tokens, 27 calls,
  10 min. Blocking findings: 0 in the last round.
- B-0290 investigation (Sonnet): 219k tokens, 139 calls, 97 min.
- qa (Opus, medium), phone walk of v0.2.19: 202k tokens, 131 calls, 46 min.

The earlier rounds of this pass, on Fable and then Opus, are not itemised here. They spent the Fable
allowance twice, which is why the person moved the agents back to their own models.
