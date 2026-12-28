// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/ui/choice_rows.dart';
import 'package:glitch/core/ui/glitch_search_field.dart';
import 'package:glitch/data/repositories/server_group.dart';
import 'package:glitch/features/home/application/home_notifier.dart';
import 'package:glitch/features/home/presentation/open_provider_tile.dart';
import 'package:glitch/features/home/presentation/pool_pane_head.dart';
import 'package:glitch/features/home/presentation/provider_servers.dart';
import 'package:glitch/features/home/presentation/tablet/tablet_country_column.dart';
import 'package:glitch/features/home/presentation/tablet/tablet_home.dart';
import 'package:glitch/features/home/presentation/tablet/tablet_shelf.dart';
import 'package:glitch/i18n/translations.g.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart' show GlitchVpnCore;

import '../../../support/home_harness.dart';
import '../../../support/link_verdicts.dart';
import '../../../support/pump_screen.dart';
import '../../../support/seed_servers.dart';
import '../../../support/tablet_harness.dart';
import '../../../support/tv_harness.dart';

// K36's search: inside the open provider, and across every server on Auto's
// tile, with the parts Home with Play draws.

final _labels = AppLocale.en.translations.serverSelection;
final _inProvider = _labels.search.inProvider(provider: 'Example VPN');

HomeState _home(WidgetTester tester) => ProviderScope.containerOf(
  tester.element(find.byType(TabletHome)),
).read(homeControllerProvider);

Finder get _field => find.byType(GlitchSearchField);

Future<void> _type(WidgetTester tester, String text) async {
  await tester.tap(_field);
  await pumpFrames(tester);
  await typeOnKeyboard(tester, text);
}

bool _focusedIn(Type ancestor) =>
    _ancestors(FocusManager.instance.primaryFocus!.context!).contains(ancestor);

Set<Type> _ancestors(BuildContext context) {
  final types = <Type>{context.widget.runtimeType};
  context.visitAncestorElements((element) {
    types.add(element.widget.runtimeType);
    return true;
  });
  return types;
}

void main() {
  setUpAll(() async {
    await loadAppFonts();
    await preloadFlags(const ['nl', 'de', 'fi', 'gb']);
  });

  testWidgets('the open provider is searched, and Auto and the countries '
      'give way to the results', (tester) async {
    await pumpTabletHome(tester);
    expect(find.text(_inProvider), findsOne);

    await _type(tester, 'berlin');

    expect(find.text('Berlin 1'), findsOne);
    expect(find.text('Amsterdam 1'), findsNothing);
    expect(find.byType(ProviderAutoRow), findsNothing);
    expect(find.byType(TabletCountryColumn), findsNothing);

    await _type(tester, 'zzz');
    expect(find.text(_labels.noResults), findsOne);

    await _type(tester, '');
    expect(find.text('Amsterdam 1'), findsOne);
    expect(find.byType(ProviderAutoRow), findsOne);
  });

  testWidgets('a double tap on an Auto search result opens its provider '
      'and keeps the chosen server', (tester) async {
    await pumpTabletHome(tester);
    await tester.tap(
      find.descendant(
        of: find.byType(TabletShelf),
        matching: find.text(_labels.auto.title),
      ),
    );
    await pumpFrames(tester);
    expect(find.text(_labels.search.allServers), findsOne);

    await _type(tester, 'router');
    expect(find.text('Home router'), findsOne);
    expect(find.text(_labels.myOwnServers), findsWidgets);

    final position = tester.getCenter(find.text('Home router'));
    await tester.tapAt(position);
    await pumpFrames(tester, frames: 3);
    await tester.tapAt(position);
    await pumpFrames(tester);

    expect(_home(tester).selectedServerId, 31);
    expect(
      ProviderScope.containerOf(
        tester.element(find.byType(TabletHome)),
      ).read(openProviderTileProvider),
      isA<GroupKey>(),
    );
    expect(find.text('Office'), findsOne);
  });

  testWidgets('the pick opens its provider while the switch of server is '
      'still under way, and its end moves nothing', (tester) async {
    GlitchVpnCore.debugCheckLinksJsonProvider = stubCheckLinksJson(
      (link, _) => defaultStubVerdict(link),
    );
    addTearDown(() => GlitchVpnCore.debugCheckLinksJsonProvider = null);
    final store = inMemoryStore();
    await seedServers(store, 1, [('Cabin', null)]);
    final vpn = await pumpTabletHome(
      tester,
      connected: true,
      db: store,
      groups: await ownServerGroups(store),
    );
    final container = ProviderScope.containerOf(
      tester.element(find.byType(TabletHome)),
    );
    await tester.tap(
      find.descendant(
        of: find.byType(TabletShelf),
        matching: find.text(_labels.auto.title),
      ),
    );
    await pumpFrames(tester);
    await _type(tester, 'cabin');
    final switching = vpn.replacedStopGate = Completer<void>();

    await tester.tap(find.text('Cabin'));
    await pumpFrames(tester);

    // The store answers the pick off the test's clock.
    for (var i = 0; i < 20; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump();
    }
    expect(vpn.replacements, hasLength(1));
    expect(container.read(openProviderTileProvider), isA<GroupKey>());
    await tester.tap(
      find.descendant(
        of: find.byType(TabletShelf),
        matching: find.text('Example VPN'),
      ),
    );
    await pumpFrames(tester);
    final chosen = container.read(openProviderTileProvider);

    switching.complete();
    await pumpFrames(tester);

    expect(container.read(openProviderTileProvider), chosen);
  });

  testWidgets('a provider with no server has no search', (tester) async {
    await pumpTabletHome(tester);
    await tester.tap(
      find.descendant(
        of: find.byType(TabletShelf),
        matching: find.text('SecureNet VPN'),
      ),
    );
    await pumpFrames(tester);

    expect(_field, findsNothing);
  });

  testWidgets('opening another tile starts an empty search', (tester) async {
    await pumpTabletHome(tester);
    await _type(tester, 'berlin');

    await tester.tap(
      find.descendant(
        of: find.byType(TabletShelf),
        matching: find.text(_labels.myOwnServers),
      ),
    );
    await pumpFrames(tester);

    expect(find.text('Office'), findsOne);
    expect(find.text('berlin'), findsNothing);
  });

  for (final (name, size) in [
    ('1280 by 800', ShellMode.tablet.frame),
    ('960 by 600', tabletCompact),
  ]) {
    testWidgets('over the keyboard the results stay in view at $name', (
      tester,
    ) async {
      await pumpTabletHome(tester, keyboard: true, size: size);
      expect(find.byType(TabletShelf), findsOne);

      await _type(tester, 'amsterdam');

      expect(find.byType(TabletShelf), findsNothing);
      expect(find.byType(PoolPaneHead), findsNothing);
      final row = tester.getRect(
        find.ancestor(
          of: find.text('Amsterdam 1'),
          matching: find.byType(ServerChoiceRow),
        ),
      );
      expect(row.bottom, lessThanOrEqualTo(size.height - tabletKeyboardHeight));
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('a keyboard walks from the head to the search and on to Auto', (
    tester,
  ) async {
    await pumpTabletHome(tester);
    await tester.tap(_field);
    await pumpFrames(tester);

    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await pumpFrames(tester, frames: 2);
    expect(_focusedIn(ProviderAutoRow), isTrue);

    await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await pumpFrames(tester, frames: 2);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
    await pumpFrames(tester, frames: 2);
    expect(_focusedIn(ProviderPaneHead), isTrue);
  });

  testWidgets('thousands of servers are searched', (tester) async {
    await pumpTabletHome(
      tester,
      groups: glitchWithServers(
        3000,
        perCountry: 1000,
        countries: const ['nl', 'de', 'fi'],
      ),
    );

    await _type(tester, 'node 29');

    expect(find.byType(ServerChoiceRow), findsWidgets);
    expect(find.text('Node 29'), findsOne);
    // The list builds what the pane shows, not every match.
    expect(
      tester.widgetList(find.byType(ServerChoiceRow)).length,
      lessThan(30),
    );
    expect(tester.takeException(), isNull);
  });
}
