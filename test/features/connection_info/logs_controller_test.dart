// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';
import 'dart:isolate';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/time/clock.dart';
import 'package:glitch/data/data_providers.dart';
import 'package:glitch/data/db/app_database.dart';
import 'package:glitch/data/db/tables.dart';
import 'package:glitch/data/vpn/record_redaction.dart';
import 'package:glitch/data/vpn/session_records.dart';
import 'package:glitch/features/connection_info/application/logs_controller.dart';
import 'package:glitch_vpn_core/vpn_logs_channel.dart';

import '../../support/fake_vpn_service.dart';
import '../../support/provider_container.dart';
import '../../support/settle_recorded_frame.dart';

VpnLog _line(String message, {String component = 'proxy'}) => VpnLog(
  at: DateTime.utc(2026, 11, 11, 12, 47, 4),
  level: VpnLogLevel.info,
  component: component,
  message: message,
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late FakeVpnService service;
  late AppDatabase db;
  late ProviderContainer container;

  ProviderContainer build({DateTime Function()? clock}) {
    final container = makeContainer(
      db,
      overrides: [
        vpnServiceProvider.overrideWithValue(service),
        if (clock != null) clockProvider.overrideWithValue(clock),
      ],
    );
    // The controller is autoDispose: something listens, as the view does.
    container.listen(logsControllerProvider, (_, _) {});
    return container;
  }

  LogsState state() => container.read(logsControllerProvider);
  LogsController controller() =>
      container.read(logsControllerProvider.notifier);

  setUp(() {
    service = FakeVpnService();
    db = AppDatabase.inMemory();
    addTearDown(db.close);
  });

  test('a diagnostics line stays out of Logs when the level is Off', () async {
    container = build();
    await settleRecordedFrame();
    await service.withDiagnosticLogging(() async {
      service.emitLog(_line('gathered'));
      await settleRecordedFrame();
      expect(state().visible, isEmpty);
    });

    await controller().setLevel(LogLevelChoice.debug);
    container.invalidate(logsControllerProvider);
    expect(state().visible, isEmpty);
  });

  test(
    'a line posted before the level is restored stays out of Logs',
    () async {
      service = FakeVpnService(drainsCoreEvents: true);
      container = build();
      await settleRecordedFrame();
      final port = ReceivePort();
      addTearDown(port.close);
      port.listen((_) => service.emitLog(_line('queued')));
      service.verbosityHooks.add((level) {
        if (level == LogLevelChoice.off) port.sendPort.send(null);
      });

      await service.withDiagnosticLogging(() async {});
      await settleRecordedFrame();

      expect(state().visible, isEmpty);
      expect(service.recentSessionLogs, isEmpty);
    },
  );

  test(
    'diagnostics follows the selected Logs level without changing it',
    () async {
      container = build();
      final capturing = Completer<void>();
      final finish = Completer<void>();
      final run = service.withDiagnosticLogging(() async {
        capturing.complete();
        await finish.future;
      });

      await capturing.future;
      try {
        await controller().setLevel(LogLevelChoice.info);
        expect(service.logLevelsSet, [LogLevelChoice.debug]);
        service.emitLog(_line('kept'));
        service.emitLog(
          VpnLog(
            at: DateTime.utc(2026, 11, 11, 12, 47, 4),
            level: VpnLogLevel.debug,
            component: 'proxy',
            message: 'hidden',
          ),
        );
        await settleRecordedFrame();
        expect([for (final line in state().visible) line.message], ['kept']);
      } finally {
        finish.complete();
        await run;
      }
      expect(service.logLevelsSet, [LogLevelChoice.debug, LogLevelChoice.info]);
      container.invalidate(logsControllerProvider);
      expect(state().level, LogLevelChoice.info);
      expect([for (final line in state().visible) line.message], ['kept']);
    },
  );

  test('starts from the lines the plugin holds and takes new ones', () async {
    service.loggedLines.add(_line('first'));
    container = build();

    service.emitLog(_line('second'));
    await settleRecordedFrame();

    expect(
      [for (final line in state().visible) line.message],
      ['first', 'second'],
    );
  });

  test('pause holds the list and resume brings back what came', () async {
    container = build();
    service.emitLog(_line('before'));
    await settleRecordedFrame();

    controller().togglePause();
    service.emitLog(_line('during'));
    await settleRecordedFrame();
    expect([for (final line in state().visible) line.message], ['before']);
    expect(state().paused, isTrue);

    controller().togglePause();
    expect(
      [for (final line in state().visible) line.message],
      ['before', 'during'],
    );
  });

  test('clear empties the list and the next line starts it again', () async {
    container = build();
    service.emitLog(_line('old'));
    await settleRecordedFrame();

    controller().clear();
    expect(state().visible, isEmpty);

    service.emitLog(_line('new'));
    await settleRecordedFrame();
    expect([for (final line in state().visible) line.message], ['new']);
  });

  test(
    'lines Clear emptied stay gone when the screen is opened again',
    () async {
      container = build();
      service.emitLog(_line('old'));
      await settleRecordedFrame();
      controller().clear();

      // Leaving the screen disposes the controller; opening it listens anew.
      container.invalidate(logsControllerProvider);
      expect(state().visible, isEmpty);

      service.emitLog(_line('new'));
      await settleRecordedFrame();
      container.invalidate(logsControllerProvider);
      expect([for (final line in state().visible) line.message], ['new']);

      final text = controller().textToShare(hideAppNames: true);
      expect(text, contains('new'));
      expect(text, isNot(contains('old')));
    },
  );

  test('the search narrows by component and by message', () async {
    container = build();
    service.emitLog(_line('dial timeout', component: 'mihomo'));
    service.emitLog(_line('padding', component: 'Xray/Inbound'));
    await settleRecordedFrame();

    controller().setQuery('XRAY');
    expect([for (final line in state().visible) line.message], ['padding']);

    controller().setQuery('timeout');
    expect(
      [for (final line in state().visible) line.message],
      ['dial timeout'],
    );
  });

  test('the list keeps the newest 500 lines', () async {
    container = build();
    for (var index = 0; index < LogsController.capacity + 3; index++) {
      service.emitLog(_line('line $index'));
    }
    await settleRecordedFrame();

    expect(state().visible, hasLength(LogsController.capacity));
    expect(state().visible.last.message, 'line ${LogsController.capacity + 2}');
  });

  test('the level goes to the service', () async {
    container = build();
    expect(state().level, LogLevelChoice.off);

    await controller().setLevel(LogLevelChoice.debug);

    expect(state().level, LogLevelChoice.debug);
    expect(service.logLevelsSet, [LogLevelChoice.debug]);
  });

  test("the share text is the redactor's, never a raw line", () async {
    service.rememberStored(
      providers: const [],
      subscriptionHosts: {'sub.provider.example'},
    );
    final raw = _line('fetch https://sub.provider.example/list failed');
    service.loggedLines.add(raw);
    container = build();

    final text = controller().textToShare(hideAppNames: true);

    final expected = shareText([service.recordRedactor.log(raw)]);
    expect(text, expected);
    expect(text, isNot(contains('sub.provider.example')));
  });

  test('a share snapshot redacts after Logs is closed', () async {
    service.rememberStored(
      providers: const [],
      subscriptionHosts: {'sub.provider.example'},
    );
    final raw = _line('fetch https://sub.provider.example/list failed');
    service.loggedLines.add(raw);
    final local = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        vpnServiceProvider.overrideWithValue(service),
      ],
    );
    local.listen(logsControllerProvider, (_, _) {});
    final snapshot =
        local.read(logsControllerProvider.notifier).shareSnapshot();
    final expected = shareText([service.recordRedactor.log(raw)]);

    local.dispose();

    expect(await snapshot(hideAppNames: true), expected);
    expect(
      await snapshot(hideAppNames: true),
      isNot(contains('sub.provider.example')),
    );
  });

  test('a core line that arrives later stays later', () async {
    final moment = DateTime.utc(2026, 12, 8, 21, 36);
    service.loggedLines.add(
      VpnLog(
        at: moment.add(const Duration(seconds: 5)),
        level: VpnLogLevel.info,
        component: 'proxy',
        message: 'arrived first',
      ),
    );
    service.loggedLines.add(
      VpnLog(
        at: moment,
        level: VpnLogLevel.info,
        component: 'proxy',
        message: 'arrived second',
      ),
    );
    container = build();

    expect(
      [for (final line in state().visible) line.message],
      ['arrived first', 'arrived second'],
    );
  });

  test('a start at a core line\'s moment follows that line', () async {
    final moment = DateTime.utc(2026, 12, 8, 21, 36);
    service.loggedLines.add(
      VpnLog(
        at: moment,
        level: VpnLogLevel.info,
        component: 'proxy',
        message: 'same moment',
      ),
    );
    service.loggedLines.add(
      VpnLog(
        at: moment.add(const Duration(seconds: 2)),
        level: VpnLogLevel.info,
        component: 'proxy',
        message: 'after',
      ),
    );
    container = build(clock: () => moment);
    await container
        .read(automaticStartRepositoryProvider)
        .recordConnected(AutomaticStartTrigger.boot);
    await settleRecordedFrame();

    expect(
      [for (final line in state().visible) line.message],
      ['same moment', 'connected by itself: boot', 'after'],
    );
  });

  test('an automatic start shows at Off, merged by time', () async {
    final moment = DateTime.utc(2026, 12, 8, 21, 36);
    service.loggedLines.add(
      VpnLog(
        at: moment.add(const Duration(seconds: 2)),
        level: VpnLogLevel.error,
        component: 'proxy',
        message: 'core line',
      ),
    );
    container = build(clock: () => moment);
    await container
        .read(automaticStartRepositoryProvider)
        .recordConnected(AutomaticStartTrigger.boot);
    await settleRecordedFrame();

    expect(state().level, LogLevelChoice.off);
    expect(
      [for (final line in state().visible) line.message],
      ['connected by itself: boot', 'core line'],
    );
    expect(state().visible.first.level, VpnLogLevel.info);
    expect(
      state().visible.first.component,
      LogsController.automaticStartComponent,
    );
  });

  test('a record at or before Clear stays hidden', () async {
    var moment = DateTime.utc(2026, 12, 8, 21, 36);
    service.loggedLines.add(
      VpnLog(
        at: moment,
        level: VpnLogLevel.info,
        component: 'proxy',
        message: 'before',
      ),
    );
    container = build(clock: () => moment);
    moment = moment.add(const Duration(seconds: 1));
    await container
        .read(automaticStartRepositoryProvider)
        .recordConnected(AutomaticStartTrigger.alwaysOn);
    await settleRecordedFrame();

    controller().clear();
    container.invalidate(logsControllerProvider);
    await settleRecordedFrame();
    expect(state().visible, isEmpty);

    moment = moment.add(const Duration(seconds: 1));
    await container
        .read(automaticStartRepositoryProvider)
        .recordDeclined(AutomaticStartTrigger.serviceRestart, 'no server');
    await settleRecordedFrame();
    expect(
      [for (final line in state().visible) line.message],
      ['did not connect by itself (service restart): no server'],
    );
  });

  test('Clear hides a start older than the newest line it removed', () async {
    final moment = DateTime.utc(2026, 12, 8, 21, 36);
    service.loggedLines.add(
      VpnLog(
        at: moment.add(const Duration(seconds: 10)),
        level: VpnLogLevel.info,
        component: 'proxy',
        message: 'arrived first',
      ),
    );
    service.loggedLines.add(
      VpnLog(
        at: moment.add(const Duration(seconds: 5)),
        level: VpnLogLevel.info,
        component: 'proxy',
        message: 'arrived second',
      ),
    );
    container = build(clock: () => moment.add(const Duration(seconds: 7)));
    await container
        .read(automaticStartRepositoryProvider)
        .recordConnected(AutomaticStartTrigger.boot);
    await settleRecordedFrame();

    expect(
      [for (final line in state().visible) line.message],
      ['connected by itself: boot', 'arrived first', 'arrived second'],
    );

    controller().clear();

    expect(state().visible, isEmpty);
  });

  test('Share carries an automatic start through the redactor', () async {
    final moment = DateTime.utc(2026, 12, 8, 21, 36);
    container = build(clock: () => moment);
    await container
        .read(automaticStartRepositoryProvider)
        .recordConnected(AutomaticStartTrigger.connectOnLaunch);
    await settleRecordedFrame();

    final line = state().visible.single;
    final text = controller().textToShare(hideAppNames: true);

    expect(
      text,
      shareText([service.recordRedactor.log(line, hideAppNames: true)]),
    );
    expect(text, contains('connected by itself: connect on launch'));
  });
}
