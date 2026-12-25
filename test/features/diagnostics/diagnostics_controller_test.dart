// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/result.dart';
import 'package:glitch/data/data_providers.dart' hide preferences;
import 'package:glitch/data/db/app_database.dart';
import 'package:glitch/data/live_session.dart';
import 'package:glitch/data/repositories/repository_failure.dart';
import 'package:glitch/data/repositories/stored_configs.dart'
    show StoredLinkCache;
import 'package:glitch/data/vpn/windows_kill_switch.dart';
import 'package:glitch/features/diagnostics/application/diagnostics_controller.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart' show CoreVersions;
import 'package:glitch_vpn_core/vpn_stats_channel.dart';

import '../../support/diagnostics_run.dart';
import '../../support/diagnostics_step_host.dart';
import '../../support/fake_diagnostics_run.dart';
import '../../support/fake_vpn_service.dart';
import '../../support/fake_windows_kill_switch.dart';
import '../../support/fixtures.dart';
import '../../support/kill_switch_hold.dart';
import '../../support/provider_container.dart';
import '../../support/results.dart';

void main() {
  late AppDatabase db;
  late FakeDiagnosticsRun run;
  var started = 0;
  late ProviderContainer container;
  late ProviderSubscription<DiagnosticsState> wizard;

  setUp(() {
    db = AppDatabase.inMemory();
    started = 0;
  });
  tearDown(() => db.close());

  /// The container with a fake run behind the starter, and the wizard listened
  /// to the way its panel does, so the auto-disposed controller lives.
  Future<void> open(
    WidgetTester tester, {
    List<String> checkAddresses = const ['https://example.com/ping'],
    List<Override> extra = const [],
  }) async {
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
        storedLinkCacheProvider.overrideWithValue(StoredLinkCache()),
        fakeDiagnosticsStarter(
          initial: (servers) => sampleRun(count: servers.length, checked: 0),
          onStarted: (startedRun) {
            run = startedRun;
            started++;
          },
        ),
        ...extra,
      ],
    );
    container.listen(preferencesProvider, (_, _) {});
    container.listen(coreVersionsProvider, (_, _) {});
    container.listen(windowsKillSwitchHoldsProvider, (_, _) {});
    await tester.pump();
    wizard = container.listen(diagnosticsControllerProvider, (_, _) {});
  }

  DiagnosticsController controller() =>
      container.read(diagnosticsControllerProvider.notifier);
  DiagnosticsState state() => container.read(diagnosticsControllerProvider);

  Future<void> start(WidgetTester tester) async {
    await controller().run(
      groupOf(manualProvider, 3),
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

  testWidgets('a provider of thousands has a run of fifty, all of them told', (
    tester,
  ) async {
    await open(tester);
    await controller().run(
      diagnosticsSampleProviders().last,
      providerName: 'Open Nodes',
    );
    await tester.pump();

    expect((state() as DiagnosticsRunning).serversToCheck, 50);

    run.emit(sampleRun(count: 50, checked: 50));
    await run.end();
    await tester.pump();
    await tester.pump();

    final json =
        jsonDecode(utf8.decode((state() as DiagnosticsFinished).report.bytes))
            as Map<String, Object?>;
    expect(json['serversTotal'], 4200);
    expect(json['serversChecked'], 50);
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

  testWidgets('a VPN that goes under the kill switch stops a running run', (
    tester,
  ) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.windows;
    try {
      final hold = KillSwitchHold(phase: ConnectionPhase.connected);
      await open(tester, extra: hold.stateOverrides);
      await start(tester);
      expect(run.stops, 0);

      hold.phase = ConnectionPhase.disconnected;
      await tester.pump(const Duration(milliseconds: 10));
      await tester.idle();

      expect(run.stops, 1);
    } finally {
      debugDefaultTargetPlatformOverride = null;
    }
  });

  testWidgets('a link lost under the kill switch stops a running run', (
    tester,
  ) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.windows;
    try {
      final hold = KillSwitchHold(phase: ConnectionPhase.connected);
      await open(tester, extra: hold.stateOverrides);
      await start(tester);

      (container.read(vpnServiceProvider) as FakeVpnService).emitStats(
        VpnStats.now(0, 0, 0, linkUp: false),
      );
      await tester.pump(const Duration(milliseconds: 10));
      await tester.idle();

      expect(run.stops, 1);
    } finally {
      debugDefaultTargetPlatformOverride = null;
    }
  });

  for (final phase in [
    ConnectionPhase.connecting,
    ConnectionPhase.switching,
    ConnectionPhase.disconnecting,
    ConnectionPhase.connected,
  ]) {
    testWidgets(
      'no run starts under the kill switch while '
      '${phase == ConnectionPhase.connected ? 'the link is lost' : phase.name}',
      (tester) async {
        debugDefaultTargetPlatformOverride = TargetPlatform.windows;
        try {
          final hold = KillSwitchHold(phase: phase);
          await open(tester, extra: hold.stateOverrides);
          // The core's first answer clears the figures.
          await tester.pump();
          (container.read(vpnServiceProvider) as FakeVpnService).emitStats(
            VpnStats.now(0, 0, 0, linkUp: false),
          );
          await tester.pump(const Duration(milliseconds: 10));

          final outcome = await controller().run(
            groupOf(manualProvider, 3),
            providerName: 'Example Provider',
          );

          expect(failureOf(outcome), isA<KillSwitchHolding>());
          expect(started, 0);
        } finally {
          debugDefaultTargetPlatformOverride = null;
        }
      },
    );
  }

  for (final on in [true, false]) {
    testWidgets('a run waits to know the kill switch, then '
        '${on ? 'is refused' : 'starts'}', (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.windows;
      try {
        final killSwitch = FakeWindowsKillSwitch(
          const WindowsKillSwitchState(),
        );
        await open(
          tester,
          extra: [windowsKillSwitchProvider.overrideWith(() => killSwitch)],
        );
        final outcome = controller().run(
          groupOf(manualProvider, 3),
          providerName: 'Example Provider',
        );
        await tester.pump();
        expect(started, 0);

        killSwitch.report(WindowsKillSwitchState(on: on, reported: true));
        await tester.pump();

        expect(await outcome, on ? isA<Err>() : isA<Ok>());
        expect(started, on ? 0 : 1);
        await tester.pump(const Duration(milliseconds: 10));
      } finally {
        debugDefaultTargetPlatformOverride = null;
      }
    });
  }

  testWidgets('a held kill switch returns the hold and starts nothing', (
    tester,
  ) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.windows;
    try {
      await open(
        tester,
        extra: [
          windowsKillSwitchProvider.overrideWithValue(
            const WindowsKillSwitchState(on: true, reported: true),
          ),
        ],
      );
      await tester.pump();
      await tester.idle();

      final outcome = await controller().run(
        groupOf(manualProvider, 3),
        providerName: 'Example Provider',
      );

      expect(failureOf(outcome), isA<KillSwitchHolding>());
      expect(started, 0);
    } finally {
      debugDefaultTargetPlatformOverride = null;
    }
  });
}
