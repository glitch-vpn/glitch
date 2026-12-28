// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:glitch_vpn_core/glitch_vpn_core.dart' show VpnEngine;

import '../net/check_client.dart';
import '../db/app_database.dart' show SavedServer;
import '../repositories/settings_repository.dart';
import 'record_redaction.dart';
import 'vpn_service.dart';

/// What a probe or a check of a diagnostics run failed on, in the words a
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

  /// The core refused to open the relay for the server.
  engineRefused,
  other,
}

/// The short machine codes a failure of a report carries, kept apart from the
/// [DiagnosticFailureKind] they refine.
abstract final class DiagnosticFailureCode {
  static const ping = 'ping';

  /// The network drops the server's connections after their first kilobytes.
  static const cut = 'cut';

  /// A check address that is not an http or https address of a public host.
  static const address = 'address';
  static const localAddress = 'local_address';

  /// The relay to the server did not carry the request.
  static const relay = 'relay';
}

/// One failure: its [kind], a short machine [code] where the source has one,
final class DiagnosticFailure {
  const DiagnosticFailure({required this.kind, this.code});

  final DiagnosticFailureKind kind;
  final String? code;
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
    this.isSentOn = false,
    this.milliseconds,
    this.failure,
  });

  final String address;
  final int? status;

  /// The site of an address the user added answered with a redirect to a public
  /// address, as `example.com` does to its `www`. Never set for one of the
  /// default addresses, where a redirect is a captive portal or a rewrite.
  final bool isSentOn;
  final int? milliseconds;
  final DiagnosticFailure? failure;

  /// The site answered through the server: with a success status, or by sending
  /// the request on ([isSentOn]). Any other `3xx` is not a pass.
  bool get passed =>
      failure == null &&
      status != null &&
      (isSentOn || (status! >= 200 && status! < 300));
}

sealed class ServerCheck {
  const ServerCheck({
    required this.server,
    this.pingMilliseconds,
    this.pingFailure,
  });

  final DiagnosticsServer server;

  /// The ping's answer, which stands in the server's state from the moment the
  /// run's pings bring it, before the server is checked. A server whose ping
  /// did not answer has [pingFailure] instead; neither is set before then.
  final int? pingMilliseconds;
  final DiagnosticFailure? pingFailure;

  /// Whether the server has been answered or has failed, as opposed to waiting
  /// or being checked.
  bool get hasOutcome => switch (this) {
    ServerAnswered() || ServerFailed() => true,
    ServerWaiting() || ServerChecking() => false,
  };
}

final class ServerWaiting extends ServerCheck {
  const ServerWaiting({
    required super.server,
    super.pingMilliseconds,
    super.pingFailure,
  });
}

final class ServerChecking extends ServerCheck {
  const ServerChecking({
    required super.server,
    super.pingMilliseconds,
    super.pingFailure,
  });
}

/// The relay opened. [checks] holds what each check address gave, passed or
/// not; [exitIpv4] and [exitIpv6] are read from the checks that return one.
final class ServerAnswered extends ServerCheck {
  const ServerAnswered({
    required super.server,
    super.pingMilliseconds,
    super.pingFailure,
    required this.engine,
    required this.connectMilliseconds,
    required this.checks,
    this.exitIpv4,
    this.exitIpv6,
    required this.log,
  });

  /// The engine the relay ran on.
  final VpnEngine engine;

  /// How long the first check took to get through the server: from its request
  /// to the relay's reply to the CONNECT.
  final int connectMilliseconds;
  final List<CheckResult> checks;
  final String? exitIpv4;
  final String? exitIpv6;
  final List<SharedLogLine> log;
}

/// No check got an answer from the server, or the relay did not open.
final class ServerFailed extends ServerCheck {
  const ServerFailed({
    required super.server,
    super.pingMilliseconds,
    required this.failure,
    this.engine,
    required this.log,
  });

  final DiagnosticFailure failure;

  /// Null when no engine carries the server.
  final VpnEngine? engine;
  final List<SharedLogLine> log;
}

/// The run so far, in the order of the servers it checks. [stopped] is set when
/// the user ended it before the last server. [timeLeft] is the run's own
/// estimate of what remains: null before the pings have told how long the
/// servers will take, and once the run has ended.
final class DiagnosticsProgress {
  const DiagnosticsProgress({
    required this.servers,
    this.stopped = false,
    this.timeLeft,
  });

  final List<ServerCheck> servers;
  final bool stopped;
  final Duration? timeLeft;

  /// The same servers with another [timeLeft]: a tick of the clock shares the
  /// list.
  DiagnosticsProgress withTimeLeft(Duration? timeLeft) => DiagnosticsProgress(
    servers: servers,
    stopped: stopped,
    timeLeft: timeLeft,
  );

  /// Servers with an outcome.
  int get finished => servers.where((check) => check.hasOutcome).length;

  bool get ended => stopped || finished == servers.length;
}

/// A run in progress. [progress] replays the latest state to a late listener
/// and closes when the run has ended; [stop] ends it at once, keeping what was
/// collected, and puts the user's connection back.
abstract interface class DiagnosticsRun {
  Stream<DiagnosticsProgress> get progress;

  Future<void> stop();
}

/// Starts a run over [servers]. [checkAddresses] are the user's list;
/// nothing else is ever requested.
typedef DiagnosticsStarter =
    DiagnosticsRun Function({
      required VpnService vpn,
      required CheckClient client,
      required List<SavedServer> servers,
      required List<String> checkAddresses,
      required AppPreferences preferences,
      required DateTime Function() now,
    });
