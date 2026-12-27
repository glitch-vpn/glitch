// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/ui/glitch_button.dart';
import 'package:glitch/core/ui/glitch_container_route.dart';
import 'package:glitch/core/ui/glitch_toast.dart';
import 'package:glitch/data/data_providers.dart' hide preferences;
import 'package:glitch/data/db/app_database.dart';
import 'package:glitch/data/net/check_addresses.dart';
import 'package:glitch/data/vpn/windows_kill_switch.dart';
import 'package:glitch/features/diagnostics/application/report_files.dart';
import 'package:glitch/features/diagnostics/presentation/diagnostics_panel.dart';
import 'package:glitch/i18n/translations.g.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart' show CoreVersions;

import '../../support/diagnostics_run.dart';
import '../../support/diagnostics_step_host.dart';
import '../../support/fake_diagnostics_run.dart';
import '../../support/fake_vpn_service.dart';
import '../../support/panel_host.dart';
import '../../support/pump_screen.dart';

final _labels = AppLocale.en.buildSync();

// Every way out of the wizard (×, Esc, the scrim, a swipe, back) reaches the
// panel through `Navigator.maybePop`, so the paths are driven through it.

void main() {
  setUpAll(loadAppFonts);

  late AppDatabase db;
  setUp(() => db = AppDatabase.inMemory());
  tearDown(() => db.close());

  for (final mode in [ShellMode.mobile, ShellMode.desktopSimple]) {
    group('$mode', () {
      late FakeDiagnosticsRun run;
      late FakeReportFiles files;
      late BuildContext host;
      var starts = 0;

      Future<void> open(
        WidgetTester tester, {
        bool killSwitchOn = false,
      }) async {
        files = FakeReportFiles();
        starts = 0;
        final pumped = await pumpPanelHost(
          tester,
          mode: mode,
          overrides: [
            ...diagnosticsOverrides(
              settings: FakeCheckSettings(defaultCheckAddresses, db),
              groups: threeProviders(),
            ),
            vpnServiceProvider.overrideWithValue(FakeVpnService()),
            coreVersionsProvider.overrideWith(
              (ref) async => const CoreVersions(core: '1.8.0'),
            ),
            reportFilesProvider.overrideWithValue(files),
            if (killSwitchOn)
              windowsKillSwitchProvider.overrideWithValue(
                const WindowsKillSwitchState(on: true, reported: true),
              ),
            fakeDiagnosticsStarter(
              initial:
                  (servers) => sampleRun(count: servers.length, checked: 0),
              onStarted: (started) {
                starts++;
                run = started;
              },
            ),
          ],
        );
        host = pumped.context;
        unawaited(showDiagnosticsPanel(host));
        await pumpFrames(tester);
      }

      Future<void> startRun(WidgetTester tester) async {
        await tester.tap(
          find.widgetWithText(GlitchButton, _labels.diagnostics.run),
        );
        await pumpFrames(tester);
      }

      Future<void> pop(WidgetTester tester) async {
        unawaited(
          tester.state<NavigatorState>(find.byType(Navigator).first).maybePop(),
        );
        await pumpFrames(tester);
      }

      final title = find.text(_labels.diagnostics.title);

      if (mode == ShellMode.desktopSimple) {
        testWidgets(
          'a held kill switch warns without starting diagnostics',
          (tester) async {
            await open(tester, killSwitchOn: true);
            await startRun(tester);
            expect(starts, 0);
            expect(
              find.text(_labels.settings.killSwitch.connectFirst),
              findsOneWidget,
            );
            final toast = tester.widget<GlitchToast>(find.byType(GlitchToast));
            expect(toast.type, GlitchToastType.warning);
            expect(toast.actionLabel, isNull);
          },
          variant: const TargetPlatformVariant({TargetPlatform.windows}),
        );
      }

      testWidgets('a pop during the run stops it and shows the result', (
        tester,
      ) async {
        await open(tester);
        await startRun(tester);
        expect(
          find.widgetWithText(GlitchButton, _labels.diagnostics.stop),
          findsOneWidget,
        );

        await pop(tester);
        await pumpFrames(tester);

        expect(run.stops, 1);
        expect(title, findsOneWidget, reason: 'the panel stays open');
        expect(
          find.widgetWithText(GlitchButton, _labels.common.save),
          findsOneWidget,
        );
      });

      testWidgets('the Stop button ends the run the same way', (tester) async {
        await open(tester);
        await startRun(tester);

        await tester.tap(
          find.widgetWithText(GlitchButton, _labels.diagnostics.stop),
        );
        await pumpFrames(tester);
        await pumpFrames(tester);

        expect(run.stops, 1);
        expect(
          find.widgetWithText(GlitchButton, _labels.common.save),
          findsOneWidget,
        );
      });

      testWidgets('a pop on an unsaved result asks; Cancel stays, Discard '
          'closes', (tester) async {
        await open(tester);
        await startRun(tester);
        await pop(tester);
        await pumpFrames(tester);

        await pop(tester);
        expect(find.text(_labels.diagnostics.discard.title), findsOneWidget);

        await tester.tap(find.text(_labels.common.cancel));
        await pumpFrames(tester);
        expect(find.text(_labels.diagnostics.discard.title), findsNothing);
        expect(title, findsOneWidget);

        await pop(tester);
        await tester.tap(find.text(_labels.diagnostics.discard.verb));
        await pumpFrames(tester);
        await pumpFrames(tester);

        expect(title, findsNothing);
      });

      testWidgets('a replacement opens only after Discard on the report', (
        tester,
      ) async {
        await open(tester);
        await startRun(tester);
        await pop(tester);
        await pumpFrames(tester);

        for (final answer in [
          _labels.common.cancel,
          _labels.diagnostics.discard.verb,
        ]) {
          await showPanelOverHost(
            tester,
            builder:
                (_) => GlitchPanelContent(
                  title: _labels.addConfig.title,
                  body: const SizedBox.shrink(),
                ),
            settle: false,
          );
          await pumpFrames(tester);
          expect(find.text(_labels.diagnostics.discard.title), findsOneWidget);
          expect(find.text(_labels.addConfig.title), findsNothing);
          await tester.tap(find.text(answer));
          await pumpFrames(tester);
          if (answer == _labels.common.cancel) {
            expect(title, findsOneWidget);
            expect(find.text(_labels.addConfig.title), findsNothing);
          }
        }
        expect(title, findsNothing);
        expect(find.text(_labels.addConfig.title), findsOneWidget);
      });

      Future<void> escape(WidgetTester tester) async {
        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await pumpFrames(tester);
      }

      testWidgets('Esc after Run stops the run', (tester) async {
        await open(tester);
        await startRun(tester);

        await escape(tester);
        await pumpFrames(tester);

        expect(run.stops, 1);
      });

      testWidgets('Esc on an unsaved result asks to discard', (tester) async {
        await open(tester);
        await startRun(tester);
        await escape(tester);
        await pumpFrames(tester);

        await escape(tester);

        expect(find.text(_labels.diagnostics.discard.title), findsOneWidget);
      });

      testWidgets('after a hand-over a pop closes without asking', (
        tester,
      ) async {
        await open(tester);
        await startRun(tester);
        await pop(tester);
        await pumpFrames(tester);

        await tester.tap(
          find.widgetWithText(GlitchButton, _labels.common.save),
        );
        await pumpFrames(tester);
        expect(files.saved, hasLength(1));

        await pop(tester);
        await pumpFrames(tester);

        expect(find.text(_labels.diagnostics.discard.title), findsNothing);
        expect(title, findsNothing);
      });

      testWidgets('a pop before the run closes the wizard', (tester) async {
        await open(tester);
        expect(title, findsOneWidget);

        await pop(tester);
        await pumpFrames(tester);

        expect(title, findsNothing);
      });
    });
  }
}
