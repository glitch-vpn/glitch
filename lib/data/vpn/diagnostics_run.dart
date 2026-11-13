// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';
import 'dart:io';

import 'package:glitch_vpn_core/glitch_vpn_core.dart'
    show VpnEngine, VpnNotificationTexts;
import 'package:glitch_vpn_core/vpn_status_channel.dart' show VpnStatus;

import '../../core/result.dart';
import '../db/app_database.dart' show SavedServer;
import '../net/check_client.dart';
import '../repositories/active_connection.dart' show asPoolLink;
import '../repositories/config_repository.dart' show ProviderWithServers;
import '../repositories/settings_repository.dart';
import '../sources/link_parser.dart';
import 'diagnostics.dart';
import 'engine_support.dart' show engineFor;
import 'record_redaction.dart';
import 'server_relay.dart';
import 'session_records.dart' show LogLevelChoice;
import 'vpn_service.dart';

/// How long a session may take to report connected or refused.
const diagnosticsConnectTimeout = Duration(seconds: 20);

/// How many log lines one server keeps: the last ones.
const diagnosticsLogLimit = 300;

/// Starts the run and returns at once; the work goes on behind
/// [DiagnosticsRun.progress]. Matches [DiagnosticsStarter].
///
/// Throws [ArgumentError] for an empty [checkAddresses], which the core would
/// read as its own default probe: a caller checks first.
DiagnosticsRun startDiagnostics({
  required VpnService vpn,
  required CheckClient client,
  required ProviderWithServers provider,
  required List<String> checkAddresses,
  required AppPreferences preferences,
  required String geoAssetsDir,
  required Future<void> Function() restore,
  required VpnNotificationTexts notification,
}) {
  if (checkAddresses.isEmpty) {
    throw ArgumentError.value(checkAddresses, 'checkAddresses', 'is empty');
  }
  final run = _Run(
    vpn: vpn,
    client: client,
    provider: provider,
    checkAddresses: checkAddresses,
    preferences: preferences,
    geoAssetsDir: geoAssetsDir,
    restore: restore,
    notification: notification,
  );
  unawaited(run._execute());
  return run;
}

/// Thrown into a server's work when the user stops the run.
final class _StopRequested implements Exception {
  const _StopRequested();
}

sealed class _SessionOutcome {
  const _SessionOutcome();
}

final class _SessionConnected extends _SessionOutcome {
  const _SessionConnected();
}

final class _SessionFailed extends _SessionOutcome {
  const _SessionFailed(this.failure);

  final DiagnosticFailure failure;
}

_SessionFailed _sessionFailedWith(String code) => _SessionFailed(
  DiagnosticFailure(kind: DiagnosticFailureKind.other, code: code),
);

final class _Run implements DiagnosticsRun {
  _Run({
    required this.vpn,
    required this.client,
    required this.provider,
    required this.checkAddresses,
    required this.preferences,
    required this.geoAssetsDir,
    required this.restore,
    required this.notification,
  });

  final VpnService vpn;
  final CheckClient client;
  final ProviderWithServers provider;
  final List<String> checkAddresses;
  final AppPreferences preferences;
  final String geoAssetsDir;
  final Future<void> Function() restore;
  final VpnNotificationTexts notification;

  final _stopSignal = Completer<void>();
  final _finished = Completer<void>();
  final _listeners = <MultiStreamController<DiagnosticsProgress>>[];
  DiagnosticsProgress? _latest;
  bool _closed = false;
  bool _userTurnedVpnOff = false;
  ServerRelay? _relay;

  @override
  Stream<DiagnosticsProgress> get progress => Stream.multi((listener) {
    final latest = _latest;
    if (latest != null) listener.add(latest);
    if (_closed) {
      listener.close();
      return;
    }
    _listeners.add(listener);
    listener.onCancel = () => _listeners.remove(listener);
  }, isBroadcast: true);

  @override
  Future<void> stop() {
    if (!_stopSignal.isCompleted) _stopSignal.complete();
    return _finished.future;
  }

  bool get _stopRequested => _stopSignal.isCompleted;

  void _emit(List<ServerCheck> servers, {bool last = false}) {
    final state = DiagnosticsProgress(
      servers: List.unmodifiable(servers),
      stopped: last && _stopRequested,
    );
    _latest = state;
    for (final listener in _listeners.toList()) {
      listener.add(state);
    }
  }

  /// Resolves with [work], or throws [_StopRequested] the moment the user stops.
  Future<T> _unlessStopped<T>(Future<T> work) {
    if (_stopRequested) {
      unawaited(work.then<void>((_) {}, onError: (_) {}));
      return Future.error(const _StopRequested());
    }
    final result = Completer<T>();
    _stopSignal.future.then((_) {
      if (!result.isCompleted) result.completeError(const _StopRequested());
    });
    work.then(
      (value) {
        if (!result.isCompleted) result.complete(value);
      },
      onError: (Object error, StackTrace trace) {
        if (!result.isCompleted) result.completeError(error, trace);
      },
    );
    return result.future;
  }

  void _throwIfStopped() {
    if (_stopRequested) throw const _StopRequested();
  }

  Future<void> _execute() async {
    final servers = <ServerCheck>[
      for (final saved in provider.servers)
        ServerWaiting(server: _describe(saved)),
    ];
    _emit(servers);

    final userSessionWasUp = switch (vpn.status.status) {
      VpnStatus.connected || VpnStatus.connecting => true,
      _ => false,
    };
    final previousLevel = vpn.logLevel;

    // Our own disconnects never come through here, so a request is the user
    // turning the VPN off (the notification's Disconnect, or a revoke): the run
    // ends, and the session it took is not given back.
    final disconnectRequests = vpn.onDisconnectRequested.listen((_) {
      _userTurnedVpnOff = true;
      if (!_stopSignal.isCompleted) _stopSignal.complete();
    });

    try {
      await vpn.setLogLevel(LogLevelChoice.debug);
      if (userSessionWasUp) await vpn.disconnect();

      for (var index = 0; index < servers.length; index++) {
        if (_stopRequested) break;
        final saved = provider.servers[index];
        final waiting = servers[index];
        servers[index] = ServerChecking(server: waiting.server);
        _emit(servers);
        final outcome = await _checkServer(saved, waiting.server);
        if (outcome == null) break;
        servers[index] = outcome;
        _emit(servers);
      }
    } on Object {
      // Nothing escapes a run: what finished is kept, and the clean-up below
      // still runs.
    } finally {
      unawaited(disconnectRequests.cancel());
      client.close();
      await _closeRelay();
      await _guarded(vpn.disconnect);
      await _guarded(() => vpn.setLogLevel(previousLevel));
      if (userSessionWasUp && !_userTurnedVpnOff) await _guarded(restore);
      _emit(servers, last: true);
      _closed = true;
      for (final listener in _listeners.toList()) {
        await listener.close();
      }
      _listeners.clear();
      _finished.complete();
    }
  }

  Future<void> _guarded(Future<void> Function() step) async {
    try {
      await step();
    } on Object {
      // A step of the clean-up failing must not stop the steps after it.
    }
  }

  Future<void> _closeRelay() async {
    final relay = _relay;
    _relay = null;
    if (relay != null) await _guarded(relay.close);
  }

  DiagnosticsServer _describe(SavedServer saved) => DiagnosticsServer(
    id: saved.id,
    name: saved.name,
    protocol: saved.protocol.label,
    host: saved.host,
    port: saved.port,
    countryCode: saved.countryCode,
  );

  /// One server's outcome, or null when the user stopped the run first.
  Future<ServerCheck?> _checkServer(
    SavedServer saved,
    DiagnosticsServer described,
  ) async {
    final log = <SharedLogLine>[];
    StreamSubscription<Object?>? logSubscription;
    StreamSubscription<Object?>? statusSubscription;
    StreamSubscription<Object?>? refusalSubscription;
    Timer? timeout;
    int? pingMilliseconds;
    VpnEngine? engine;

    try {
      final link = switch (parseLink(saved.rawLink)) {
        LinkParsed(:final server) => asPoolLink(server),
        LinkFailed() => null,
      };
      if (link == null) {
        return ServerFailed(
          server: described,
          failure: const DiagnosticFailure(
            kind: DiagnosticFailureKind.notCarried,
          ),
          log: const [],
        );
      }

      DiagnosticFailure? pingFailure;
      final ping = await _unlessStopped(
        vpn.measurePings(
          [link.rawLink],
          engine: engineFor(preferences.engineMode),
          probeUrl: checkAddresses.first,
        ),
      );
      switch (ping) {
        case Ok(:final value) when value.isNotEmpty && value.first.alive:
          pingMilliseconds = value.first.delayMs;
        case Ok():
          pingFailure = const DiagnosticFailure(
            kind: DiagnosticFailureKind.unreachable,
            code: DiagnosticFailureCode.ping,
          );
        case Err():
          pingFailure = const DiagnosticFailure(
            kind: DiagnosticFailureKind.other,
            code: DiagnosticFailureCode.ping,
          );
      }

      final keepHosts = {
        saved.host,
        for (final address in checkAddresses)
          if (Uri.tryParse(address)?.host case final host? when host.isNotEmpty)
            host,
      };
      DiagnosticFailure refused(ConnectFailure failure) {
        final connectFailure = DiagnosticFailure.ofConnect(failure);
        final reason = connectFailure.reason;
        if (reason == null) return connectFailure;
        return DiagnosticFailure(
          kind: connectFailure.kind,
          code: connectFailure.code,
          reason: vpn.recordRedactor.reportForm(
            reason.value,
            keepHosts: keepHosts,
          ),
        );
      }

      logSubscription = vpn.onLog.listen((line) {
        log.add(vpn.recordRedactor.reportLog(line, keepHosts: keepHosts));
        if (log.length > diagnosticsLogLimit) log.removeAt(0);
      });

      final session = Completer<_SessionOutcome>();
      void settle(_SessionOutcome outcome) {
        if (!session.isCompleted) session.complete(outcome);
      }

      // A `disconnected` still on its way from the previous session is not
      // this connect's: it counts only once this connect has said `connecting`.
      var connecting = false;
      statusSubscription = vpn.onStatusChanged.listen((update) {
        switch (update.status) {
          case VpnStatus.connecting:
            connecting = true;
          case VpnStatus.connected:
            settle(const _SessionConnected());
          case VpnStatus.error when update.reason?.trim().isNotEmpty != true:
            settle(_sessionFailedWith(DiagnosticFailureCode.error));
          case VpnStatus.disconnected when connecting:
            settle(_sessionFailedWith(DiagnosticFailureCode.disconnected));
          default:
        }
      });
      refusalSubscription = vpn.onDiagnosticsRefused.listen(
        (refusal) => settle(_SessionFailed(refused(refusal))),
      );
      timeout = Timer(
        diagnosticsConnectTimeout,
        () => settle(
          const _SessionFailed(
            DiagnosticFailure(kind: DiagnosticFailureKind.timedOut),
          ),
        ),
      );
      final connectTimer = Stopwatch()..start();
      // Awaited to the end: a session that comes up after the run ended would
      // outlive it, so a stop is honoured once the core has answered and the
      // clean-up below takes the session down.
      final started = await vpn.connectForDiagnostics(
        link,
        preferences.engineMode,
        preferences.tlsFingerprint,
        checkAddresses.first,
        geoAssetsDir: geoAssetsDir,
        notification: notification,
      );
      _throwIfStopped();
      switch (started) {
        case Err(:final failure):
          return ServerFailed(
            server: described,
            pingMilliseconds: pingMilliseconds,
            failure: refused(failure),
            log: List.of(log),
          );
        case Ok(:final value):
          engine = value;
      }
      final outcome = await _unlessStopped(session.future);
      connectTimer.stop();
      timeout.cancel();
      switch (outcome) {
        case _SessionFailed(:final failure):
          return ServerFailed(
            server: described,
            pingMilliseconds: pingMilliseconds,
            failure: failure,
            engine: engine,
            log: List.of(log),
          );
        case _SessionConnected():
      }
      final checks = <CheckResult>[];
      String? exitIpv4;
      String? exitIpv6;
      final opened = await vpn.openRelay(link.rawLink, engine: engine);
      // Kept before the stop is honoured, so the clean-up closes it.
      if (opened case Ok(:final value)) _relay = value;
      _throwIfStopped();
      switch (opened) {
        case Err():
          for (final address in checkAddresses) {
            checks.add(
              CheckResult(
                address: address,
                failure: const DiagnosticFailure(
                  kind: DiagnosticFailureKind.other,
                  code: DiagnosticFailureCode.relay,
                ),
              ),
            );
          }
        case Ok(:final value):
          for (final address in checkAddresses) {
            final check = await _unlessStopped(
              client.get(address, through: value),
            );
            checks.add(check.result);
            final exit = check.exitAddress;
            if (exit == null) continue;
            switch (InternetAddress.tryParse(exit)?.type) {
              case InternetAddressType.IPv4:
                exitIpv4 ??= exit;
              case InternetAddressType.IPv6:
                exitIpv6 ??= exit;
              default:
            }
          }
      }
      return ServerAnswered(
        server: described,
        pingMilliseconds: pingMilliseconds,
        pingFailure: pingFailure,
        engine: engine,
        connectMilliseconds: connectTimer.elapsedMilliseconds,
        checks: checks,
        exitIpv4: exitIpv4,
        exitIpv6: exitIpv6,
        log: List.of(log),
      );
    } on _StopRequested {
      return null;
    } on Object catch (error) {
      return ServerFailed(
        server: described,
        pingMilliseconds: pingMilliseconds,
        failure: DiagnosticFailure(
          kind: DiagnosticFailureKind.other,
          code: error.runtimeType.toString(),
        ),
        engine: engine,
        log: List.of(log),
      );
    } finally {
      timeout?.cancel();
      unawaited(logSubscription?.cancel() ?? Future<void>.value());
      unawaited(statusSubscription?.cancel() ?? Future<void>.value());
      unawaited(refusalSubscription?.cancel() ?? Future<void>.value());
      await _closeRelay();
      await _guarded(vpn.disconnect);
    }
  }
}
