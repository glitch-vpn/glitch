# B-0073: M7: Connection info, logs and the Routing Inspector, the way flow I draws them

Domain: app-ui, copy, vpn
Kind: idea
Weight: blocks a release
Found: 2026-10-20, the v1 implementation plan
Related: none

## Goal

Flow I on the advanced desktop and the phone.

## Done when

IP1-IP3 and IM1-IM5 match; Share and Copy JSON pass the security review against real core lines;
AF-01/inspector and its phone twin pass.

## Depends on

B-0068 (logs, levels, redaction, the inspector, traffic, the echo); B-0071's live-connection identity
(B-0079).

## Cards

- B-0135 Copy for flow I
- B-0063 The Info destination draws the old panel, where the pages draw logs and the Routing Inspector
- B-0136 Logs
- B-0137 The Routing Inspector
- B-0138 Record details
- B-0139 The phone's Info screen and its pushed screens
- B-0140 What Share and Copy JSON hand over is redacted by construction

## Plan, 2026-11-11 (read against oss and plugin v0.2.16, core v0.2.15)

No plugin or core change is needed. The plugin gives `onLogsChanged`/`recentLogs` (500) and
`setLogsVerbosity(-1..2)`, every line scrubbed by the core; `onConnEvent`/`recentConns` (100), not
scrubbed; outbounds are tags (xray `proxy`, `proxy-N`, `direct`, `block`, `rt-s<id>`, `rb-…`, `rg-…`,
`rc-…`, `exitecho`, `dns-out`; mihomo `GROUP[leaf]`, `DIRECT`, `REJECT`), turned back into names from the
ids `resolveRoutes` creates. Traps: `setConnectionInspector` only after `vpnInitializationProvider` is Ok;
the plugin's file logging (`configureRetention(toFile:)`) is never turned on.

Contract (T1):

    enum LogLevelChoice { off(-1), errors(0), info(1), debug(2) }
    // VpnService
    Stream<VpnLog> get onLog; List<VpnLog> get recentLogs; Future<void> setLogLevel(LogLevelChoice level);
    Stream<VpnConnEvent> get onConnection; List<VpnConnEvent> get recentConnections; Future<void> setInspector({required bool on});
    Stream<EngineRefused> get onEngineRefused;
    sealed class RouteOutcome; ProxyOutcome(int? poolIndex); DirectOutcome; BlockOutcome; NamedTargetOutcome(String coreId); InternalOutcome(String tag)
    RouteOutcome routeOutcomeOf(VpnConnEvent event);
    enum EngineRefusalKind { invalidOptions, invalidConfig, startFailed, coreConflict, tunnelNotPrepared, other }
    final class EngineRefused extends ConnectFailure { EngineRefusalKind kind; RedactedText detail; }
    // TunnelSetupFailed gains `cause` (the caught runtimeType)
    // record_redaction.dart — only the redactor creates a RedactedText
    extension type const RedactedText._(String value) {}
    SharedLogLine { at, level, RedactedText component, RedactedText message; toJson() }
    SharedConnection { at, engine, status, network, port, inbound; RedactedText host, outbound, rule; toJson() }
    RecordRedactor({required Set<String> serverHosts, required Set<String> subscriptionHosts}) { log; connection; text }
    String shareText(Iterable<SharedLogLine>); String connectionsShareText(Iterable<SharedConnection>); String copyJson(Object record);

B-0140: screens draw `VpnLog`/`VpnConnEvent` as they are; Share and Copy JSON take only `Shared*`, made only
by `RecordRedactor`. Never leaves: `VpnConnEvent.src`; every stored server's and subscription's host
(`<server>`); IP literals in a message (masked); a URL's userinfo, path and query; UUIDs, keys, tokens;
a resolved server or group name (the tag goes out instead). The destination host and the rule stay.
The log level is held in memory, Off at every launch; the inspector runs only while its screen is open.

Waves (one file, one task): 1 — T1 vpn (B-0140, B-0357's vpn half: `vpn_service.dart`,
`route_targets.dart`, `fake_vpn_service.dart`, new `session_records.dart`, `record_redaction.dart`); T2
refactor, behaviour unchanged (live-session providers out of `home_notifier.dart`/`live_node.dart` into
`lib/data/live_session.dart`; `route_target_line.dart` to `lib/core/ui/`; K21's pushed header out of
`phone_settings.dart` into `lib/core/ui/glitch_pushed_screen.dart`). 2 — T3 K22 strip and card (B-0063),
T4 logs (B-0136), T5 inspector (B-0137), T6 B-0357's app half. 3 — T7 K25 record details (B-0138), T8 the
Info screen and the shell (B-0139). Security review: T1's redactor against recorded lines of each engine
and refusal reasons; the inspector off on every way out; file logging never on; every share and copy path
through `Shared*`.

## Done, 2026-11-13

Walked on d3c7fce1 at 8896b4b5 and 33f915a9: the connection card, Logs (live level, Clear, newest first), the Routing Inspector with sniffed domains (core v0.2.16, plugin v0.2.17), record details, Copy JSON and Share read back with no server host or name, exit or device address, or link; the inspector off on every way out; pushed screens own the status bar. Security review three rounds on the redactor and one on the share paths. Not walked: FakeIp domain naming on the phone (covered by the core's live test), Windows (AF-01/inspector desktop).
