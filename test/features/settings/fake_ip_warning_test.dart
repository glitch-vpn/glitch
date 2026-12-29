// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/data/data_providers.dart' show appDatabaseProvider;
import 'package:glitch/data/db/app_database.dart' show AppDatabase;
import 'package:glitch/data/db/tables.dart';
import 'package:glitch/data/repositories/route_target.dart';
import 'package:glitch/data/repositories/server_selection.dart';
import 'package:glitch/features/settings/application/routing_notifier.dart';
import 'package:glitch/i18n/translations.g.dart';

import '../../support/advanced_routing_host.dart';
import '../../support/home_harness.dart' show inMemoryStore;
import '../../support/pump_screen.dart';

void main() {
  setUpAll(loadAppFonts);

  final labels = AppLocale.en.translations.settings.routing.fakeIp;
  final warning = labels.dnsLeak;
  late AppDatabase store;
  setUp(() => store = inMemoryStore());

  Future<void> showRouting(
    WidgetTester tester,
    RoutingState state, {
    ShellMode mode = ShellMode.mobile,
    bool fakeIp = false,
    CatchAll catchAll = CatchAll.directAll,
    ServerSelection? selection = const SelectedServer(101),
  }) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await pumpScreen(
      tester,
      framed(advancedRoutingPage()),
      mode: mode,
      overrides: [
        appDatabaseProvider.overrideWithValue(store),
        ...advancedRoutingOverrides(
          repository: RecordingRuleRepository(store),
          state: state,
          selection: selection,
          catchAll: catchAll,
          fakeIp: fakeIp,
        ),
      ],
      // Routing loads on live tickers and has indefinite animations.
      settle: false,
      tickersEnabled: true,
    );
    await pumpFrames(tester);
  }

  // A golden cannot tell whether the checkbox reads both lines aloud.
  testWidgets('a chosen app adds the DNS warning to the FakeIp hint', (
    tester,
  ) async {
    final state = RoutingState(
      groups: [
        routingGroup(
          id: 1,
          position: 0,
          isDefault: true,
          rules: [
            ruleView(1, RuleKind.app, 'org.example.chat', RuleOutcome.proxy),
          ],
        ),
      ],
    );
    await showRouting(tester, state, selection: null);
    expect(find.text(labels.description), findsOneWidget);
    expect(find.text(warning), findsOneWidget);
    final checkbox = find.bySemanticsLabel(labels.title);
    expect(tester.getSemantics(checkbox).hint, contains(labels.description));
    expect(tester.getSemantics(checkbox).hint, contains(warning));

    await showRouting(tester, state, fakeIp: true);
    expect(find.text(warning), findsNothing);
    expect(tester.getSemantics(checkbox).hint, labels.description);
    await showRouting(tester, state, catchAll: CatchAll.proxyAll);
    expect(find.text(warning), findsNothing);
    expect(tester.getSemantics(checkbox).hint, labels.description);
  });

  testWidgets(
    'only app rules in force that use the VPN warn',
    (tester) async {
      final state = RoutingState(
        groups: [
          routingGroup(
            id: 1,
            position: 0,
            isDefault: true,
            rules: [
              ruleView(1, RuleKind.process, 'mail.exe', RuleOutcome.direct),
              ruleView(2, RuleKind.process, 'ads.exe', RuleOutcome.reject),
              ruleView(5, RuleKind.process, 'lost.exe', RuleOutcome.route),
              ruleView(7, RuleKind.domain, 'video.example', RuleOutcome.proxy),
            ],
          ),
          routingGroup(
            id: 2,
            position: 1,
            label: 'Work',
            rules: [
              ruleView(
                3,
                RuleKind.process,
                'mail.exe',
                RuleOutcome.proxy,
                groupId: 2,
              ),
            ],
          ),
          routingGroup(
            id: 3,
            position: 2,
            label: 'Example VPN',
            providerId: 42,
            rules: [
              ruleView(
                4,
                RuleKind.process,
                'chat.exe',
                RuleOutcome.proxy,
                groupId: 3,
              ),
            ],
          ),
          routingGroup(
            id: 4,
            position: 3,
            enabled: false,
            label: 'Games',
            rules: [
              ruleView(
                6,
                RuleKind.process,
                'game.exe',
                RuleOutcome.proxy,
                groupId: 4,
              ),
            ],
          ),
        ],
      );
      await showRouting(tester, state, mode: ShellMode.desktopAdvanced);
      expect(find.text(warning), findsOneWidget);
      await showRouting(tester, state, selection: const SelectedServer(103));
      expect(find.text(warning), findsNothing);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.windows),
  );

  testWidgets('site rules alone do not show the DNS warning', (tester) async {
    await showRouting(tester, routeRoutingState(), mode: ShellMode.tablet);
    expect(find.text(warning), findsNothing);
    expect(
      tester.getSemantics(find.bySemanticsLabel(labels.title)).hint,
      labels.description,
    );
  });

  testWidgets(
    'an app routed to a named server also warns',
    (tester) async {
      final state = RoutingState(
        groups: [
          routingGroup(
            id: 1,
            position: 0,
            isDefault: true,
            rules: [
              ruleView(
                1,
                RuleKind.process,
                'chat.exe',
                RuleOutcome.route,
                target: const RouteTarget.server(
                  serverId: 101,
                  name: 'Amsterdam',
                ),
              ),
            ],
          ),
        ],
      );
      await showRouting(tester, state, mode: ShellMode.tablet);
      expect(find.text(warning), findsOneWidget);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.windows),
  );
}
