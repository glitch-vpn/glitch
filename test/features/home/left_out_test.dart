// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/theme/glitch_tokens.dart';
import 'package:glitch/core/ui/country_flag.dart';
import 'package:glitch/core/ui/badges/protocol_line.dart';
import 'package:glitch/core/ui/glitch_lazy_sliver.dart';
import 'package:glitch/data/repositories/config_repository.dart';
import 'package:glitch/data/repositories/server_group.dart';
import 'package:glitch/data/repositories/server_selection.dart';
import 'package:glitch/data/vpn/engine_support.dart';
import 'package:glitch/data/vpn/link_verdicts.dart';
import 'package:glitch/features/home/application/auto_left_out.dart';
import 'package:glitch/features/home/presentation/country_server_list.dart';
import 'package:glitch/features/home/presentation/left_out_line.dart';
import 'package:glitch/features/home/presentation/provider_list_area.dart';
import 'package:glitch/features/home/presentation/server_selection_panel.dart';
import 'package:glitch/core/layout/tv_layout.dart';
import 'package:glitch/features/home/presentation/tv/tv_focus_hub.dart';
import 'package:glitch/features/home/presentation/tv/tv_server_list.dart'
    show TvAutoRow;
import 'package:glitch_vpn_core/glitch_vpn_core.dart' show VpnEngine;
import 'package:glitch/features/home/application/home_notifier.dart';
import 'package:glitch/i18n/translations.g.dart';

import '../../support/advanced_home_harness.dart';
import '../../support/fake_vpn_service.dart';
import '../../support/fixtures.dart';
import '../../support/home_harness.dart';
import '../../support/lazy_list_rows.dart';
import '../../support/link_verdicts.dart';
import '../../support/play_home_harness.dart';
import '../../support/pump_screen.dart';
import '../../support/tv_harness.dart'
    show downTo, focusedSpot, pressKeys, pumpHomeOver, settleTv;

final _labels = AppLocale.en.translations;

List<ProviderWithServers> _pool({int hysteriaServers = 2}) => [
  ProviderWithServers(
    provider: manualProvider,
    servers: [savedServer(1, 'Alpha', providerId: 1)],
  ),
  ProviderWithServers(
    provider: subscriptionProvider(2, 'Remote'),
    servers: [
      savedServer(2, 'Beta', providerId: 2),
      for (var index = 0; index < hysteriaServers; index++)
        hysteriaServer(
          3 + index,
          'Hy${index + 1}',
          providerId: 2,
          ping: 900 - index * 100,
        ),
    ],
  ),
];

/// Favourites pooling two providers, with [hysteriaCount] of their servers
/// left out of Auto by an engine that carries only the xray links.
List<ProviderWithServers> _starredWithLeftOut(
  int hysteriaCount, {
  int regularCount = 0,
}) => [
  ProviderWithServers(
    provider: manualProvider,
    servers: [savedServer(1, 'Alpha', providerId: 1, favourite: true)],
  ),
  ProviderWithServers(
    provider: subscriptionProvider(2, 'Remote'),
    servers: [
      savedServer(2, 'Beta', providerId: 2, favourite: true),
      for (var index = 0; index < regularCount; index++)
        savedServer(1000 + index, 'Reg$index', providerId: 2, favourite: true),
      for (var index = 0; index < hysteriaCount; index++)
        hysteriaServer(
          10 + index,
          'Hy$index',
          providerId: 2,
        ).copyWith(favourite: true),
    ],
  ),
];

ScrollPosition _listPosition(WidgetTester tester) =>
    tester
        .state<ScrollableState>(
          find.descendant(
            of: find.byType(CountryServerList),
            matching: find.byType(Scrollable),
          ),
        )
        .position;

LinkVerdicts _verdictsFor(List<ProviderWithServers> groups) =>
    stubLinkVerdicts([
      for (final group in groups)
        for (final server in group.servers) server.rawLink,
    ]);

Future<void> _pumpPicker(
  WidgetTester tester,
  List<ProviderWithServers> groups, {
  Set<VpnEngine> engines = const {VpnEngine.xray},
  ServerSelection selection = const SelectedAllProviders(),
  FakeVpnService? vpn,
}) => pumpHome(
  tester,
  root: CustomScrollView(
    slivers: [
      ProviderChoiceBody(
        now: DateTime(2026, 8, 26),
        onOpen: (_) {},
        onDetails: (_) {},
        onShare: (_) {},
        onSendToTv: (_) {},
        onPicked: () {},
      ),
    ],
  ),
  overrides: [
    ...homeOverrides(
      vpn: vpn ?? FakeVpnService(engines: engines),
      groups: groups,
    ),
    homeControllerProvider.overrideWith(
      () => SelectedHomeController(selection),
    ),
  ],
);

void main() {
  setUpAll(loadAppFonts);

  group('the servers Auto would leave out', () {
    test('are the links the only available engine cannot carry, by ping', () {
      final groups = _pool();
      final left = serversLeftOutOfAuto(
        groups,
        available: {VpnEngine.xray},
        mode: EngineMode.auto,
        verdicts: _verdictsFor(groups),
      );

      expect(left.map((server) => server.name), ['Hy2', 'Hy1']);
    });

    test('are none when an engine carries the whole pool', () {
      final groups = _pool();
      expect(
        serversLeftOutOfAuto(
          groups,
          available: {VpnEngine.xray, VpnEngine.mihomo},
          mode: EngineMode.auto,
          verdicts: _verdictsFor(groups),
        ),
        isEmpty,
      );
    });

    test('follow the pinned engine', () {
      final groups = _pool();
      final left = serversLeftOutOfAuto(
        groups,
        available: {VpnEngine.xray, VpnEngine.mihomo},
        mode: EngineMode.xray,
        verdicts: _verdictsFor(groups),
      );

      expect(left.map((server) => server.name), ['Hy2', 'Hy1']);
    });

    test('are none before the core has answered', () {
      expect(
        serversLeftOutOfAuto(
          _pool(),
          available: {VpnEngine.xray},
          mode: EngineMode.auto,
          verdicts: LinkVerdicts.empty,
        ),
        isEmpty,
      );
    });

    test('are none for a pool with nothing stored', () {
      expect(
        serversLeftOutOfAuto(
          const [],
          available: {VpnEngine.xray},
          mode: EngineMode.auto,
          verdicts: LinkVerdicts.empty,
        ),
        isEmpty,
      );
    });
  });

  group('the line under the Auto row', () {
    testWidgets('counts the servers left out and names none until opened', (
      tester,
    ) async {
      await _pumpPicker(tester, _pool());

      expect(
        find.text(_labels.serverSelection.auto.leftOut(n: 2)),
        findsOneWidget,
      );
      expect(find.text('Hy1'), findsNothing);

      await tester.tap(find.text(_labels.serverSelection.auto.leftOut(n: 2)));
      await pumpFrames(tester);

      expect(find.text('Hy1'), findsOneWidget);
      expect(find.text('Hy2'), findsOneWidget);
      expect(find.text('hysteria2'), findsNWidgets(2));

      await tester.tap(find.text(_labels.serverSelection.auto.leftOut(n: 2)));
      await pumpFrames(tester);

      expect(find.text('Hy1'), findsNothing);
    });

    testWidgets('reads singular for one server', (tester) async {
      await _pumpPicker(tester, _pool(hysteriaServers: 1));

      expect(
        find.text(_labels.serverSelection.auto.leftOut(n: 1)),
        findsOneWidget,
      );
    });

    testWidgets('is absent when every link is carried', (tester) async {
      await _pumpPicker(tester, _pool(), engines: {VpnEngine.mihomo});

      expect(find.textContaining('left out'), findsNothing);
    });

    testWidgets('stays absent until the core answers', (tester) async {
      final vpn = FakeVpnService(engines: const {VpnEngine.xray})
        ..linkCheckGate = Completer<void>();
      await _pumpPicker(tester, _pool(), vpn: vpn);

      expect(find.byType(LeftOutLine), findsNothing);

      vpn.linkCheckGate!.complete();
      await pumpFrames(tester);

      expect(
        find.text(_labels.serverSelection.auto.leftOut(n: 2)),
        findsOneWidget,
      );
    });

    testWidgets('is absent when another choice is selected', (tester) async {
      await _pumpPicker(
        tester,
        _pool(),
        selection: SelectedBalancer.ofProvider(2),
      );

      expect(find.byType(LeftOutLine), findsNothing);
    });

    testWidgets('stands under the Auto row of the advanced table', (
      tester,
    ) async {
      final db = inMemoryStore();
      await pumpAdvancedHome(
        tester,
        db: db,
        groups: _pool(),
        extra: [
          homeControllerProvider.overrideWith(
            () => SelectedHomeController(const SelectedAllProviders()),
          ),
        ],
      );

      expect(
        find.text(_labels.serverSelection.auto.leftOut(n: 2)),
        findsOneWidget,
      );
      // The group's own line for Hy1 is there either way.
      expect(find.text('Hy1'), findsOneWidget);

      await tester.tap(find.text(_labels.serverSelection.auto.leftOut(n: 2)));
      await pumpFrames(tester);

      expect(find.text('Hy1'), findsNWidgets(2));
    });

    testWidgets(
      'an opened left-out section stays open after its row leaves the cache',
      (tester) async {
        final groups = [
          ProviderWithServers(
            provider: manualProvider,
            servers: [
              for (var index = 0; index < 100; index++)
                savedServer(100 + index, 'fill$index', providerId: 1),
            ],
          ),
          ProviderWithServers(
            provider: subscriptionProvider(2, 'Remote'),
            servers: [
              hysteriaServer(1, 'Hy1', providerId: 2),
              hysteriaServer(2, 'Hy2', providerId: 2),
            ],
          ),
        ];
        final label = _labels.serverSelection.auto.leftOut(n: 2);
        await pumpAdvancedHome(
          tester,
          db: inMemoryStore(),
          groups: groups,
          extra: [
            homeControllerProvider.overrideWith(
              () => SelectedHomeController(const SelectedAllProviders()),
            ),
          ],
        );

        await tester.tap(find.text(label));
        await pumpFrames(tester);
        expect(find.text('Hy1'), findsOneWidget);

        final position =
            Scrollable.of(
              tester.element(find.byType(CountryFlag).first),
            ).position;
        position.jumpTo(position.maxScrollExtent);
        await tester.pump();
        expect(find.text(label), findsNothing);

        position.jumpTo(0);
        await tester.pump();
        expect(find.text(label), findsOneWidget);
        expect(find.text('Hy1'), findsOneWidget);
      },
    );

    testWidgets(
      'Tab and Shift+Tab pass an opened left-out section of any length',
      (tester) async {
        final groups = [
          ProviderWithServers(
            provider: manualProvider,
            servers: [savedServer(1, 'Alpha', providerId: 1)],
          ),
          ProviderWithServers(
            provider: subscriptionProvider(2, 'Remote'),
            servers: [
              for (var index = 0; index < 60; index++)
                hysteriaServer(10 + index, 'Hy$index', providerId: 2),
            ],
          ),
        ];
        final label = _labels.serverSelection.auto.leftOut(n: 60);
        await pumpAdvancedHome(
          tester,
          db: inMemoryStore(),
          groups: groups,
          extra: [
            homeControllerProvider.overrideWith(
              () => SelectedHomeController(const SelectedAllProviders()),
            ),
          ],
        );
        final toggle = find.text(label);
        await focusInside(tester, toggle, deepest: true);
        await tabKey(tester);
        final nextWhenClosed = FocusManager.instance.primaryFocus!.rect;

        await tester.tap(toggle);
        await pumpFrames(tester);
        await focusInside(tester, toggle, deepest: true);

        await tabKey(tester);
        await pumpFrames(tester);
        final after = FocusManager.instance.primaryFocus!;
        expect(after.rect.left, nextWhenClosed.left);
        expect(after.rect.size, nextWhenClosed.size);

        await shiftTab(tester);
        await pumpFrames(tester);
        final back = FocusManager.instance.primaryFocus!.context!;
        expect(
          containsContext(back, tester.element(toggle)) ||
              containsContext(tester.element(toggle), back),
          isTrue,
        );
      },
    );

    testWidgets(
      'Tab from the toolbar reaches the table past left-out rows filling the cache',
      (tester) async {
        final groups = [
          ProviderWithServers(
            provider: manualProvider,
            servers: [savedServer(1, 'Alpha', providerId: 1)],
          ),
          ProviderWithServers(
            provider: subscriptionProvider(2, 'Remote'),
            servers: [
              for (var index = 0; index < 120; index++)
                hysteriaServer(10 + index, 'Hy$index', providerId: 2),
            ],
          ),
        ];
        await pumpAdvancedHome(
          tester,
          db: inMemoryStore(),
          groups: groups,
          extra: [
            homeControllerProvider.overrideWith(
              () => SelectedHomeController(const SelectedAllProviders()),
            ),
          ],
        );
        await tester.tap(
          find.text(_labels.serverSelection.auto.leftOut(n: 120)),
        );
        await pumpFrames(tester);
        final position =
            Scrollable.of(
              tester.element(find.byType(LeftOutServerRow).first),
            ).position;
        position.jumpTo(1500);
        await pumpFrames(tester);
        expect(find.text('Alpha'), findsNothing);
        expect(find.text(_labels.serverSelection.auto.title), findsNothing);

        final scrollView = tester.getRect(find.byType(CustomScrollView).last);
        await focusInside(tester, find.byType(EditableText), deepest: true);
        var reached = false;
        for (var tab = 0; tab < 8 && !reached; tab++) {
          await tabKey(tester);
          await pumpFrames(tester, frames: 8);
          reached = scrollView.overlaps(
            FocusManager.instance.primaryFocus!.rect,
          );
        }
        expect(reached, isTrue);
        expect(position.pixels, lessThan(300));
      },
    );

    testWidgets(
      'an opened section is rows of the list, one scroll carries it',
      (tester) async {
        await pumpPlayHome(
          tester,
          groups: _starredWithLeftOut(400),
          selection: const SelectedBalancer(GroupKey.favourites),
          size: playTabletPortrait,
        );
        await tester.tap(find.textContaining('left out'));
        await pumpFrames(tester);

        expect(tester.takeException(), isNull);
        final pane = tester.getRect(find.byType(ProviderListArea));
        expect(tester.getRect(find.byType(CountryServerList)), pane);
        final scrolls = find.descendant(
          of: find.byType(ProviderListArea),
          matching: find.byType(Scrollable),
        );
        expect(scrolls, findsOneWidget);

        final position = tester.state<ScrollableState>(scrolls).position;
        final section =
            LeftOutLine.height *
            tester.element(find.byType(LeftOutLine)).tokens.metrics.scale *
            401;
        expect(position.maxScrollExtent, greaterThan(section - pane.height));
        expect(find.text('Alpha'), findsNothing);
        position.jumpTo(section);
        await pumpFrames(tester);
        expect(find.text('Alpha'), findsOneWidget);
        expect(find.byType(LeftOutServerRow), findsNothing);
      },
    );

    testWidgets('Tab from the line of an opened section reaches the servers', (
      tester,
    ) async {
      await pumpPlayHome(
        tester,
        groups: _starredWithLeftOut(400),
        selection: const SelectedBalancer(GroupKey.favourites),
        size: playTabletPortrait,
      );
      await tester.tap(find.textContaining('left out'));
      await pumpFrames(tester);
      final line = find.byType(LeftOutLine);
      await focusInside(tester, line, deepest: true);
      expect(find.text('Alpha'), findsNothing);

      await tabKey(tester);
      await pumpFrames(tester, frames: 12);

      expect(find.text('Alpha'), findsOneWidget);
      final focus = FocusManager.instance.primaryFocus!.context!;
      expect(
        find
            .ancestor(of: find.text('Alpha'), matching: find.byType(Row))
            .evaluate()
            .any((element) => containsContext(element, focus)),
        isTrue,
      );
    });

    testWidgets(
      'on the television the remote pages through an opened section',
      (tester) async {
        await pumpHomeOver(
          tester,
          groups: _starredWithLeftOut(400),
          selection: const SelectedBalancer(GroupKey.favourites),
        );
        await downTo(tester, const TvSpot(TvZone.leftOut).toString());
        await pressKeys(tester, [LogicalKeyboardKey.select]);

        expect(tester.takeException(), isNull);
        final list = tester.getRect(find.byType(CountryServerList));
        expect(list.height, greaterThan(100));
        final position = _listPosition(tester);
        expect(position.pixels, 0);

        var pages = 0;
        while (focusedSpot() == const TvSpot(TvZone.leftOut).toString() &&
            pages < 150) {
          await pressKeys(tester, [LogicalKeyboardKey.arrowDown]);
          await settleTv(tester);
          pages++;
        }
        expect(pages, greaterThan(2));
        expect(focusedSpot(), startsWith('TvSpot(TvZone.server'));
        expect(
          list.overlaps(FocusManager.instance.primaryFocus!.rect),
          isTrue,
          reason: 'the first server is in view',
        );

        await pressKeys(tester, [LogicalKeyboardKey.arrowUp]);
        await pumpFrames(tester, frames: 30);
        expect(focusedSpot(), const TvSpot(TvZone.leftOut).toString());
        expect(position.pixels, lessThan(LeftOutLine.height));
        expect(find.byType(LeftOutServerRow), findsWidgets);
      },
    );

    testWidgets(
      'on the television the line holds in view while the section pages',
      (tester) async {
        await pumpHomeOver(
          tester,
          groups: _starredWithLeftOut(400),
          selection: const SelectedBalancer(GroupKey.favourites),
        );
        await downTo(tester, const TvSpot(TvZone.leftOut).toString());
        await pressKeys(tester, [LogicalKeyboardKey.select]);

        final list = tester.getRect(find.byType(CountryServerList));
        final room =
            TvLayout.focusRoom *
            tester.element(find.byType(LeftOutLine)).tokens.metrics.scale;
        for (var page = 0; page < 6; page++) {
          await pressKeys(tester, [LogicalKeyboardKey.arrowDown]);
          await settleTv(tester);
          expect(focusedSpot(), const TvSpot(TvZone.leftOut).toString());
          final line = find.byType(LeftOutLine);
          expect(line, findsOneWidget, reason: 'page $page');
          final rect = tester.getRect(line);
          expect(rect.top, greaterThanOrEqualTo(list.top + room - 0.5));
          expect(rect.bottom, lessThanOrEqualTo(list.bottom - room + 0.5));
        }
        final position = _listPosition(tester);
        expect(position.pixels, greaterThan(LeftOutLine.height * 6));
      },
    );

    testWidgets('on the television closing the section brings its line back', (
      tester,
    ) async {
      await pumpHomeOver(
        tester,
        groups: _starredWithLeftOut(400, regularCount: 60),
        selection: const SelectedBalancer(GroupKey.favourites),
      );
      await downTo(tester, const TvSpot(TvZone.leftOut).toString());
      await pressKeys(tester, [LogicalKeyboardKey.select]);
      final position = _listPosition(tester);
      for (var page = 0; page < 4; page++) {
        await pressKeys(tester, [LogicalKeyboardKey.arrowDown]);
        await settleTv(tester);
      }
      expect(position.pixels, greaterThan(LeftOutLine.height * 4));

      await pressKeys(tester, [LogicalKeyboardKey.select]);
      await settleTv(tester);

      expect(focusedSpot(), const TvSpot(TvZone.leftOut).toString());
      expect(position.pixels, lessThan(LeftOutLine.height));
      expect(find.byType(LeftOutLine), findsOneWidget);

      await pressKeys(tester, [LogicalKeyboardKey.arrowUp]);
      await settleTv(tester);
      expect(focusedSpot(), TvAutoRow.spot.toString());
      expect(position.pixels, lessThan(LeftOutLine.height));
    });

    group('under the Automatic chip of Favourites', () {
      List<ProviderWithServers> starred() => [
        for (final group in _pool())
          ProviderWithServers(
            provider: group.provider,
            servers: [
              for (final server in group.servers)
                server.copyWith(favourite: server.name != 'Alpha'),
            ],
          ),
      ];

      testWidgets('stands where the group pools several providers', (
        tester,
      ) async {
        await pumpAdvancedHome(
          tester,
          db: inMemoryStore(),
          groups: starred(),
          extra: [
            homeControllerProvider.overrideWith(
              () => SelectedHomeController(
                const SelectedBalancer(GroupKey.favourites),
              ),
            ),
          ],
        );

        expect(
          find.text(_labels.serverSelection.auto.leftOut(n: 2)),
          findsOneWidget,
        );
      });

      testWidgets('is absent while another Auto is the choice', (tester) async {
        await pumpAdvancedHome(
          tester,
          db: inMemoryStore(),
          groups: starred(),
          extra: [
            homeControllerProvider.overrideWith(
              () => SelectedHomeController(SelectedBalancer.ofProvider(2)),
            ),
          ],
        );

        expect(find.textContaining('left out'), findsNothing);
      });
    });

    testWidgets(
      'expanded list builds only the rows in view and scrolls to the last',
      (tester) async {
        const count = 4000;
        final servers = [
          for (var index = 0; index < count; index++)
            hysteriaServer(
              index + 1,
              'lo${index.toString().padLeft(4, '0')}',
              providerId: 2,
            ),
        ];
        await pumpScreen(
          tester,
          Scaffold(
            body: CustomScrollView(slivers: [LeftOutSliver(servers: servers)]),
          ),
        );

        await tester.tap(
          find.text(_labels.serverSelection.auto.leftOut(n: count)),
        );
        await tester.pump();
        await tester.pump();

        expect(find.byType(GlitchLazySliver), findsOneWidget);
        final rows = find.byType(ProtocolLine);
        final built = rows.evaluate().length;
        expect(built, greaterThan(0));
        final element = tester.element(rows.first);
        final position = Scrollable.of(element).position;
        final rowHeight = LeftOutLine.height * element.tokens.metrics.scale;
        final bound =
            ((position.viewportDimension +
                        RenderAbstractViewport.defaultCacheExtent * 2) /
                    rowHeight)
                .ceil() +
            6;
        expect(bound, lessThan(count ~/ 10));
        expect(built, lessThan(bound));
        expect(find.text('lo0000'), findsOneWidget);
        expect(find.text('lo3999'), findsNothing);

        position.jumpTo(position.maxScrollExtent);
        await tester.pump();
        await tester.pump();

        expect(find.text('lo3999'), findsOneWidget);
        expect(find.byType(ProtocolLine).evaluate().length, lessThan(bound));
      },
      timeout: const Timeout(Duration(minutes: 5)),
    );
  });
}
