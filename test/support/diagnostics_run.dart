// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:typed_data';

import 'package:glitch/data/vpn/diagnostics.dart';
import 'package:glitch/data/vpn/diagnostics_report.dart';
import 'package:glitch/data/vpn/engine_support.dart';
import 'package:glitch/data/vpn/routing_plan.dart';
import 'package:glitch/features/diagnostics/application/report_files.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart' show VpnEngine;

/// The cities a made-up run names its servers after, in turn.
const sampleCities = [
  ('Amsterdam', 'nl'),
  ('Frankfurt', 'de'),
  ('Helsinki', 'fi'),
  ('London', 'gb'),
  ('New York', 'us'),
  ('Istanbul', 'tr'),
];

/// Thirty servers named after [sampleCities], six checks each: the first
/// [checked] answered, two of them failing and one passing four checks.
DiagnosticsProgress sampleMixedRun({
  int checked = 12,
  bool checking = false,
  Duration? timeLeft,
}) => sampleRun(
  timeLeft: timeLeft,
  count: 30,
  checked: checked,
  checking: checking,
  places: sampleCities,
  checksPerServer: 6,
  failures: {
    3: DiagnosticFailureKind.timedOut,
    8: DiagnosticFailureKind.tlsHandshake,
  },
  passedChecks: {6: 4},
);

/// A run of [count] servers: the first [checked] have a result, the one after
/// is being checked when [checking], the ones named in [failures] failed with
/// that kind, the rest still wait.
///
/// With [places], servers are named after those cities in turn, carry their
/// country and timings, and each answer holds [checksPerServer] checks, of which
/// [passedChecks] names how many a row passed (every one by default).
DiagnosticsProgress sampleRun({
  int count = 30,
  int? checked,
  bool checking = false,
  Map<int, DiagnosticFailureKind> failures = const {},
  List<(String city, String countryCode)> places = const [],
  int checksPerServer = 0,
  Map<int, int> passedChecks = const {},
  bool stopped = false,
  Duration? timeLeft,
}) => DiagnosticsProgress(
  stopped: stopped,
  timeLeft: timeLeft,
  servers: [
    for (var index = 0; index < count; index++)
      _server(
        index,
        done: index < (checked ?? count),
        checking: checking && index == (checked ?? count),
        failure: failures[index],
        place: places.isEmpty ? null : places[index % places.length],
        placeRound: index ~/ (places.isEmpty ? 1 : places.length),
        checksPerServer: checksPerServer,
        passedChecks: passedChecks[index] ?? checksPerServer,
      ),
  ],
);

ServerCheck _server(
  int index, {
  required bool done,
  required bool checking,
  required DiagnosticFailureKind? failure,
  required (String, String)? place,
  required int placeRound,
  required int checksPerServer,
  required int passedChecks,
}) {
  final server = DiagnosticsServer(
    id: index,
    name: place == null ? 'Server $index' : '${place.$1} ${placeRound + 1}',
    protocol: 'vless',
    host: 'node$index.vpn-example.net',
    port: 443,
    countryCode: place?.$2,
  );
  if (checking) return ServerChecking(server: server);
  if (!done) return ServerWaiting(server: server);
  if (failure != null) {
    return ServerFailed(
      server: server,
      failure: DiagnosticFailure(kind: failure),
      log: const [],
    );
  }
  final ping = 48 + (index * 53) % 420;
  return ServerAnswered(
    server: server,
    engine: VpnEngine.xray,
    pingMilliseconds: place == null ? null : ping,
    connectMilliseconds:
        place == null ? 400 : ping * 2 + 140 + (index * 31) % 90,
    checks: [
      for (var check = 0; check < checksPerServer; check++)
        CheckResult(
          address: 'https://example.com/$check',
          status: check < passedChecks ? 204 : 503,
          milliseconds: 80,
        ),
    ],
    log: const [],
  );
}

DiagnosticsReport sampleReport(DiagnosticsProgress run) => DiagnosticsReport.of(
  run,
  ReportContext(
    createdAt: DateTime.utc(2026, 11, 13, 9, 30, 5),
    appVersion: '0.4.2',
    coreVersion: '1.8.0',
    engines: const {},
    os: 'Android 13',
    engineMode: EngineMode.auto,
    routingMode: RoutingDepth.standard,
    providerName: 'Example Provider',
    providerServerCount: run.servers.length,
    checkAddresses: const [],
  ),
);

/// Answers as told and remembers what it was handed.
class FakeReportFiles implements ReportFiles {
  FakeReportFiles({this.saves = true, this.shares = true, this.saveError});

  final bool saves;
  final bool shares;
  final Object? saveError;
  final saved = <(String, Uint8List)>[];
  final shared = <(String, Uint8List)>[];

  @override
  Future<bool> save(String name, Uint8List bytes) async {
    if (saveError != null) throw saveError!;
    saved.add((name, bytes));
    return saves;
  }

  @override
  Future<bool> share(String name, Uint8List bytes) async {
    shared.add((name, bytes));
    return shares;
  }
}
