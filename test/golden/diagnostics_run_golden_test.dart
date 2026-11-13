// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/ui/glitch_button.dart';
import 'package:glitch_vpn/data/data_providers.dart' hide preferences;
import 'package:glitch_vpn/data/db/app_database.dart';
import 'package:glitch_vpn/data/net/check_addresses.dart';
import 'package:glitch_vpn/data/vpn/diagnostics.dart';
import 'package:glitch_vpn/features/diagnostics/application/diagnostics_restore.dart';
import 'package:glitch_vpn/features/diagnostics/application/report_files.dart';
import 'package:glitch_vpn/features/diagnostics/presentation/diagnostics_panel.dart';
import 'package:glitch_vpn/i18n/translations.g.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart'
    show CoreVersions, VpnEngine;

import '../support/diagnostics_run.dart';
import '../support/diagnostics_step_host.dart';
import '../support/fake_diagnostics_run.dart';
import '../support/fake_vpn_service.dart';
import '../support/panel_host.dart';
import '../support/pump_screen.dart';

// K27, the run step in the container the shell opens: DS3 in the desktop
// drawer of the simple window, DP2 of the advanced one, DM3 in the phone's
// sheet, and the result a Stop leads to. The servers and their results are made
// up.

final _labels = AppLocale.en.buildSync();

const _cities = [
  ('Amsterdam', 'nl'),
  ('Frankfurt', 'de'),
  ('Helsinki', 'fi'),
  ('London', 'gb'),
  ('New York', 'us'),
  ('Istanbul', 'tr'),
];

const _addresses = 6;

/// [count] servers: the first [done] have a result, the one after is being
/// checked when [checking], the rest wait. [failures] maps a row to its kind,
/// [partial] a row to the checks it passed.
DiagnosticsProgress _run({
  required int count,
  required int done,
  bool checking = true,
  Map<int, DiagnosticFailureKind> failures = const {},
  Map<int, int> partial = const {},
}) => DiagnosticsProgress(
  servers: [
    for (var index = 0; index < count; index++)
      () {
        final (city, country) = _cities[index % _cities.length];
        final server = DiagnosticsServer(
          id: index,
          name: '$city ${index ~/ _cities.length + 1}',
          protocol: 'vless',
          host: 'node$index.vpn-example.net',
          port: 443,
          countryCode: country,
        );
        if (index > done || (index == done && !checking)) {
          return ServerWaiting(server: server);
        }
        if (index == done) return ServerChecking(server: server);
        final failure = failures[index];
        if (failure != null) {
          return ServerFailed(
            server: server,
            failure: DiagnosticFailure(kind: failure),
            log: const [],
          );
        }
        final ping = 48 + (index * 53) % 420;
        final passed = partial[index] ?? _addresses;
        return ServerAnswered(
          server: server,
          engine: VpnEngine.xray,
          pingMilliseconds: ping,
          connectMilliseconds: ping * 2 + 140 + (index * 31) % 90,
          checks: [
            for (var check = 0; check < _addresses; check++)
              CheckResult(
                address: 'https://example.com/$check',
                status: check < passed ? 204 : 503,
                milliseconds: 80,
              ),
          ],
          log: const [],
        );
      }(),
  ],
);

typedef _Case =
    ({String name, DiagnosticsProgress run, bool stop, Set<String> shells});

final _cases = <_Case>[
  // The first moment of a run: nothing has an answer.
  (
    name: 'waiting',
    run: _run(count: 30, done: 0, checking: false),
    stop: false,
    shells: {'simple', 'mobile'},
  ),
  // DS3, DP2, DM3: twelve servers answered, one is being checked.
  (
    name: 'mixed',
    run: _run(
      count: 30,
      done: 12,
      failures: {
        3: DiagnosticFailureKind.timedOut,
        8: DiagnosticFailureKind.tlsHandshake,
      },
      partial: {6: 4},
    ),
    stop: false,
    shells: {'simple', 'advanced', 'mobile'},
  ),
  // Stop at the twelfth server: the result holds what was checked.
  (
    name: 'stopped',
    run: _run(
      count: 30,
      done: 12,
      failures: {3: DiagnosticFailureKind.timedOut},
      partial: {6: 4},
    ),
    stop: true,
    shells: {'simple', 'mobile'},
  ),
];

void main() {
  setUpAll(loadAppFonts);

  late AppDatabase db;
  setUp(() => db = AppDatabase.inMemory());
  tearDown(() => db.close());

  for (final shell in goldenShells.entries) {
    for (final variant in goldenVariants.entries) {
      for (final c in _cases.where((c) => c.shells.contains(shell.key))) {
        testWidgets('diagnostics run ${c.name} ${shell.key} ${variant.key}', (
          tester,
        ) async {
          late FakeDiagnosticsRun run;
          final host = await pumpPanelHost(
            tester,
            mode: shell.value,
            variant: variant.value,
            overrides: [
              ...diagnosticsOverrides(
                settings: FakeCheckSettings(defaultCheckAddresses, db),
                groups: threeProviders(),
              ),
              vpnServiceProvider.overrideWithValue(FakeVpnService()),
              coreVersionsProvider.overrideWith(
                (ref) async => const CoreVersions(),
              ),
              reportFilesProvider.overrideWithValue(FakeReportFiles()),
              diagnosticsStarterProvider.overrideWithValue(({
                required vpn,
                required client,
                required provider,
                required checkAddresses,
                required preferences,
                required restore,
                required notification,
              }) {
                run = FakeDiagnosticsRun(client)..emit(c.run);
                return run;
              }),
            ],
          );
          unawaited(showDiagnosticsPanel(host.context));
          await pumpFrames(tester);
          await tester.tap(
            find.widgetWithText(GlitchButton, _labels.diagnostics.run),
          );
          await pumpFrames(tester);
          if (c.stop) {
            await tester.tap(
              find.widgetWithText(GlitchButton, _labels.diagnostics.stop),
            );
            await pumpFrames(tester);
            await pumpFrames(tester);
          }

          // The flags load after the rows are built.
          await precacheVisibleImages(tester, settle: false);
          await pumpFrames(tester);

          await expectLater(
            find.byType(MaterialApp),
            matchesGoldenFile(
              'goldens/diagnostics_run_${c.name}_${shell.key}_${variant.key}.png',
            ),
          );
        });
      }
    }
  }
}
