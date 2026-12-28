// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';
import 'dart:collection';
import 'dart:io';

import 'package:glitch_vpn_core/glitch_vpn_core.dart'
    show PingResult, VpnEngine;

import '../../core/result.dart';
import '../db/app_database.dart' show SavedServer;
import '../net/check_addresses.dart' show defaultProbeAddress;
import '../net/check_client.dart';
import '../repositories/active_connection.dart' show asPoolLink;
import '../repositories/settings_repository.dart';
import '../sources/link_parser.dart';
import 'diagnostics.dart';
import 'diagnostics_time_left.dart';
import 'engine_support.dart' show engineFor;
import 'link_verdicts.dart';
import 'record_redaction.dart';
import 'route_targets.dart' show sessionEngine;
import 'server_relay.dart';
import 'vpn_service.dart';

/// How many log lines one server keeps: the last ones.
const diagnosticsLogLimit = 300;

/// Starts the run and returns at once; the work goes on behind
/// [DiagnosticsRun.progress]. Matches [DiagnosticsStarter].
///
/// Every server of the run is pinged first, side by side. Then each is checked
/// in turn, through a relay on the engine that carries it, so the user's own
/// connection is never touched; a server's check addresses go out together
/// through its one relay. [servers] are the run's, chosen by
/// [diagnosticsServersOf].
///
/// [now] is the clock the time left is counted by.
///
/// Throws [ArgumentError] for an empty [checkAddresses], which the core would
/// read as its own default probe: a caller checks first.
DiagnosticsRun startDiagnostics({
  required VpnService vpn,
  required CheckClient client,
  required List<SavedServer> servers,
  required List<String> checkAddresses,
  required AppPreferences preferences,
  required DateTime Function() now,
}) {
  if (checkAddresses.isEmpty) {
    throw ArgumentError.value(checkAddresses, 'checkAddresses', 'is empty');
  }
  final run = _Run(
    vpn: vpn,
    client: client,
    servers: servers,
    checkAddresses: checkAddresses,
    preferences: preferences,
    now: now,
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
    required this.servers,
    required this.checkAddresses,
    required this.preferences,
    required DateTime Function() now,
  }) : _now = now,
       _timeLeft = DiagnosticsTimeLeft(
         now: now,
         silentServer: CheckClient.defaultTimeout,
       );

  final VpnService vpn;
  final CheckClient client;
  final List<SavedServer> servers;
  final List<String> checkAddresses;
  final AppPreferences preferences;
  final DateTime Function() _now;
  final DiagnosticsTimeLeft _timeLeft;

  final _stopSignal = Completer<void>();
  final _finished = Completer<void>();
  final _listeners = <MultiStreamController<DiagnosticsProgress>>[];
  DiagnosticsProgress? _latest;
  bool _closed = false;
  ServerRelay? _relay;

  /// The run's servers as the last step left them; a step replaces one entry
  /// of a copy, and a tick of the clock shares this list.
  List<ServerCheck> _servers = const [];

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

  void _publish(DiagnosticsProgress state) {
    _latest = state;
    for (final listener in _listeners.toList()) {
      listener.add(state);
    }
  }

  void _emit({bool last = false}) => _publish(
    DiagnosticsProgress(
      servers: _servers,
      stopped: last && _stopRequested,
      timeLeft: last ? null : _timeLeft.left(),
    ),
  );

  /// Replaces the server at [index] with [check] and tells the listeners.
  void _step(int index, ServerCheck check) {
    final servers = List<ServerCheck>.of(_servers)..[index] = check;
    _servers = UnmodifiableListView(servers);
    _emit();
  }

  /// Pings [links] in one call, handing each result with its position in
  /// [links] to [onResult] as it arrives. Stopping the run cancels the
  /// subscription, so the probe does not keep going after the user has
  /// stopped. A run the core refuses as a whole is a [PingRunFailed].
  Future<void> _pingAll(
    List<String> links,
    void Function(PingResult result) onResult,
  ) async {
    final done = Completer<void>();
    Object? failure;
    StackTrace? failureTrace;
    var closed = false;
    final subscription = vpn
        .measurePings(
          links,
          engine: engineFor(preferences.engineMode),
          probeUrl: checkAddresses.first,
          checkCut: true,
        )
        .listen(
          (result) {
            if (!_stopRequested) onResult(result);
          },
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
    final saved = servers;
    _servers = UnmodifiableListView([
      for (final server in saved) ServerWaiting(server: _describe(server)),
    ]);
    _emit();

    final tick = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_timeLeft.started && !_closed) _emit();
    });

    try {
      await vpn.withDiagnosticLogging(() => _checkServers(saved));
    } on Object {
      // Nothing escapes a run: what finished is kept, and the clean-up below
      // still runs.
    } finally {
      tick.cancel();
      client.close();
      await _closeRelay();
      _emit(last: true);
      _closed = true;
      for (final listener in _listeners.toList()) {
        await listener.close();
      }
      _listeners.clear();
      _finished.complete();
    }
  }

  Future<void> _checkServers(List<SavedServer> saved) async {
    final pings = await _pingServers(saved);
    final silent = pings.where((ping) => !ping.reachedServer).length;
    _timeLeft.start(silent: silent, living: saved.length - silent);
    _emit();

    for (var index = 0; index < saved.length; index++) {
      if (_stopRequested) break;
      final ping = pings[index];
      final waiting = _servers[index];
      _step(
        index,
        ServerChecking(
          server: waiting.server,
          pingMilliseconds: ping.milliseconds,
          pingFailure: ping.failure,
        ),
      );
      final startedAt = _now();
      final outcome = await _checkServer(
        saved[index],
        waiting.server,
        ping,
        _gatheredLogs[index]!,
      );
      if (outcome == null) break;
      _timeLeft.finished(
        living: ping.reachedServer,
        took: _now().difference(startedAt),
      );
      _step(index, outcome);
    }
  }

  /// The log lines of the pings, by the server whose host they name, kept for
  /// the server's own log.
  final _gatheredLogs = <int, List<SharedLogLine>>{};

  /// Pings every server in one call. Each result stands in its server's state
  /// as it comes. A server the run has no link for, or whose ping did not
  /// answer, has a failure.
  Future<List<_Ping>> _pingServers(List<SavedServer> saved) async {
    final links = <String>[];
    final serverOf = <int>[];
    for (final (index, server) in saved.indexed) {
      _gatheredLogs[index] = [];
      if (parseLink(server.rawLink) case LinkParsed(:final server)) {
        links.add(server.rawLink);
        serverOf.add(index);
      }
    }
    final unreachable = _Ping.failed(DiagnosticFailureKind.unreachable);
    final pings = List<_Ping>.filled(saved.length, unreachable);
    void settle(int index, _Ping ping) {
      pings[index] = ping;
      _step(
        index,
        ServerWaiting(
          server: _servers[index].server,
          pingMilliseconds: ping.milliseconds,
          pingFailure: ping.failure,
        ),
      );
    }

    final needles = [for (final server in saved) server.host.toLowerCase()];
    final logSubscription = vpn.onLog.listen((line) {
      final raw = '${line.component} ${line.message}'.toLowerCase();
      for (final (index, needle) in needles.indexed) {
        if (!raw.contains(needle)) continue;
        final gathered = _gatheredLogs[index]!;
        gathered.add(
          vpn.recordRedactor.reportLog(line, keepHosts: {saved[index].host}),
        );
        if (gathered.length > diagnosticsLogLimit) gathered.removeAt(0);
      }
    });
    try {
      final answered = <int>{};
      try {
        await _pingAll(links, (result) {
          if (result.index < 0 || result.index >= serverOf.length) return;
          final index = serverOf[result.index];
          answered.add(index);
          settle(index, switch (result) {
            _ when !result.wasMeasured => _Ping.failed(
              DiagnosticFailureKind.other,
            ),
            _ when result.alive => _Ping.answered(result.delayMs),
            _ when result.wasCut => const _Ping.cut(),
            _ => unreachable,
          });
        });
      } on PingRunFailed {
        for (final index in serverOf) {
          if (!answered.contains(index)) {
            settle(index, _Ping.failed(DiagnosticFailureKind.other));
          }
        }
      }
    } finally {
      unawaited(logSubscription.cancel());
    }
    return pings;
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

  /// One server's outcome, or null when the user stopped the run first. [ping]
  /// is what the run's pings said of it, [pingLog] the log lines they gave.
  Future<ServerCheck?> _checkServer(
    SavedServer saved,
    DiagnosticsServer described,
    _Ping ping,
    List<SharedLogLine> pingLog,
  ) async {
    final log = List.of(pingLog);
    StreamSubscription<Object?>? logSubscription;
    final pingMilliseconds = ping.milliseconds;
    final pingFailure = ping.failure;
    VpnEngine? engine;

    try {
      final link = switch (parseLink(saved.rawLink)) {
        LinkParsed(:final server) => asPoolLink(server),
        LinkFailed() => null,
      };
      if (link == null) return _notCarried(described);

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

      final outcomes = await _unlessStopped(
        Future.wait([
          for (final address in checkAddresses)
            client.get(address, through: relay),
        ]),
      );
      final checks = <CheckResult>[];
      int? connectMilliseconds;
      String? exitIpv4;
      String? exitIpv6;
      for (final check in outcomes) {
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
      if (_failureOfCut(ping, checks.first) case final failure?) {
        return ServerFailed(
          server: described,
          failure: failure,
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

  /// Why a server whose pages answered still fails: the network cuts its
  /// connections, and the check pages are too small to meet the cut. Where the
  /// ping's failure does not say so, the ping's own page passing right after
  /// ([firstCheck]) leaves the longer connection as what failed. The core looks
  /// for a cut only over a page such as [defaultProbeAddress].
  DiagnosticFailure? _failureOfCut(_Ping ping, CheckResult firstCheck) {
    if (ping.wasCut) return ping.failure;
    final pageAloneAnswered =
        ping.failure?.kind == DiagnosticFailureKind.unreachable &&
        firstCheck.address == defaultProbeAddress &&
        firstCheck.passed;
    return pageAloneAnswered
        ? const DiagnosticFailure(
          kind: DiagnosticFailureKind.closed,
          code: DiagnosticFailureCode.ping,
        )
        : null;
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

/// What the run's ping said of one server: its delay, or why it has none.
final class _Ping {
  const _Ping.answered(int this.milliseconds) : failure = null;

  _Ping.failed(DiagnosticFailureKind kind)
    : milliseconds = null,
      failure = DiagnosticFailure(kind: kind, code: DiagnosticFailureCode.ping);

  const _Ping.cut()
    : milliseconds = null,
      failure = const DiagnosticFailure(
        kind: DiagnosticFailureKind.closed,
        code: DiagnosticFailureCode.cut,
      );

  final int? milliseconds;
  final DiagnosticFailure? failure;

  bool get wasCut => failure?.code == DiagnosticFailureCode.cut;

  bool get reachedServer => milliseconds != null || wasCut;
}
