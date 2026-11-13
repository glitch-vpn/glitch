# B-0074: M8: A user hands a provider's support a report, the way flow D draws it

Domain: app-ui, copy, vpn, data, platform
Kind: idea
Weight: blocks a release
Found: 2026-10-20, the v1 implementation plan
Related: none

## Goal

Flow D, Diagnostics, on every shell and the phone.

## Done when

DS1-DS5, DP1-DP3 and DM1-DM4 match; a run over a real provider produces a report the security reviewer
passes; Stop, ×, Esc, swipe and back each end a run and keep what it collected.

## Depends on

B-0090, B-0093, B-0089; B-0072's About tab.

## Cards

- B-0141 Copy for flow D
- B-0064 A user cannot hand a provider's support anything to go on
- B-0142 Diagnostics' check addresses are the user's to change
- B-0143 The diagnostics report
- B-0144 The Support row and the provider step
- B-0145 The diagnostics run step
- B-0146 The diagnostics result

## Plan, 2026-11-13 (read against oss, plugin v0.2.17, core v0.2.16)

Frames: K20, K26–K28; DS1–DS5, DP1–DP3, DM1–DM5 (DM5, the phone's address-edit mode with Undo, joins
B-0144). A run per server (D-1): ping with `probeUrl` = the first check address, then a session through
`VpnService.connectForDiagnostics(server, engineMode, fingerprint, probeUrl)` (no routing, DNS or split; no
exit echo — the core's echo would dial ipify), each check a GET through `openLinkRelay` with
`RoutedHttpClient` (no redirects, body dropped unless an IP literal ≤64 bytes — the exit address comes from
such a check), the relay closed after each server. A diagnostics session's refusals stay out of
`onEngineRefused`. Run is disabled while the check list is empty.

Contract (lane B builds it in `lib/data/vpn/diagnostics.dart`):

    enum DiagnosticFailureKind { timedOut, refused, unreachable, tlsHandshake, nameNotResolved, closed, notCarried, engineRefused, permissionDenied, other }
    final class DiagnosticFailure { DiagnosticFailureKind kind; String? code; RedactedText? reason; }
    final class DiagnosticsServer { int id; String name; String protocol; String host; int port; String? countryCode; } // no link
    final class CheckResult { String address; int? status; int? milliseconds; DiagnosticFailure? failure; bool get passed; }
    sealed class ServerCheck { DiagnosticsServer get server; } — ServerWaiting, ServerChecking,
      ServerAnswered { VpnEngine engine; int? pingMilliseconds; DiagnosticFailure? pingFailure; int connectMilliseconds; List<CheckResult> checks; String? exitIpv4; String? exitIpv6; List<SharedLogLine> log; },
      ServerFailed { VpnEngine? engine; int? pingMilliseconds; DiagnosticFailure failure; List<SharedLogLine> log; }
    final class DiagnosticsProgress { List<ServerCheck> servers; bool stopped; int get finished; bool get ended; }
    abstract interface class DiagnosticsRun { Stream<DiagnosticsProgress> get progress; Future<void> stop(); }
    DiagnosticsRun startDiagnostics({required VpnService vpn, required CheckClient client, required ProviderWithServers provider, required List<String> checkAddresses, required AppPreferences preferences, required VpnNotificationTexts notification, required Future<void> Function() restore});
    final class DiagnosticsReport { factory DiagnosticsReport.of(DiagnosticsProgress run, ReportContext context); String get fileName; Uint8List get bytes; }

Log lines become `SharedLogLine` the moment they are collected (`vpn.recordRedactor.log`); no raw line is
kept. The report: one UTF-8 JSON file `glitch-vpn-diagnostics-<UTC yyyyMMdd-HHmmss>.json`
(`{format:"glitch-vpn-diagnostics", version:1, createdAt, app, core, engines, os, engineMode, routingMode,
provider, serversTotal, stopped, checks, servers[{name, protocol, host, port, engine, ping, connect, checks,
exit, log}]}`; a log line belongs to the server whose session it fell in), check addresses as scheme, host and port only; never links, keys, UUIDs, passwords, the
subscription address, HWID, other providers, a source or user address, URL paths or queries, response
bodies, the user's rules or app lists. It lives in memory until Save (`getSaveLocation` on the desktop, an
Android `ACTION_CREATE_DOCUMENT` channel `app.glitch.vpn/documents`) or Share (`XFile.fromData`).

Ending a run: `DiagnosticsController` (auto-disposed; steps provider | running | finished(handedOver)); the
panel's `PopScope` — ×, Esc, scrim, swipe and back go through `Navigator.maybePop`; while running a refused
pop calls `stop()` and moves to the result with what was collected; on the result before a hand-over the
pop asks «Discard the report?» (F13). `stop()` races every await against a stop signal, closes the client
and relay, disconnects, puts the log level back, and calls `restore` (the home's reconnect) only if a
session was up at the start; `onDispose` and `AppLifecycleListener.onHide` stop it too.

Lanes: W0 — A (B-0142: `app_settings.check_addresses`, schema step v32, `AppPreferences.checkAddresses`,
`setCheckAddresses`, `lib/data/net/check_addresses.dart`); B (the contract, `vpn_service.dart`
`connectForDiagnostics` and `measurePings(probeUrl:)` and the refusal split, `lib/data/net/check_client.dart`,
the fake); P (the core's own version in `CoreVersions.core`: core stamp → plugin → pin); C copy (B-0141).
W1 — D `diagnostics_run.dart`; E `diagnostics_report.dart` with a redacted fixture of a real run's log; F
the provider step and the address editor (B-0144); G `report_files.dart` and the Android documents
channel. W2 — H the controller, the panel, the run step and the About/Settings wiring (B-0145); I the
result step (B-0146). W3 — goldens, maps, a walk on the phone and Windows, the security review (the report
against a real Debug run's raw log; the check client; every probe only to the user's list; the documents
channel; refusals of the user's own session never hidden).

## Status, 2026-11-13 (oss e6538d74)

Built and merged: the check addresses (schema 32, the design's six defaults, at most 10), the run
(`diagnostics_run.dart`), the check client, the report (`diagnostics_report.dart`, version 1), Save and
Share (`report_files.dart`, Android's documents channel), the three steps, the panel and the Support row on
every shell; core v0.2.17 and plugin v0.2.18 report the core's own tag. The security review's findings are
fixed: other apps' hosts masked in the report's log and reasons, a stop before the core's connect takes the
session down, the notification's Disconnect ends the run without a restore, a quit waits for the clean-up,
a shared report lives in one app-owned temporary folder emptied before each share and at launch.

Walked on the phone twice: all 21 servers of a real subscription reach the checks, the VPN is back about
0.7 s after Stop, the saved report holds no link, key, foreign host or path, Share and the support link
work, the notification's Disconnect leaves the VPN off. Not walked: Esc, ×, scrim and swipe during a run
on the desktop.

Waiting on the person: how a run reaches a server. A run takes the user's VPN down and brings up a full
session per server; on Windows without the service or elevation each server's connect raises UAC, and
accepting it relaunches the app elevated and loses the run (walk of c21a4498). The alternative keeps the
user's VPN up and checks each server through a relay only — no TUN, no elevation, no traffic of other apps
through the server under test, no restore — at the cost of not testing the tunnel's own start.

## Decision, 2026-11-13: a run checks through relays only

The person: a check of something not tied to the tunnel, the kill switch or UAC has no reason to run in a
tunnel; what cannot be seen without them goes to the pre-release checks (M11). So a run never touches the
user's connection: per server it measures the ping, opens a relay on the engine that carries the server,
and requests the check addresses through it; `connect` is the time the first check took to its response headers
(the first connection through the server, its handshake included). Gone with it: the diagnostics session (`connectForDiagnostics`, its refusal
split, the notification texts, the geo folder), the restore after a run, the disconnect-pressed handler,
the window-close guard, the stop on hide, and the «The VPN disconnects during the run» warning — the
design goes back without it.

## Done

oss dfb2d819..f1737a93, with libglitchcore v0.2.17 (1e4b825, the core's own tag in `GetCoreVersions`) and
glitch_vpn_core_plugin v0.2.18 (a6ba872, `CoreVersions.core`). The check addresses: 4e974612, 161f202c,
65e261db, c21a4498. The run, the check client and the report: 67727b29, ce96b414, 5d73d19d, d6c245d4,
then relay-only in 4a0a394e..01da3c69 and 08f8e1d6. The steps, the panel and the Support row: 08b3fe18,
49ed362c, c744aa3f, 7fa8c6f9, 64e061f3, 6a4be9a8, c7430e1d..847cf108. The security review's fixes:
aab03fe7..549c9b43, 5f5ed6a7..dc6b40f2, 129070b7. The clean-up after the style review: a60f305c..7a04e030.
Esc in a container whose content swaps: f1737a93; Windows named by build: 55167595.
The pages and the digest brought to the build: ed0eeedd, e94e0bbc, bfd12973; the phone's result list
scrolls with the sheet as DM4 draws it: 574f99ec.

Verified: the whole suite (4458 passed, 1 skipped), analyze, the areas check, slang unchanged. Walked on the
phone (relay-only, oss 01da3c69): 21 servers of a real subscription in about 80 s with the VPN connected
throughout (141 samples, one network) and with it off, Stop in 1.5 s, Save, a report with no link, key,
foreign host or path. Walked on Windows unelevated: no UAC, 21 servers in about 65 s, × and Stop, Save,
the window's × mid-run quits in 0.3 s. Not walked: Esc after Run on a real Windows build (widget tests
only), Share and the support link on Windows.

## Cost

| Role | Model | Tokens | Tools | Minutes | Blocking findings |
|---|---|---|---|---|---|
| domain-dev, check addresses (A) | Sonnet | 108 714 | 43 | 9 | 0 |
| domain-dev, contract and vpn (B) | Sonnet | 160 242 | 51 | 12 | 2 (sent back) |
| domain-dev, core version (P, last round) | Sonnet | 87 032 | 17 | 1 | 1 (from the core review before it) |
| copywriter (B-0141) | Sonnet | 151 234 | 102 | 26 | 0 |
| fullstack, report files (G) | Sonnet | 78 718 | 16 | 4 | 0 |
| domain-dev, the run (D) | Sonnet | 130 876 | 41 | 7 | 1 (stale disconnect) |
| domain-dev, the report (E) | Sonnet | 91 110 | 24 | 4 | 0 |
| domain-dev, provider step (F) | Sonnet | 315 863 | 112 | 14 | 0 |
| domain-dev, result step (I) | Sonnet | 295 232 | 104 | 10 | 0 |
| domain-dev, panel and run step (H) | Sonnet | 407 124 | 184 | 25 | 0 |
| security-reviewer | Opus | 213 956 | 97 | 13 | 5 |
| golden reader | Sonnet | 242 874 | 71 | 5 | 2 |
| fullstack, goldens and drawer scrollbar | Sonnet | 261 144 | 69 | 13 | 1 (fade against the pages) |
| domain-dev, security fixes in the run | Sonnet | 137 018 | 44 | 8 | 0 |
| fullstack, security fixes in the app | Sonnet | 114 489 | 41 | 10 | 0 |
| style-reviewer | Opus | 180 625 | 19 | 3 | 15 |
| fullstack, style clean-up and walk fixes | Sonnet | 242 769 | 123 | 23 | 0 |
| qa, phone (session run) ×2 | Opus | 379 112 | 210 | 39 | 1 (geo folder) |
| qa, Windows (session run) | Opus | 151 665 | 69 | 12 | 1 (UAC per server) |
| domain-dev, relay-only rework | Sonnet | 230 872 | 107 | 21 | 0 |
| qa, phone and Windows (relay-only) | Opus | 344 836 | 179 | 32 | 3 |
| fullstack, Windows walk fixes | Sonnet | 93 641 | 26 | 9 | 0 |

Earlier rounds of lane P, before this session's summary, are not counted. The session-per-server run cost
the security fixes W2–W4, the walks that found the geo folder and UAC, and the rework; a run that never
touches the connection was the cheaper design from the start.
