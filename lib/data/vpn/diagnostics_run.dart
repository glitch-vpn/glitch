// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';
import 'dart:io';

import 'package:glitch_vpn_core/glitch_vpn_core.dart'
    show PingResult, VpnEngine;

import '../../core/result.dart';
import '../db/app_database.dart' show SavedServer;
import '../net/check_client.dart';
import '../repositories/active_connection.dart' show asPoolLink;
import '../repositories/config_repository.dart' show ProviderWithServers;
import '../repositories/settings_repository.dart';
import '../sources/link_parser.dart';
import 'diagnostics.dart';
import 'engine_support.dart' show engineFor;
import 'link_verdicts.dart';
import 'record_redaction.dart';
import 'route_targets.dart' show sessionEngine;
import 'server_relay.dart';
import 'session_records.dart' show LogLevelChoice;
import 'vpn_service.dart';

/// How many log lines one server keeps: the last ones.
const diagnosticsLogLimit = 300;

/// Starts the run and returns at once; the work goes on behind
/// [DiagnosticsRun.progress]. Matches [DiagnosticsStarter].
///
/// Each server is checked through a relay on the engine that carries it, so the
/// user's own connection is never touched.
///
/// Throws [ArgumentError] for an empty [checkAddresses], which the core would
/// read as its own default probe: a caller checks first.
DiagnosticsRun startDiagnostics({
  required VpnService vpn,
  required CheckClient client,
  required ProviderWithServers provider,
  required List<String> checkAddresses,
  required AppPreferences preferences,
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
  );
  unawaited(run._execute());
  return run;
}

/// Thrown into a server's work when the user stops the run.
final class _StopRequested implements Exception {
  const _StopRequested();
}

final class _Run implements DiagnosticsRun {
  _Run({
    required this.vpn,
    required this.client,
    required this.provider,
    required this.checkAddresses,
    required this.preferences,
  });

  final VpnService vpn;
  final CheckClient client;
  final ProviderWithServers provider;
  final List<String> checkAddresses;
  final AppPreferences preferences;

  final _stopSignal = Completer<void>();
  final _finished = Completer<void>();
  final _listeners = <MultiStreamController<DiagnosticsProgress>>[];
  DiagnosticsProgress? _latest;
  bool _closed = false;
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

  /// One server's ping. Stopping the run cancels the subscription, so the
  /// probe does not keep going after the user has stopped.
  Future<List<PingResult>> _ping(String link) async {
    final results = <PingResult>[];
    final done = Completer<void>();
    Object? failure;
    StackTrace? failureTrace;
    var closed = false;
    final subscription = vpn
        .measurePings(
          [link],
          engine: engineFor(preferences.engineMode),
          probeUrl: checkAddresses.first,
        )
        .listen(
          results.add,
          onError: (Object error, StackTrace stack) {
            failure = error;
            failureTrace = stack;
            closed = true;
            if (!done.isCompleted) done.complete();
          },
          onDone: () {
            closed = true;
            if (!done.isCompleted) done.complete();
          },
          cancelOnError: true,
        );
    if (_stopRequested) {
      if (!done.isCompleted) done.complete();
    } else {
      unawaited(
        _stopSignal.future.then((_) {
          if (!done.isCompleted) done.complete();
        }),
      );
    }
    try {
      await done.future;
      if (_stopRequested) throw const _StopRequested();
      if (failure != null) {
        Error.throwWithStackTrace(failure!, failureTrace!);
      }
      return results;
    } finally {
      // Cancel is started and not awaited. The probe is asked to stop when
      // cancel is called, and a cancel that never finishes must not keep the
      // run open. A stream that has already closed is not cancelled.
      if (!closed) {
        unawaited(
          subscription.cancel().then<void>((_) {}, onError: (Object _) {}),
        );
      }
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

    final previousLevel = vpn.logLevel;

    try {
      await vpn.setLogLevel(LogLevelChoice.debug);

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
      client.close();
      await _closeRelay();
      await _guarded(() => vpn.setLogLevel(previousLevel));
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
    int? pingMilliseconds;
    VpnEngine? engine;

    try {
      final link = switch (parseLink(saved.rawLink)) {
        LinkParsed(:final server) => asPoolLink(server),
        LinkFailed() => null,
      };
      if (link == null) return _notCarried(described);

      DiagnosticFailure? pingFailure;
      var measured = const <PingResult>[];
      try {
        measured = await _ping(link.rawLink);
      } on PingRunFailed {
        pingFailure = const DiagnosticFailure(
          kind: DiagnosticFailureKind.other,
          code: DiagnosticFailureCode.ping,
        );
      }
      if (pingFailure == null && measured.isNotEmpty && measured.first.alive) {
        pingMilliseconds = measured.first.delayMs;
      } else {
        pingFailure ??= const DiagnosticFailure(
          kind: DiagnosticFailureKind.unreachable,
          code: DiagnosticFailureCode.ping,
        );
      }

      final keepHosts = {
        saved.host,
        for (final address in checkAddresses)
          if (Uri.tryParse(address)?.host case final host? when host.isNotEmpty)
            host,
      };
      final keepNeedles = [for (final host in keepHosts) host.toLowerCase()];
      logSubscription = vpn.onLog.listen((line) {
        final raw = '${line.component} ${line.message}'.toLowerCase();
        if (!keepNeedles.any(raw.contains)) return;
        log.add(vpn.recordRedactor.reportLog(line, keepHosts: keepHosts));
        if (log.length > diagnosticsLogLimit) log.removeAt(0);
      });

      final available = await _unlessStopped(vpn.availableEngines());
      final LinkVerdicts verdicts;
      switch (await _unlessStopped(vpn.ensureLinkVerdicts([link.rawLink]))) {
        case Ok(:final value):
          verdicts = value;
        case Err():
          return ServerFailed(
            server: described,
            pingMilliseconds: pingMilliseconds,
            failure: const DiagnosticFailure(kind: DiagnosticFailureKind.other),
            log: List.of(log),
          );
      }
      engine = sessionEngine(
        pool: [link],
        named: const [],
        available: available,
        mode: preferences.engineMode,
        verdicts: verdicts,
      );
      if (engine == null) return _notCarried(described, pingMilliseconds);

      // Awaited to the end: a relay that opens after the stop would outlive the
      // run, so the stop is honoured once the core has answered.
      final opened = await vpn.openRelay(link.rawLink, engine: engine);
      // Kept before the stop is honoured, so the clean-up closes it.
      if (opened case Ok(:final value)) _relay = value;
      _throwIfStopped();
      final ServerRelay relay;
      switch (opened) {
        case Ok(:final value):
          relay = value;
        case Err(failure: RelaysNotInBuild()):
          return _notCarried(described, pingMilliseconds);
        case Err(failure: RelayRefused()):
          return ServerFailed(
            server: described,
            pingMilliseconds: pingMilliseconds,
            failure: const DiagnosticFailure(
              kind: DiagnosticFailureKind.engineRefused,
            ),
            engine: engine,
            log: List.of(log),
          );
      }

      final checks = <CheckResult>[];
      int? connectMilliseconds;
      String? exitIpv4;
      String? exitIpv6;
      for (final address in checkAddresses) {
        final check = await _unlessStopped(client.get(address, through: relay));
        checks.add(check.result);
        connectMilliseconds ??= check.connectMilliseconds;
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
      if (checks.every((check) => check.status == null)) {
        return ServerFailed(
          server: described,
          pingMilliseconds: pingMilliseconds,
          failure:
              checks.first.failure ??
              const DiagnosticFailure(kind: DiagnosticFailureKind.other),
          engine: engine,
          log: List.of(log),
        );
      }
      return ServerAnswered(
        server: described,
        pingMilliseconds: pingMilliseconds,
        pingFailure: pingFailure,
        engine: engine,
        connectMilliseconds: connectMilliseconds ?? 0,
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
      unawaited(logSubscription?.cancel() ?? Future<void>.value());
      await _closeRelay();
    }
  }

  ServerFailed _notCarried(
    DiagnosticsServer described, [
    int? pingMilliseconds,
  ]) => ServerFailed(
    server: described,
    pingMilliseconds: pingMilliseconds,
    failure: const DiagnosticFailure(kind: DiagnosticFailureKind.notCarried),
    log: const [],
  );
}
