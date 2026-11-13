// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:glitch_vpn_core/glitch_vpn_core.dart'
    show VpnEngine, VpnNotificationTexts;

import '../net/check_client.dart';
import '../repositories/config_repository.dart' show ProviderWithServers;
import '../repositories/settings_repository.dart';
import 'record_redaction.dart';
import 'vpn_service.dart';

/// What a probe or a connect of a diagnostics run failed on, in the words a
/// provider's support reads rather than the ones of a network stack.
enum DiagnosticFailureKind {
  timedOut,
  refused,
  unreachable,
  tlsHandshake,
  nameNotResolved,
  closed,

  /// The server's protocol or options are ones no engine of this build carries.
  notCarried,

  /// The core accepted the start and then refused it.
  engineRefused,
  permissionDenied,
  other,
}

/// One failure: its [kind], a short machine [code] where the source has one,
/// and the core's [reason], which is redacted since it can quote a link.
final class DiagnosticFailure {
  const DiagnosticFailure({required this.kind, this.code, this.reason});

  /// What a refused connect of a diagnostics session says, one kind per refusal.
  factory DiagnosticFailure.ofConnect(ConnectFailure failure) =>
      switch (failure) {
        NoEngineCarriesGroup() => const DiagnosticFailure(
          kind: DiagnosticFailureKind.notCarried,
        ),
        VpnPermissionDenied() => const DiagnosticFailure(
          kind: DiagnosticFailureKind.permissionDenied,
          code: 'vpn',
        ),
        NotificationPermissionDenied() => const DiagnosticFailure(
          kind: DiagnosticFailureKind.permissionDenied,
          code: 'notifications',
        ),
        EngineRefused(:final kind, :final detail) => DiagnosticFailure(
          kind: DiagnosticFailureKind.engineRefused,
          code: kind.name,
          reason: detail,
        ),
        EngineStartFailed(:final engine) => DiagnosticFailure(
          kind: DiagnosticFailureKind.engineRefused,
          code: '${engine.name}StartFailed',
        ),
        TunnelSetupFailed(:final cause) => DiagnosticFailure(
          kind: DiagnosticFailureKind.other,
          code: cause ?? 'tunnelSetup',
        ),
        NothingSelected() ||
        RouteTargetsNotInBuild() ||
        RouteRuleUnresolved() ||
        CoreUnavailable() ||
        ConfigsUnreadable() ||
        SelectionNotSaved() => const DiagnosticFailure(
          kind: DiagnosticFailureKind.other,
        ),
      };

  final DiagnosticFailureKind kind;
  final String? code;
  final RedactedText? reason;
}

/// A server of the provider under test as a report names it: never its link.
final class DiagnosticsServer {
  const DiagnosticsServer({
    required this.id,
    required this.name,
    required this.protocol,
    required this.host,
    required this.port,
    this.countryCode,
  });

  final int id;
  final String name;
  final String protocol;
  final String host;
  final int port;
  final String? countryCode;
}

/// One check address requested through one server.
final class CheckResult {
  const CheckResult({
    required this.address,
    this.status,
    this.milliseconds,
    this.failure,
  });

  final String address;
  final int? status;
  final int? milliseconds;
  final DiagnosticFailure? failure;

  /// Answered with a success status. Redirects are not followed, so a `3xx`
  /// (a captive portal, a rewrite) is not a pass.
  bool get passed =>
      failure == null && status != null && status! >= 200 && status! < 300;
}

sealed class ServerCheck {
  const ServerCheck({required this.server});

  final DiagnosticsServer server;
}

final class ServerWaiting extends ServerCheck {
  const ServerWaiting({required super.server});
}

final class ServerChecking extends ServerCheck {
  const ServerChecking({required super.server});
}

/// The session came up. [checks] holds what each check address gave, passed or
/// not; [exitIpv4] and [exitIpv6] are read from the checks that return one.
final class ServerAnswered extends ServerCheck {
  const ServerAnswered({
    required super.server,
    this.pingMilliseconds,
    this.pingFailure,
    required this.engine,
    required this.connectMilliseconds,
    required this.checks,
    this.exitIpv4,
    this.exitIpv6,
    required this.log,
  });

  final int? pingMilliseconds;
  final DiagnosticFailure? pingFailure;

  /// The engine the session ran on.
  final VpnEngine engine;
  final int connectMilliseconds;
  final List<CheckResult> checks;
  final String? exitIpv4;
  final String? exitIpv6;
  final List<SharedLogLine> log;
}

/// The session did not come up.
final class ServerFailed extends ServerCheck {
  const ServerFailed({
    required super.server,
    this.pingMilliseconds,
    required this.failure,
    this.engine,
    required this.log,
  });

  final int? pingMilliseconds;
  final DiagnosticFailure failure;

  /// Null when no engine carries the server.
  final VpnEngine? engine;
  final List<SharedLogLine> log;
}

/// The run so far, in the provider's order. [stopped] is set when the user
/// ended it before the last server.
final class DiagnosticsProgress {
  const DiagnosticsProgress({required this.servers, this.stopped = false});

  final List<ServerCheck> servers;
  final bool stopped;

  /// Servers with an outcome.
  int get finished =>
      servers.where((s) => s is ServerAnswered || s is ServerFailed).length;

  bool get ended => stopped || finished == servers.length;
}

/// A run in progress. [progress] replays the latest state to a late listener
/// and closes when the run has ended; [stop] ends it at once, keeping what was
/// collected, and puts the user's connection back.
abstract interface class DiagnosticsRun {
  Stream<DiagnosticsProgress> get progress;

  Future<void> stop();
}

/// Starts a run over [provider]'s servers. [checkAddresses] are the user's list;
/// nothing else is ever requested. [restore] reconnects what the run took down
/// and is called only when a session was up at the start.
typedef DiagnosticsStarter =
    DiagnosticsRun Function({
      required VpnService vpn,
      required CheckClient client,
      required ProviderWithServers provider,
      required List<String> checkAddresses,
      required AppPreferences preferences,
      required Future<void> Function() restore,
      required VpnNotificationTexts notification,
    });
