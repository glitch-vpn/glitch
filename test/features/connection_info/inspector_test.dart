// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/data/vpn/record_redaction.dart';
import 'package:glitch/data/vpn/session_records.dart';
import 'package:glitch/features/connection_info/application/inspector_controller.dart'
    hide inspectorRuleGroups;
import 'package:glitch/features/connection_info/application/inspector_recording.dart';
import 'package:glitch/features/connection_info/presentation/inspector_view.dart';
import 'package:glitch/data/data_providers.dart';
import 'package:glitch/data/db/app_database.dart';
import 'package:glitch/data/db/tables.dart';
import 'package:glitch/data/repositories/active_connection.dart';
import 'package:glitch/data/repositories/config_repository.dart';
import 'package:glitch/data/repositories/route_target.dart';
import 'package:glitch/data/repositories/rule_repository.dart';
import 'package:glitch/data/repositories/settings_repository.dart';
import 'package:glitch/data/sources/rule_content.dart';
import 'package:glitch/data/vpn/route_targets.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart' show VpnEngine;
import 'package:glitch_vpn_core/vpn_conn_channel.dart';

import '../../support/fake_vpn_service.dart';
import '../../support/fixtures.dart';
import '../../support/inspector_host.dart';
import '../../support/inspector_tab.dart';
import '../../support/link_verdicts.dart';
import '../../support/pump_screen.dart';
import '../../support/results.dart';
import '../../support/settle_recorded_frame.dart';

Future<void> _flush() => settleRecordedFrame();

void main() {
  setUpAll(loadAppFonts);

  group('the controller', () {
    late FakeVpnService vpn;
    late ProviderContainer container;
    late ProviderSubscription<InspectorState> listening;

    setUp(() async {
      vpn = FakeVpnService();
      container = ProviderContainer(
        overrides: [vpnServiceProvider.overrideWithValue(vpn)],
      );
      addTearDown(container.dispose);
      listening = container.listen(inspectorControllerProvider, (_, _) {});
      await container.read(inspectorRecordingProvider.notifier).start();
    });

    InspectorState state() => container.read(inspectorControllerProvider);

    Future<void> emitAll([Iterable<VpnConnEvent>? events]) async {
      await _flush();
      for (final event in events ?? connectionSamples) {
        vpn.emitConnection(event);
      }
      await _flush();
    }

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

    test('clear empties the list, and what arrives after it is kept', () async {
      await _flush();
      vpn.emitConnection(connectionSamples[0]);
      await _flush();
      container.read(inspectorRecordingProvider.notifier).clear();
      vpn.emitConnection(connectionSamples[1]);
      await _flush();

      expect(state().records, hasLength(1));
      expect(state().count, 1);
      expect(state().phase, RecordingPhase.recording);
    });

    test('the routes outlive the screen being left', () async {
      await emitAll(connectionSamples.take(2));
      listening.close();
      await _flush();
      listening = container.listen(inspectorControllerProvider, (_, _) {});

      expect(state().records, hasLength(2));
      expect(vpn.inspectorSwitches, [true]);
    });

    test('search keeps the hosts that contain it', () async {
      await emitAll(connectionSamples.take(4));
      container.read(inspectorControllerProvider.notifier).search('TELE');

      expect(state().visible.map((record) => record.event.host), [
        'api.telegram.org',
      ]);
    });

    test(
      'each tab keeps only its outcome, named targets under proxy',
      () async {
        await emitAll();
        final controller = container.read(inspectorControllerProvider.notifier);
        List<String> hosts() =>
            state().visible.map((record) => record.event.host).toList();

        expect(hosts(), hasLength(connectionSamples.length));

        controller.setFilter(InspectorFilter.direct);
        expect(hosts(), ['192.168.1.1']);

        controller.setFilter(InspectorFilter.reject);
        expect(hosts(), ['2a00:1450:4001:82a::200e']);

        controller.setFilter(InspectorFilter.proxy);
        expect(hosts(), [
          'api.telegram.org',
          'netflix.com',
          'www.twitch.tv',
          'bank.example.com',
          'mail.example.org',
          'old.example.org',
          'youtube.com',
        ]);

        controller.setFilter(InspectorFilter.all);
        expect(hosts(), hasLength(connectionSamples.length));
      },
    );

    test('a tab and the search apply together', () async {
      await emitAll();
      final controller = container.read(inspectorControllerProvider.notifier);

      controller
        ..setFilter(InspectorFilter.proxy)
        ..search('example.org');
      expect(state().visible.map((record) => record.event.host), [
        'mail.example.org',
        'old.example.org',
      ]);

      controller.setFilter(InspectorFilter.direct);
      expect(state().visible, isEmpty);
    });

    test('Share hands over only what the tab and the search show', () async {
      await emitAll();
      final controller =
          container.read(inspectorControllerProvider.notifier)
            ..setFilter(InspectorFilter.proxy)
            ..search('example.org');

      final expected = routesShareText([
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
          .setFilter(InspectorFilter.reject);
      listening.close();
      await _flush();
      listening = container.listen(inspectorControllerProvider, (_, _) {});

      expect(state().filter, InspectorFilter.all);
    });

    test(
      'Share hands over the redactor\'s text and never the source',
      () async {
        await emitAll(connectionSamples.take(4));

        final shown = state().visible.map((record) => record.event);
        final expected = routesShareText([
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

    test('a share snapshot redacts after the inspector is closed', () async {
      final local = ProviderContainer(
        overrides: [vpnServiceProvider.overrideWithValue(vpn)],
      );
      local.listen(inspectorControllerProvider, (_, _) {});
      await local.read(inspectorRecordingProvider.notifier).start();
      await _flush();
      for (final event in connectionSamples.take(4)) {
        vpn.emitConnection(event);
      }
      await _flush();
      final shown = local.read(inspectorControllerProvider).visible;
      final snapshot =
          local.read(inspectorControllerProvider.notifier).shareSnapshot();
      final expected = routesShareText([
        for (final record in shown) vpn.recordRedactor.connection(record.event),
      ]);

      local.dispose();

      expect(await snapshot(hideAppNames: true), expected);
      for (final record in shown) {
        expect(
          await snapshot(hideAppNames: true),
          isNot(contains(record.event.src)),
        );
      }
    });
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
                visible ? const InspectorTab() : const SizedBox.shrink(),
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
      await ProviderScope.containerOf(
        tester.element(find.byType(InspectorView)),
      ).read(inspectorRecordingProvider.notifier).start();
      expect(find.text('Nothing recorded'), findsOneWidget);
      expect(find.text('No routes'), findsNothing);

      vpn.emitConnection(connectionSamples[0]);
      await pumpFrames(tester);
      expect(find.text('Nothing recorded'), findsNothing);
      expect(find.text('No routes'), findsNothing);

      await tester.tap(find.text('reject'));
      await pumpFrames(tester);
      expect(find.text('No routes'), findsOneWidget);
      expect(find.text('HOST'), findsOneWidget);

      await tester.tap(find.text('proxy'));
      await pumpFrames(tester);
      expect(find.text('No routes'), findsNothing);
      expect(find.text('api.telegram.org:443'), findsOneWidget);
    });

    testWidgets('leaving the screen leaves a recording running', (
      tester,
    ) async {
      await pumpHost(tester);
      await pumpFrames(tester);
      final container = ProviderScope.containerOf(
        tester.element(find.byType(InspectorView)),
      );
      await container.read(inspectorRecordingProvider.notifier).start();
      expect(vpn.inspectorSwitches, [true]);

      // A tab change and a switch to the simple shell both take the view away.
      shown.value = false;
      await pumpFrames(tester);

      expect(vpn.inspectorSwitches, [true]);
      expect(
        container.read(inspectorRecordingProvider).phase,
        RecordingPhase.recording,
      );
    });
  });

  test('a named target is the stored row with that id', () {
    final targets = InspectorTargets(
      providers: inspectorProviders,
      ruleGroups: inspectorRuleGroups,
    );

    expect(
      targets.of('s5'),
      RouteTarget.server(serverId: 5, name: 'Amsterdam 1'),
    );
    expect(targets.of('s99'), RouteTarget.server(serverId: null, name: 's99'));
    expect(targets.of('g3')?.providerId, 3);
    expect(targets.of('g3')?.name, 'g3');
    expect(targets.of('c9'), isNotNull);
    expect(targets.of('c1'), isNull);
    expect(targets.of('x'), isNull);
  });

  test('a session found running names a chain several rules share', () async {
    final db = AppDatabase.inMemory();
    addTearDown(db.close);
    final configs = ConfigRepository(
      db,
      ActiveConnection(FakeVpnService(), SettingsRepository(db)),
    );
    final providerId = await db
        .into(db.providers)
        .insert(
          ProvidersCompanion.insert(
            name: 'Example VPN',
            kind: ProviderKind.subscription,
          ),
        );
    valueOf(
      await configs.refreshServers(providerId, [
        for (final name in ['amsterdam', 'helsinki'])
          parsedServer(xrayCarriedLink('vless', name)),
      ], isConnected: (_) => false),
    );
    valueOf(
      await RuleRepository(db).replaceProviderGroup(
        providerId,
        RuleGroupContent(
          rules: [
            for (final domain in ['a.example', 'b.example'])
              RuleSpec(
                kind: RuleKind.domain,
                value: domain,
                outcome: RuleOutcome.route,
                routeNames: const ['amsterdam', 'helsinki'],
              ),
          ],
        ),
      ),
    );

    final providers = await configs.loadProviders();
    final settled = resolveRoutes(
      groups: await RuleRepository(db).loadGroups(),
      providers: providers,
      engine: VpnEngine.xray,
      verdicts: stubLinkVerdicts([
        for (final provider in providers)
          for (final server in provider.servers) server.rawLink,
      ]),
    );
    // The app started again reads the rules anew.
    final targets = InspectorTargets(
      providers: await configs.loadProviders(),
      ruleGroups: await RuleRepository(db).loadGroups(),
    );

    expect(settled.targets.chains, hasLength(1));
    expect(settled.targetOfRule, hasLength(2));
    for (final id in settled.targetOfRule.values) {
      final outcome = routeOutcomeOf(
        connectionEvent(
          millisecond: 1,
          host: 'd.example',
          outbound: 'rc-$id',
          rule: 'Domain d.example',
        ),
        poolNames: const {},
      );
      expect(
        targets.of((outcome as NamedTargetOutcome).coreId),
        RouteTarget.namedChain(
          providerId: providerId,
          names: const ['amsterdam', 'helsinki'],
        ),
      );
    }
  });
}
