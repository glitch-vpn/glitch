// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:typed_data';

import 'package:glitch_vpn/data/vpn/diagnostics.dart';
import 'package:glitch_vpn/data/vpn/diagnostics_report.dart';
import 'package:glitch_vpn/data/vpn/engine_support.dart';
import 'package:glitch_vpn/data/vpn/routing_plan.dart';
import 'package:glitch_vpn/features/diagnostics/application/report_files.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart' show VpnEngine;

/// A run of [count] servers: the first [checked] have a result, the ones named
/// in [failures] failed with that kind, the rest still wait.
DiagnosticsProgress sampleRun({
  int count = 30,
  int? checked,
  Map<int, DiagnosticFailureKind> failures = const {},
  bool stopped = false,
}) => DiagnosticsProgress(
  stopped: stopped,
  servers: [
    for (var index = 0; index < count; index++)
      _server(index, index < (checked ?? count), failures[index]),
  ],
);

ServerCheck _server(int index, bool done, DiagnosticFailureKind? failure) {
  final server = DiagnosticsServer(
    id: index,
    name: 'Server $index',
    protocol: 'vless',
    host: 'node$index.vpn-example.net',
    port: 443,
  );
  if (!done) return ServerWaiting(server: server);
  if (failure != null) {
    return ServerFailed(
      server: server,
      failure: DiagnosticFailure(kind: failure),
      log: const [],
    );
  }
  return ServerAnswered(
    server: server,
    engine: VpnEngine.xray,
    connectMilliseconds: 400,
    checks: const [],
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
