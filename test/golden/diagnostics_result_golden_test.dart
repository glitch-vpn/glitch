// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/theme/glitch_tokens.dart';
import 'package:glitch_vpn/core/ui/glitch_container_route.dart';
import 'package:glitch_vpn/core/ui/glitch_step_bars.dart';
import 'package:glitch_vpn/data/vpn/diagnostics.dart';
import 'package:glitch_vpn/features/diagnostics/application/report_files.dart';
import 'package:glitch_vpn/features/diagnostics/presentation/diagnostics_result.dart';
import 'package:glitch_vpn/i18n/translations.g.dart';

import '../support/diagnostics_run.dart';
import '../support/panel_host.dart';
import '../support/pump_screen.dart';

// The result step (K28) in its container as the flow draws it: the F12 drawer
// on desktop (DS4, DP3), the F6 sheet on the phone (DM4), and the F13 dialog
// over it (DS5). The run's rows (K27) belong to the run step's widgets and are
// not drawn here.

typedef _Case =
    ({
      String name,
      DiagnosticsProgress run,
      String? supportUrl,
      bool dialog,
      Set<String> shells,
    });

final _cases = <_Case>[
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
  // DP3 and DM4: no support address.
  (
    name: 'answered',
    run: sampleRun(count: 50),
    supportUrl: null,
    dialog: false,
    shells: {'advanced', 'mobile'},
  ),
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

GlitchPanelContent _result(BuildContext context, _Case c) {
  final t = context.t;
  return GlitchPanelContent(
    title: t.diagnostics.title,
    body: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: context.tokens.metrics.spacingSm,
      children: [
        GlitchStepBars(
          step: 3,
          steps: 3,
          semanticLabel: t.settings.routing.wizard.step(step: 3, steps: 3),
        ),
        DiagnosticsSummary(run: c.run),
      ],
    ),
    footer: DiagnosticsResultActions(
      report: sampleReport(c.run),
      supportUrl: c.supportUrl,
      onHandedOver: () {},
    ),
  );
}

void main() {
  setUpAll(loadAppFonts);

  for (final shell in goldenShells.entries) {
    for (final variant in goldenVariants.entries) {
      for (final c in _cases.where((c) => c.shells.contains(shell.key))) {
        testWidgets('diagnostics result ${c.name} ${shell.key} ${variant.key}', (
          tester,
        ) async {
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
            builder: (panelContext) => _result(panelContext, c),
          );
          if (c.dialog) {
            confirmDiscardReport(
              tester.element(find.byType(DiagnosticsSummary)),
            );
            await tester.pumpAndSettle();
          }

          await expectLater(
            find.byType(MaterialApp),
            matchesGoldenFile(
              'goldens/diagnostics_result_${c.name}_${shell.key}_${variant.key}.png',
            ),
          );
        });
      }
    }
  }
}
