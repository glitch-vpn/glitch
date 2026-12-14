// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/ui/glitch_button.dart';
import 'package:glitch/core/utils/off_ui_thread.dart';
import 'package:glitch/data/vpn/diagnostics.dart';
import 'package:glitch/features/diagnostics/application/report_files.dart';
import 'package:glitch/features/diagnostics/presentation/diagnostics_result.dart';
import 'package:glitch/i18n/translations.g.dart';

import '../../support/diagnostics_run.dart';
import '../../support/pump_screen.dart';

final _t = AppLocale.en.translations;

Future<void> _pumpSummary(WidgetTester tester, DiagnosticsProgress run) =>
    pumpScreen(
      tester,
      Material(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: DiagnosticsSummary(run: run),
        ),
      ),
    );

Future<void> _pumpActions(
  WidgetTester tester, {
  required FakeReportFiles files,
  required VoidCallback onHandedOver,
  String? supportUrl,
  ShellMode mode = ShellMode.mobile,
  Future<void> Function(String url)? openUrl,
}) => pumpScreen(
  tester,
  Material(
    child: DiagnosticsResultActions(
      report: sampleReport(sampleRun(count: 3)),
      onHandedOver: onHandedOver,
      supportUrl: supportUrl,
      openUrl: openUrl ?? (_) async {},
    ),
  ),
  mode: mode,
  overrides: [reportFilesProvider.overrideWithValue(files)],
);

void main() {
  setUpAll(loadAppFonts);

  group('summary', () {
    testWidgets('counts the answering servers of the checked ones', (
      tester,
    ) async {
      await _pumpSummary(
        tester,
        sampleRun(failures: {3: DiagnosticFailureKind.refused}),
      );

      expect(
        find.text(_t.diagnostics.answering(n: 30, answering: 29)),
        findsOne,
      );
      expect(find.textContaining('Stopped at'), findsNothing);
    });

    testWidgets('a run stopped part-way says how far it got', (tester) async {
      await _pumpSummary(tester, sampleRun(checked: 12, stopped: true));

      expect(
        find.text(_t.diagnostics.answering(n: 12, answering: 12)),
        findsOne,
      );
      expect(find.text(_t.diagnostics.stoppedAt(n: 30, checked: 12)), findsOne);
    });

    testWidgets('groups failures by kind with a count each', (tester) async {
      await _pumpSummary(
        tester,
        sampleRun(
          failures: {
            1: DiagnosticFailureKind.timedOut,
            4: DiagnosticFailureKind.tlsHandshake,
            9: DiagnosticFailureKind.timedOut,
          },
        ),
      );

      expect(find.text(_t.addConfig.failure.timeout), findsOne);
      expect(find.text(_t.diagnostics.failure.tlsHandshake), findsOne);
      expect(find.text('2'), findsOne);
      expect(find.text('1'), findsOne);
    });

    testWidgets('an all-answered run lists no failures', (tester) async {
      await _pumpSummary(tester, sampleRun());

      expect(
        find.text(_t.diagnostics.answering(n: 30, answering: 30)),
        findsOne,
      );
      expect(find.byType(Wrap), findsNothing);
    });
  });

  group('actions', () {
    testWidgets('Save hands the report to the files seam', (tester) async {
      final files = FakeReportFiles();
      var handedOver = 0;
      await _pumpActions(
        tester,
        files: files,
        onHandedOver: () => handedOver++,
      );

      await tester.tap(find.text(_t.common.save));
      await tester.pump();

      final report = sampleReport(sampleRun(count: 3));
      expect(files.saved.single.$1, report.fileName);
      expect(files.saved.single.$2, report.bytes);
      expect(handedOver, 1);
    });

    testWidgets('Share hands the report over and reports it', (tester) async {
      final files = FakeReportFiles();
      var handedOver = 0;
      await _pumpActions(
        tester,
        files: files,
        onHandedOver: () => handedOver++,
      );

      await tester.tap(find.text(_t.serverSelection.share));
      await tester.pump();

      expect(
        files.shared.single.$1,
        sampleReport(sampleRun(count: 3)).fileName,
      );
      expect(handedOver, 1);
    });

    testWidgets('a dialog the user closed hands nothing over', (tester) async {
      final files = FakeReportFiles(saves: false, shares: false);
      var handedOver = 0;
      await _pumpActions(
        tester,
        files: files,
        onHandedOver: () => handedOver++,
      );

      await tester.tap(find.text(_t.common.save));
      await tester.pump();
      await tester.tap(find.text(_t.serverSelection.share));
      await tester.pump();

      expect(files.saved, hasLength(1));
      expect(files.shared, hasLength(1));
      expect(handedOver, 0);
    });

    testWidgets('a platform failure of Save shows an error toast', (
      tester,
    ) async {
      final files = FakeReportFiles(
        saveError: PlatformException(code: 'BUSY', message: 'Disk is busy'),
      );
      var handedOver = 0;
      await _pumpActions(
        tester,
        files: files,
        onHandedOver: () => handedOver++,
      );

      await tester.tap(find.text(_t.common.save));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(find.text(_t.diagnostics.saveFailed), findsOne);
      expect(handedOver, 0);
    });

    testWidgets('the support link opens the provider address', (tester) async {
      final opened = <String>[];
      await _pumpActions(
        tester,
        files: FakeReportFiles(),
        onHandedOver: () {},
        supportUrl: 'https://support.example.net/help',
        openUrl: (url) async => opened.add(url),
      );

      await tester.tap(find.text(_t.diagnostics.openProviderSupport));
      await tester.pump();

      expect(opened, ['https://support.example.net/help']);
    });

    testWidgets('no support address draws no link', (tester) async {
      await _pumpActions(tester, files: FakeReportFiles(), onHandedOver: () {});
      expect(find.text(_t.diagnostics.openProviderSupport), findsNothing);

      await _pumpActions(
        tester,
        files: FakeReportFiles(),
        onHandedOver: () {},
        supportUrl: '',
      );
      expect(find.text(_t.diagnostics.openProviderSupport), findsNothing);
    });

    testWidgets('Save and Share encode report bytes off the UI thread once', (
      tester,
    ) async {
      final files = FakeReportFiles();
      var workerCalls = 0;
      await pumpScreen(
        tester,
        Material(
          child: DiagnosticsResultActions(
            report: sampleReport(sampleRun(count: 3)),
            onHandedOver: () {},
            openUrl: (_) async {},
          ),
        ),
        overrides: [
          reportFilesProvider.overrideWithValue(files),
          offUiThreadProvider.overrideWithValue(<T>(
            FutureOr<T> Function() computation,
          ) async {
            workerCalls++;
            return await computation();
          }),
        ],
      );

      await tester.tap(find.text(_t.common.save));
      await tester.pump();
      await tester.tap(find.text(_t.serverSelection.share));
      await tester.pump();

      expect(workerCalls, 1);
      expect(files.saved, hasLength(1));
      expect(files.shared, hasLength(1));
      expect(identical(files.saved.single.$2, files.shared.single.$2), isTrue);
    });

    testWidgets(
      'Save and Share stay disabled while encoding so a second tap is ignored',
      (tester) async {
        final files = FakeReportFiles();
        final gate = Completer<void>();
        await pumpScreen(
          tester,
          Material(
            child: DiagnosticsResultActions(
              report: sampleReport(sampleRun(count: 3)),
              onHandedOver: () {},
              openUrl: (_) async {},
            ),
          ),
          overrides: [
            reportFilesProvider.overrideWithValue(files),
            offUiThreadProvider.overrideWithValue(<T>(
              FutureOr<T> Function() computation,
            ) async {
              await gate.future;
              return await computation();
            }),
          ],
        );

        await tester.tap(find.text(_t.serverSelection.share));
        await tester.pump();

        for (final label in [_t.common.save, _t.serverSelection.share]) {
          final button = tester.widget<GlitchButton>(
            find.widgetWithText(GlitchButton, label),
          );
          expect(button.onPressed, isNull, reason: '$label off while encoding');
        }

        // A second tap before encoding finishes starts no second share.
        await tester.tap(
          find.text(_t.serverSelection.share),
          warnIfMissed: false,
        );
        await tester.pump();

        gate.complete();
        await pumpFrames(tester);

        expect(files.shared, hasLength(1));
        for (final label in [_t.common.save, _t.serverSelection.share]) {
          final button = tester.widget<GlitchButton>(
            find.widgetWithText(GlitchButton, label),
          );
          expect(button.onPressed, isNotNull, reason: '$label back on');
        }
      },
    );
  });

  group('discard dialog', () {
    Future<bool?> openAndChoose(WidgetTester tester, String label) async {
      bool? answer;
      await pumpScreen(
        tester,
        Builder(
          builder:
              (context) => Material(
                child: TextButton(
                  onPressed:
                      () async => answer = await confirmDiscardReport(context),
                  child: const Text('open'),
                ),
              ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      expect(find.text(_t.diagnostics.discard.title), findsOne);
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
      return answer;
    }

    testWidgets('Discard answers true', (tester) async {
      expect(await openAndChoose(tester, _t.diagnostics.discard.verb), isTrue);
    });

    testWidgets('Cancel answers false', (tester) async {
      expect(await openAndChoose(tester, _t.common.cancel), isFalse);
    });
  });
}
