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
import 'package:glitch_vpn/features/diagnostics/application/report_files.dart';
import 'package:glitch_vpn/features/diagnostics/presentation/diagnostics_panel.dart';
import 'package:glitch_vpn/i18n/translations.g.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart' show CoreVersions;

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

typedef _Case =
    ({String name, DiagnosticsProgress run, bool stop, Set<String> shells});

final _cases = <_Case>[
  // The first moment of a run: nothing has an answer.
  (
    name: 'waiting',
    run: sampleRun(
      count: 30,
      checked: 0,
      places: _cities,
      checksPerServer: _addresses,
    ),
    stop: false,
    shells: {'simple', 'mobile'},
  ),
  // DS3, DP2, DM3: twelve servers answered, one is being checked.
  (
    name: 'mixed',
    run: sampleRun(
      count: 30,
      checked: 12,
      checking: true,
      places: _cities,
      checksPerServer: _addresses,
      failures: {
        3: DiagnosticFailureKind.timedOut,
        8: DiagnosticFailureKind.tlsHandshake,
      },
      passedChecks: {6: 4},
    ),
    stop: false,
    shells: {'simple', 'advanced', 'mobile'},
  ),
  // Stop at the twelfth server: the result holds what was checked.
  (
    name: 'stopped',
    run: sampleRun(
      count: 30,
      checked: 12,
      checking: true,
      places: _cities,
      checksPerServer: _addresses,
      failures: {3: DiagnosticFailureKind.timedOut},
      passedChecks: {6: 4},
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
      for (final scenario in _cases.where(
        (scenario) => scenario.shells.contains(shell.key),
      )) {
        testWidgets(
          'diagnostics run ${scenario.name} ${shell.key} ${variant.key}',
          (tester) async {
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
                fakeDiagnosticsStarter(initial: (_) => scenario.run),
              ],
            );
            unawaited(showDiagnosticsPanel(host.context));
            await pumpFrames(tester);
            await tester.tap(
              find.widgetWithText(GlitchButton, _labels.diagnostics.run),
            );
            await pumpFrames(tester);
            if (scenario.stop) {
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
                'goldens/diagnostics_run_${scenario.name}_${shell.key}_${variant.key}.png',
              ),
            );
          },
        );
      }
    }
  }
}
