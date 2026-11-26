// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/layout/shell_mode.dart';
import 'package:glitch_vpn/core/ui/glitch_container_route.dart';
import 'package:glitch_vpn/data/vpn/diagnostics.dart';
import 'package:glitch_vpn/features/diagnostics/application/report_files.dart';
import 'package:glitch_vpn/features/diagnostics/presentation/diagnostics_panel.dart';
import 'package:glitch_vpn/features/diagnostics/presentation/diagnostics_result.dart';

import '../support/diagnostics_run.dart';
import '../support/panel_host.dart';
import '../support/pump_screen.dart';

// The result step (K28) in its container as the flow draws it: the F12 drawer
// on desktop (DS4, DP3), the F6 sheet on the phone (DM4), and the F13 dialog
// over it (DS5). The step is the panel's own composition: the summary, the list
// head and the checked servers' rows, then the actions.

typedef _Case =
    ({
      String name,
      DiagnosticsProgress run,
      String? supportUrl,
      bool dialog,
      Set<String> shells,
    });

final _cases = <_Case>[
  // Design golden: DS4 goldens/diagnostics_result_failed_simple
  // DS4: Glitch VPN set a support address, two kinds of failure.
  (
    name: 'failed',
    run: sampleRun(
      failures: {
        3: DiagnosticFailureKind.timedOut,
        8: DiagnosticFailureKind.tlsHandshake,
        20: DiagnosticFailureKind.timedOut,
      },
    ),
    supportUrl: 'https://support.example.net',
    dialog: false,
    shells: {'simple', 'mobile'},
  ),
  // Design golden: DP3 goldens/diagnostics_result_answered_advanced
  // Design golden: DM4 goldens/diagnostics_result_answered_mobile
  // DP3 and DM4: no support address.
  (
    name: 'answered',
    run: sampleRun(count: 50),
    supportUrl: null,
    dialog: false,
    shells: {'advanced', 'mobile'},
  ),
  // Design golden: DS5 goldens/diagnostics_result_stopped_simple
  // DS5: stopped at the twelfth server, closing before saving.
  (
    name: 'stopped',
    run: sampleRun(
      checked: 12,
      stopped: true,
      failures: {3: DiagnosticFailureKind.timedOut},
    ),
    supportUrl: 'https://support.example.net',
    dialog: true,
    shells: {'simple', 'mobile'},
  ),
];

GlitchPanelContent _result(BuildContext context, _Case scenario) =>
    diagnosticsResultContent(
      context,
      mode: context.shellMode,
      progress: scenario.run,
      footer: DiagnosticsResultActions(
        report: sampleReport(scenario.run),
        supportUrl: scenario.supportUrl,
        onHandedOver: () {},
      ),
    );

void main() {
  setUpAll(loadAppFonts);

  for (final shell in goldenShells.entries) {
    for (final variant in goldenVariants.entries) {
      for (final scenario in _cases.where(
        (scenario) => scenario.shells.contains(shell.key),
      )) {
        testWidgets(
          'diagnostics result ${scenario.name} ${shell.key} ${variant.key}',
          (tester) async {
            await pumpPanelHost(
              tester,
              mode: shell.value,
              variant: variant.value,
              overrides: [
                reportFilesProvider.overrideWithValue(FakeReportFiles()),
              ],
            );
            await showPanelOverHost(
              tester,
              builder: (panelContext) => _result(panelContext, scenario),
            );
            if (scenario.dialog) {
              confirmDiscardReport(
                tester.element(find.byType(DiagnosticsSummary)),
              );
              await tester.pumpAndSettle();
            }

            await expectLater(
              find.byType(MaterialApp),
              matchesGoldenFile(
                'goldens/diagnostics_result_${scenario.name}_${shell.key}_${variant.key}.png',
              ),
            );
          },
        );
      }
    }
  }
}
