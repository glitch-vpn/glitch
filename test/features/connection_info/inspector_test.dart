// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/layout/shell_mode.dart';
import 'package:glitch_vpn/data/vpn/record_redaction.dart';
import 'package:glitch_vpn/data/vpn/session_records.dart';
import 'package:glitch_vpn/features/connection_info/application/inspector_controller.dart';
import 'package:glitch_vpn/features/connection_info/presentation/inspector_view.dart';
import 'package:glitch_vpn/data/data_providers.dart';

import '../../support/fake_vpn_service.dart';
import '../../support/inspector_host.dart';
import '../../support/pump_screen.dart';

Future<void> _flush() => Future<void>.delayed(Duration.zero);

void main() {
  setUpAll(loadAppFonts);

  group('the controller', () {
    late FakeVpnService vpn;
    late ProviderContainer container;
    late ProviderSubscription<InspectorState> listening;

    setUp(() {
      vpn = FakeVpnService();
      container = ProviderContainer(
        overrides: [vpnServiceProvider.overrideWithValue(vpn)],
      );
      addTearDown(container.dispose);
      listening = container.listen(inspectorControllerProvider, (_, _) {});
    });

    InspectorState state() => container.read(inspectorControllerProvider);

    test(
      'switches the core on once it has loaded, and off when closed',
      () async {
        await _flush();
        expect(vpn.inspectorSwitches, [true]);

        listening.close();
        await _flush();
        expect(vpn.inspectorSwitches, [true, false]);
      },
    );

    test('reads each outcome of an event as the app names it', () async {
      await _flush();
      vpn.emitConnection(connectionSamples[0]);
      vpn.emitConnection(connectionSamples[1]);
      vpn.emitConnection(connectionSamples[2]);
      vpn.emitConnection(connectionSamples[3]);
      await _flush();

      expect(state().records.map((record) => record.outcome), [
        isA<ProxyOutcome>(),
        isA<BlockOutcome>(),
        isA<NamedTargetOutcome>(),
        isA<DirectOutcome>(),
      ]);
    });

    test(
      'pause holds the list, and resume shows what came meanwhile',
      () async {
        await _flush();
        vpn.emitConnection(connectionSamples[0]);
        await _flush();
        container.read(inspectorControllerProvider.notifier).togglePause();
        vpn.emitConnection(connectionSamples[1]);
        await _flush();

        expect(state().paused, isTrue);
        expect(state().records, hasLength(1));

        container.read(inspectorControllerProvider.notifier).togglePause();
        expect(state().paused, isFalse);
        expect(state().records, hasLength(2));
      },
    );

    test('clear empties the list and what was held', () async {
      await _flush();
      vpn.emitConnection(connectionSamples[0]);
      await _flush();
      final controller = container.read(inspectorControllerProvider.notifier);
      controller.clear();
      vpn.emitConnection(connectionSamples[1]);
      await _flush();

      expect(state().records, hasLength(1));
    });

    test('search keeps the hosts that contain it', () async {
      await _flush();
      for (final event in connectionSamples.take(4)) {
        vpn.emitConnection(event);
      }
      await _flush();
      container.read(inspectorControllerProvider.notifier).search('TELE');

      expect(state().visible.map((record) => record.event.host), [
        'api.telegram.org',
      ]);
    });

    test(
      'each tab keeps only its outcome, named targets under proxy',
      () async {
        await _flush();
        for (final event in connectionSamples) {
          vpn.emitConnection(event);
        }
        await _flush();
        final controller = container.read(inspectorControllerProvider.notifier);
        List<String> hosts() =>
            state().visible.map((record) => record.event.host).toList();

        expect(hosts(), hasLength(connectionSamples.length));

        controller.filter(InspectorFilter.direct);
        expect(hosts(), ['192.168.1.1']);

        controller.filter(InspectorFilter.reject);
        expect(hosts(), ['2a00:1450:4001:82a::200e']);

        controller.filter(InspectorFilter.proxy);
        expect(hosts(), [
          'api.telegram.org',
          'netflix.com',
          'www.twitch.tv',
          'bank.example.com',
          'mail.example.org',
          'old.example.org',
          'youtube.com',
        ]);

        controller.filter(InspectorFilter.all);
        expect(hosts(), hasLength(connectionSamples.length));
      },
    );

    test('a tab and the search apply together', () async {
      await _flush();
      for (final event in connectionSamples) {
        vpn.emitConnection(event);
      }
      await _flush();
      final controller = container.read(inspectorControllerProvider.notifier);

      controller
        ..filter(InspectorFilter.proxy)
        ..search('example.org');
      expect(state().visible.map((record) => record.event.host), [
        'mail.example.org',
        'old.example.org',
      ]);

      controller.filter(InspectorFilter.direct);
      expect(state().visible, isEmpty);
    });

    test('Share hands over only what the tab and the search show', () async {
      await _flush();
      for (final event in connectionSamples) {
        vpn.emitConnection(event);
      }
      await _flush();
      final controller =
          container.read(inspectorControllerProvider.notifier)
            ..filter(InspectorFilter.proxy)
            ..search('example.org');

      final expected = connectionsShareText([
        for (final record in state().visible)
          vpn.recordRedactor.connection(record.event),
      ]);
      final text = controller.textToShare(hideAppNames: true);

      expect(text, expected);
      expect(text, contains('mail.example.org'));
      expect(text, isNot(contains('netflix.com')));
      expect(text, isNot(contains('192.168.1.1')));
    });

    test('the tab is back at All when the screen is opened again', () async {
      container
          .read(inspectorControllerProvider.notifier)
          .filter(InspectorFilter.reject);
      listening.close();
      await _flush();
      listening = container.listen(inspectorControllerProvider, (_, _) {});

      expect(state().filter, InspectorFilter.all);
    });

    test('keeps the newest connections up to its capacity', () async {
      await _flush();
      for (var index = 0; index < inspectorCapacity + 5; index++) {
        vpn.emitConnection(
          connectionEvent(millisecond: 0, host: 'host-$index.example'),
        );
      }
      await _flush();

      expect(state().records, hasLength(inspectorCapacity));
      expect(state().records.first.event.host, 'host-5.example');
    });

    test(
      'Share hands over the redactor\'s text and never the source',
      () async {
        await _flush();
        for (final event in connectionSamples.take(4)) {
          vpn.emitConnection(event);
        }
        await _flush();

        final shown = state().visible.map((record) => record.event);
        final expected = connectionsShareText([
          for (final event in shown) vpn.recordRedactor.connection(event),
        ]);
        final text = container
            .read(inspectorControllerProvider.notifier)
            .textToShare(hideAppNames: true);

        expect(text, expected);
        for (final event in shown) {
          expect(text, isNot(contains(event.src)));
        }
      },
    );
  });

  group('the screen', () {
    late FakeVpnService vpn;
    late ValueNotifier<bool> shown;

    setUp(() {
      vpn = FakeVpnService();
      shown = ValueNotifier(true);
    });

    Future<void> pumpHost(WidgetTester tester) => pumpScreen(
      tester,
      ValueListenableBuilder<bool>(
        valueListenable: shown,
        builder:
            (context, visible, _) =>
                visible
                    ? InspectorView(onSelect: (_) {})
                    : const SizedBox.shrink(),
      ),
      mode: ShellMode.desktopAdvanced,
      overrides: inspectorOverrides(vpn),
      settle: false,
      tickersEnabled: true,
    );

    testWidgets('a tab with nothing under it keeps the head and says so', (
      tester,
    ) async {
      await pumpHost(tester);
      await pumpFrames(tester);
      expect(find.text('No connections'), findsOneWidget);

      vpn.emitConnection(connectionSamples[0]);
      await pumpFrames(tester);
      expect(find.text('No connections'), findsNothing);

      await tester.tap(find.text('reject'));
      await pumpFrames(tester);
      expect(find.text('No connections'), findsOneWidget);
      expect(find.text('HOST'), findsOneWidget);

      await tester.tap(find.text('proxy'));
      await pumpFrames(tester);
      expect(find.text('No connections'), findsNothing);
      expect(find.text('api.telegram.org:443'), findsOneWidget);
    });

    testWidgets('is on while the tab is shown and off once it is left', (
      tester,
    ) async {
      await pumpHost(tester);
      await pumpFrames(tester);
      expect(vpn.inspectorSwitches, [true]);

      // A tab change and a switch to the simple shell both take the view away.
      shown.value = false;
      await pumpFrames(tester);
      expect(vpn.inspectorSwitches, [true, false]);
    });

    testWidgets('is off when the pushed screen is popped', (tester) async {
      await pumpScreen(
        tester,
        Builder(
          builder:
              (context) => TextButton(
                onPressed:
                    () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder:
                            (context) => PhoneInspectorScreen(
                              onBack: Navigator.of(context).pop,
                              onSelect: (_) {},
                            ),
                      ),
                    ),
                child: const Text('open'),
              ),
        ),
        overrides: inspectorOverrides(vpn),
        settle: false,
        tickersEnabled: true,
      );
      await tester.tap(find.text('open'));
      await pumpFrames(tester);
      expect(vpn.inspectorSwitches, [true]);

      Navigator.of(tester.element(find.byType(PhoneInspectorScreen))).pop();
      // The route leaves the tree when its exit transition ends.
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      await pumpFrames(tester);
      expect(vpn.inspectorSwitches, [true, false]);
    });

    testWidgets('is off while the app is in the background', (tester) async {
      await pumpHost(tester);
      await pumpFrames(tester);

      for (final step in [
        AppLifecycleState.inactive,
        AppLifecycleState.hidden,
        AppLifecycleState.paused,
      ]) {
        tester.binding.handleAppLifecycleStateChanged(step);
      }
      await pumpFrames(tester);
      expect(vpn.inspectorSwitches, [true, false]);

      for (final step in [
        AppLifecycleState.hidden,
        AppLifecycleState.inactive,
        AppLifecycleState.resumed,
      ]) {
        tester.binding.handleAppLifecycleStateChanged(step);
      }
      await pumpFrames(tester);
      expect(vpn.inspectorSwitches, [true, false, true]);
    });
  });
}
