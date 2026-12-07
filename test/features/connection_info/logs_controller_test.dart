// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/data/data_providers.dart';
import 'package:glitch_vpn/data/vpn/record_redaction.dart';
import 'package:glitch_vpn/data/vpn/session_records.dart';
import 'package:glitch_vpn/features/connection_info/application/logs_controller.dart';
import 'package:glitch_vpn_core/vpn_logs_channel.dart';

import '../../support/fake_vpn_service.dart';

VpnLog _line(String message, {String component = 'proxy'}) => VpnLog(
  at: DateTime.utc(2026, 11, 11, 12, 47, 4),
  level: VpnLogLevel.info,
  component: component,
  message: message,
);

void main() {
  late FakeVpnService service;
  late ProviderContainer container;

  ProviderContainer build() {
    final container = ProviderContainer(
      overrides: [vpnServiceProvider.overrideWithValue(service)],
    );
    addTearDown(container.dispose);
    // The controller is autoDispose: something listens, as the view does.
    container.listen(logsControllerProvider, (_, _) {});
    return container;
  }

  LogsState state() => container.read(logsControllerProvider);
  LogsController controller() =>
      container.read(logsControllerProvider.notifier);

  setUp(() {
    service = FakeVpnService();
  });

  test('starts from the lines the plugin holds and takes new ones', () async {
    service.loggedLines.add(_line('first'));
    container = build();

    service.emitLog(_line('second'));
    await Future<void>.delayed(Duration.zero);

    expect(
      [for (final line in state().visible) line.message],
      ['first', 'second'],
    );
  });

  test('pause holds the list and resume brings back what came', () async {
    container = build();
    service.emitLog(_line('before'));
    await Future<void>.delayed(Duration.zero);

    controller().togglePause();
    service.emitLog(_line('during'));
    await Future<void>.delayed(Duration.zero);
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
    await Future<void>.delayed(Duration.zero);

    controller().clear();
    expect(state().visible, isEmpty);

    service.emitLog(_line('new'));
    await Future<void>.delayed(Duration.zero);
    expect([for (final line in state().visible) line.message], ['new']);
  });

  test(
    'lines Clear emptied stay gone when the screen is opened again',
    () async {
      container = build();
      service.emitLog(_line('old'));
      await Future<void>.delayed(Duration.zero);
      controller().clear();

      // Leaving the screen disposes the controller; opening it listens anew.
      container.invalidate(logsControllerProvider);
      expect(state().visible, isEmpty);

      service.emitLog(_line('new'));
      await Future<void>.delayed(Duration.zero);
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
    await Future<void>.delayed(Duration.zero);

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
    await Future<void>.delayed(Duration.zero);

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
      overrides: [vpnServiceProvider.overrideWithValue(service)],
    );
    local.listen(logsControllerProvider, (_, _) {});
    final snapshot =
        local.read(logsControllerProvider.notifier).shareSnapshot();
    final expected = shareText([service.recordRedactor.log(raw)]);

    local.dispose();

    expect(snapshot(hideAppNames: true), expected);
    expect(
      snapshot(hideAppNames: true),
      isNot(contains('sub.provider.example')),
    );
  });
}
