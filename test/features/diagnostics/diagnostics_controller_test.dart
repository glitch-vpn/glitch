// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/l10n/notification_texts.dart';
import 'package:glitch_vpn/data/data_providers.dart' hide preferences;
import 'package:glitch_vpn/data/db/app_database.dart';
import 'package:glitch_vpn/features/diagnostics/application/diagnostics_controller.dart';
import 'package:glitch_vpn/features/diagnostics/application/diagnostics_restore.dart';
import 'package:glitch_vpn/i18n/translations.g.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart' show CoreVersions;

import '../../support/diagnostics_run.dart';
import '../../support/diagnostics_step_host.dart';
import '../../support/fake_diagnostics_run.dart';
import '../../support/fake_vpn_service.dart';
import '../../support/fixtures.dart';
import '../../support/provider_container.dart';

void main() {
  late AppDatabase db;
  late FakeDiagnosticsRun run;
  late int restores;
  late ProviderContainer container;
  late ProviderSubscription<DiagnosticsState> wizard;

  setUp(() => db = AppDatabase.inMemory());
  tearDown(() => db.close());

  /// The container with a fake run behind the starter, and the wizard listened
  /// to the way its panel does, so the auto-disposed controller lives.
  Future<void> open(
    WidgetTester tester, {
    List<String> checkAddresses = const ['https://example.com/ping'],
  }) async {
    restores = 0;
    container = makeContainer(
      db,
      overrides: [
        vpnServiceProvider.overrideWithValue(FakeVpnService()),
        preferencesProvider.overrideWith(
          (ref) => Stream.value(preferences(checkAddresses: checkAddresses)),
        ),
        coreVersionsProvider.overrideWith(
          (ref) async => const CoreVersions(
            core: '1.8.0',
            xrayCore: 'v1.2.3',
            mihomo: 'v4.5.6',
          ),
        ),
        diagnosticsRestoreProvider.overrideWithValue(() async => restores++),
        diagnosticsStarterProvider.overrideWithValue(({
          required vpn,
          required client,
          required provider,
          required checkAddresses,
          required preferences,
          required restore,
          required notification,
        }) {
          run = FakeDiagnosticsRun(client);
          run.emit(sampleRun(count: provider.servers.length, checked: 0));
          return run;
        }),
      ],
    );
    container.listen(preferencesProvider, (_, _) {});
    container.listen(coreVersionsProvider, (_, _) {});
    await tester.pump();
    wizard = container.listen(diagnosticsControllerProvider, (_, _) {});
  }

  DiagnosticsController controller() =>
      container.read(diagnosticsControllerProvider.notifier);
  DiagnosticsState state() => container.read(diagnosticsControllerProvider);

  Future<void> start(WidgetTester tester) async {
    await controller().run(
      groupOf(manualProvider, 3),
      notification: notificationTexts(AppLocale.en.buildSync()),
      providerName: 'Example Provider',
    );
    await tester.pump();
  }

  testWidgets('starts on the steps and runs once a provider is handed over', (
    tester,
  ) async {
    await open(tester);
    expect(state(), isA<DiagnosticsSteps>());

    await start(tester);

    expect(state(), isA<DiagnosticsRunning>());
    expect((state() as DiagnosticsRunning).progress?.servers, hasLength(3));
  });

  testWidgets('the app quitting stops a running run and waits for it', (
    tester,
  ) async {
    await open(tester);
    await start(tester);

    await stopDiagnosticsRun(container);

    expect(run.stops, 1);
  });

  testWidgets('the app quitting with no wizard open builds nothing', (
    tester,
  ) async {
    await open(tester);
    wizard.close();
    await tester.pump(const Duration(milliseconds: 1));

    await stopDiagnosticsRun(container);

    expect(container.exists(diagnosticsControllerProvider), isFalse);
  });

  testWidgets('a run with no check address does not start', (tester) async {
    await open(tester, checkAddresses: const []);
    await start(tester);

    expect(state(), isA<DiagnosticsSteps>());
  });

  testWidgets('a second run request while one is going does nothing', (
    tester,
  ) async {
    await open(tester);
    await start(tester);
    final first = run;

    await start(tester);

    expect(identical(run, first), isTrue);
  });

  testWidgets('the end of a run builds the report once, from the run', (
    tester,
  ) async {
    await open(tester);
    await start(tester);
    run.emit(sampleRun(count: 3, checked: 2));
    await tester.pump();
    expect((state() as DiagnosticsRunning).progress!.finished, 2);

    await run.end();
    await tester.pump();
    await tester.pump();

    final finished = state() as DiagnosticsFinished;
    expect(finished.handedOver, isFalse);
    expect(finished.progress.stopped, isFalse);

    final json =
        jsonDecode(utf8.decode(finished.report.bytes)) as Map<String, Object?>;
    expect(json['app'], '0.0.0-test');
    expect(json['core'], '1.8.0');
    expect(json['engines'], {'xray': 'v1.2.3', 'mihomo': 'v4.5.6'});
    expect(json['os'], isNotEmpty);
    expect(json['provider'], 'Example Provider');
    expect(json['checks'], ['https://example.com:443']);
    expect(json['engineMode'], 'auto');
    expect(json['routingMode'], 'standard');
    expect(DateTime.parse(json['createdAt']! as String).isUtc, isTrue);
    expect(
      identical(
        finished.report,
        container.read(
          diagnosticsControllerProvider.select(
            (s) => (s as DiagnosticsFinished).report,
          ),
        ),
      ),
      isTrue,
    );
  });

  testWidgets('the controller never reconnects: the run does', (tester) async {
    await open(tester);
    await start(tester);
    await run.end();
    await tester.pump();
    await tester.pump();

    expect(restores, 0);
  });

  testWidgets('stop ends the run and the result holds what was collected', (
    tester,
  ) async {
    await open(tester);
    await start(tester);
    run.emit(sampleRun(count: 3, checked: 1));
    await tester.pump();

    await controller().stop();
    await tester.pump();
    await tester.pump();

    final finished = state() as DiagnosticsFinished;
    expect(run.stops, 1);
    expect(finished.progress.stopped, isTrue);
    expect(finished.progress.finished, 1);
  });

  testWidgets('a hand-over is remembered', (tester) async {
    await open(tester);
    await start(tester);
    await run.end();
    await tester.pump();
    await tester.pump();

    controller().markHandedOver();

    expect((state() as DiagnosticsFinished).handedOver, isTrue);
  });

  testWidgets('disposing the wizard stops a running run', (tester) async {
    await open(tester);
    await start(tester);

    wizard.close();
    await tester.pump(const Duration(milliseconds: 10));
    await tester.idle();

    expect(run.stops, 1);
  });

  testWidgets('hiding the app stops a running run', (tester) async {
    await open(tester);
    await start(tester);

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    await tester.pump();
    await tester.pump();

    expect(run.stops, 1);
    expect(state(), isA<DiagnosticsFinished>());
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
  });
}
