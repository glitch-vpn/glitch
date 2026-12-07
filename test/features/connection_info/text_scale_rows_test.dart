// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/layout/shell_mode.dart';
import 'package:glitch_vpn/core/ui/glitch_surface.dart';
import 'package:glitch_vpn/features/connection_info/presentation/inspector_rows.dart';
import 'package:glitch_vpn/features/connection_info/presentation/inspector_view.dart';
import 'package:glitch_vpn/features/connection_info/presentation/logs_view.dart';

import '../../support/connection_info_fixtures.dart';
import '../../support/fake_vpn_service.dart';
import '../../support/inspector_host.dart';
import '../../support/overflow_collector.dart';
import '../../support/pump_screen.dart';

void main() {
  setUpAll(loadAppFonts);

  const scales = [1.0, 1.15, 1.3, 1.6, 2.0];
  const ratios = [1.0, 2.625, 3.0];
  const shells = [
    ShellMode.mobile,
    ShellMode.desktopSimple,
    ShellMode.desktopAdvanced,
  ];

  for (final ratio in ratios) {
    for (final scale in scales) {
      for (final mode in shells) {
        testWidgets(
          'logs do not overflow at text ×$scale on ${mode.name} at $ratio px',
          (tester) async {
            final vpn = FakeVpnService()..loggedLines.addAll(sampleLogs);
            final collector = OverflowCollector();
            await collector.collecting(() async {
              await _pump(tester, const LogsView(), mode, scale, vpn, ratio);
            });

            expect(collector.overflows, isEmpty);
            _expectRowHeight(
              tester,
              sampleLogs.first.message,
              designHeight:
                  mode.isDesktopScope ? LogRow.height : PhoneLogRow.height,
              scale: scale,
            );
          },
        );

        testWidgets(
          'the inspector does not overflow at text ×$scale on ${mode.name} at $ratio px',
          (tester) async {
            final vpn = FakeVpnService();
            final collector = OverflowCollector();
            await collector.collecting(() async {
              await _pump(
                tester,
                mode.isDesktopScope
                    ? InspectorView(
                      compact: mode == ShellMode.desktopSimple,
                      onSelect: (_) {},
                    )
                    : TouchInspectorBody(onSelect: (_) {}),
                mode,
                scale,
                vpn,
                ratio,
              );
              await startInspectorRecording(tester);
              for (final event in connectionSamples) {
                vpn.emitConnection(event);
              }
              await pumpFrames(tester);
            });

            expect(collector.overflows, isEmpty);
            _expectRowHeight(
              tester,
              'api.telegram.org:443',
              designHeight:
                  mode.isDesktopScope
                      ? InspectorRow.height
                      : TouchInspectorRow.height,
              scale: scale,
            );
          },
        );
      }
    }
  }
}

Future<void> _pump(
  WidgetTester tester,
  Widget child,
  ShellMode mode,
  double scale,
  FakeVpnService vpn,
  double devicePixelRatio,
) async {
  reduceMotion(tester);
  tester.platformDispatcher.textScaleFactorTestValue = scale;
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  await pumpScreen(
    tester,
    child,
    mode: mode,
    overrides: inspectorOverrides(vpn),
    settle: false,
    tickersEnabled: true,
  );
  if (devicePixelRatio != 1) {
    final logical = tester.view.physicalSize / tester.view.devicePixelRatio;
    tester.view
      ..devicePixelRatio = devicePixelRatio
      ..physicalSize = logical * devicePixelRatio;
  }
  await pumpFrames(tester);
}

void _expectRowHeight(
  WidgetTester tester,
  String text, {
  required double designHeight,
  required double scale,
}) {
  final row = find.ancestor(
    of: find.text(text),
    matching: find.byType(GlitchSurface),
  );
  expect(row, findsWidgets);
  final height = tester.getSize(row.first).height;
  if (scale == 1) {
    expect(height, designHeight);
  } else {
    expect(height, greaterThan(designHeight));
  }
}
