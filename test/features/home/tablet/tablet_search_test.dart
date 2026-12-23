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
import 'package:glitch/core/ui/permission_screen.dart';
import 'package:glitch/data/data_providers.dart';
import 'package:glitch/data/vpn/autostart_permissions.dart';
import 'package:glitch/data/repositories/config_repository.dart';
import 'package:glitch/data/repositories/server_group.dart';
import 'package:glitch/data/repositories/server_selection.dart';
import 'package:glitch/data/server_choice.dart';
import 'package:glitch/features/home/application/home_notifier.dart';
import 'package:glitch/features/home/presentation/open_provider_tile.dart';
import 'package:glitch/features/home/presentation/pool_pane_head.dart';
import 'package:glitch/features/home/presentation/provider_list_area.dart';
import 'package:glitch/features/home/presentation/provider_servers.dart';
import 'package:glitch/features/home/presentation/tablet/tablet_country_column.dart';
import 'package:glitch/features/home/presentation/tablet/tablet_home.dart';
import 'package:glitch/features/home/presentation/tablet/tablet_shelf.dart';
import 'package:glitch/i18n/translations.g.dart';

import '../../../support/fake_system_consents.dart';
import '../../../support/home_harness.dart';
import '../../../support/pump_screen.dart';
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

/// What the field shows.
String _shown(WidgetTester tester) =>
    tester
        .widget<EditableText>(
          find.descendant(of: _field, matching: find.byType(EditableText)),
        )
        .controller
        .text;

Future<void> _openTile(WidgetTester tester, String name) async {
  await tester.tap(
    find.descendant(of: find.byType(TabletShelf), matching: find.text(name)),
  );
  await pumpFrames(tester);
}

/// Example VPN's group and the user's own, with a name of two lines at 840.
List<ProviderWithServers> _longNamed() {
  final [example, _, own] = homeGroups();
  return [
    ProviderWithServers(
      provider: example.provider.copyWith(
        name: 'Northern Lights Secure Network of Example VPN for the family',
      ),
      servers: example.servers,
    ),
    own,
  ];
}

/// The row that holds the focus.
ServerChoiceRow? _focusedRow() =>
    FocusManager.instance.primaryFocus?.context
        ?.findAncestorWidgetOfExactType<ServerChoiceRow>();

/// Every pick starts a session, as it does while one is wanted.
class _SessionWanted extends SelectedHomeController {
  _SessionWanted() : super(const SelectedAllProviders());

  @override
  bool startsSession(ServerSelection selection) => true;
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

  testWidgets('on Auto every server is searched, and a pick opens its '
      'provider with an empty search', (tester) async {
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

    await tester.tap(find.text('Home router'));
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

    testWidgets('the last result scrolls clear of the keyboard at $name', (
      tester,
    ) async {
      final height = ValueNotifier(0.0);
      addTearDown(height.dispose);
      await pumpTabletHome(
        tester,
        keyboardHeight: height,
        size: size,
        groups: glitchWithServers(
          60,
          perCountry: 20,
          countries: const ['nl', 'de', 'fi'],
        ),
      );
      for (final auto in [false, true]) {
        height.value = 0;
        await pumpFrames(tester);
        if (auto) await _openTile(tester, _labels.auto.title);
        await _type(tester, 'node');
        height.value = tabletKeyboardHeight;
        await pumpFrames(tester);

        await tester.drag(
          find.byType(ServerChoiceRow).first,
          const Offset(0, -9000),
        );
        await pumpFrames(tester);

        final last = tester.getRect(find.byType(ServerChoiceRow).last);
        final top = size.height - tabletKeyboardHeight;
        expect(last.bottom, lessThanOrEqualTo(top), reason: 'auto $auto');
        expect(last.bottom, greaterThan(top - last.height));

        await _type(tester, 'zzz');
        expect(
          tester.getRect(find.text(_labels.noResults)).bottom,
          lessThan(top),
        );
        await _type(tester, '');
      }
    });
  }

  testWidgets('a tap on the open tile keeps the search and its results', (
    tester,
  ) async {
    await pumpTabletHome(tester);
    await _type(tester, 'berlin');

    await _openTile(tester, 'Example VPN');

    expect(_shown(tester), 'berlin');
    expect(find.text('Berlin 1'), findsOne);
    expect(find.text('Amsterdam 1'), findsNothing);
  });

  testWidgets('a provider emptied and filled again shows what it searches by', (
    tester,
  ) async {
    final groups = StreamController<List<ProviderWithServers>>();
    addTearDown(groups.close);
    groups.add(homeGroups());
    await pumpTabletHome(tester, groupsStream: groups.stream);
    await _type(tester, 'berlin');

    final [example, ...others] = homeGroups();
    groups.add([
      ProviderWithServers(provider: example.provider, servers: const []),
      ...others,
    ]);
    await pumpFrames(tester);
    expect(_field, findsNothing);
    groups.add(homeGroups());
    await pumpFrames(tester);

    expect(_shown(tester), 'berlin');
    expect(find.text('Amsterdam 1'), findsNothing);
  });

  testWidgets('a provider that goes takes its search with it', (tester) async {
    final groups = StreamController<List<ProviderWithServers>>();
    addTearDown(groups.close);
    groups.add(homeGroups());
    await pumpTabletHome(tester, groupsStream: groups.stream);
    await _type(tester, 'berlin');

    groups.add([homeGroups().last]);
    await pumpFrames(tester);

    expect(_shown(tester), isEmpty);
    await _openTile(tester, _labels.myOwnServers);
    expect(find.text('Office'), findsOne);
  });

  testWidgets('a pick refused at the consent stays on the results', (
    tester,
  ) async {
    await pumpTabletHome(
      tester,
      selection: null,
      extraOverrides: [
        homeControllerProvider.overrideWith(_SessionWanted.new),
        systemConsentsProvider.overrideWithValue(FakeSystemConsents()),
        vpnConsentProvider.overrideWith((ref) async => false),
      ],
    );
    await _type(tester, 'router');

    await tester.tap(find.text('Home router'));
    await pumpFrames(tester);
    expect(find.byType(PermissionScreen), findsOne);
    await tester.tap(find.text(AppLocale.en.translations.common.notNow));
    await pumpFrames(tester, frames: 14);

    expect(find.byType(PermissionScreen), findsNothing);
    expect(_shown(tester), 'router');
    expect(find.text('Home router'), findsOne);
    expect(find.byType(EveryServerResults), findsOne);
  });

  for (final failed in [false, true]) {
    testWidgets('the smallest window keeps two rows under a two-line name'
        '${failed ? ' and a failed update' : ''}', (tester) async {
      CountingRefresh.reset();
      CountingRefresh.fetchFails = failed;
      addTearDown(CountingRefresh.reset);
      await pumpTabletHome(
        tester,
        size: ShellMode.tabletMinimum,
        groups: _longNamed(),
        selection: null,
        extraOverrides: [
          homeControllerProvider.overrideWith(CountingRefresh.new),
          openProviderTileProvider.overrideWith(_ExampleOpen.new),
        ],
      );
      if (failed) {
        await tester.tap(
          find.descendant(
            of: find.byType(ProviderPaneHead),
            matching: find.text(_labels.update),
          ),
        );
        await pumpFrames(tester);
        expect(
          find.text(AppLocale.en.translations.subscription.updateFailed),
          findsOne,
        );
      }

      expect(tester.takeException(), isNull);
      final foot =
          ShellMode.tabletMinimum.height - tabletSystemBars.bottom - 16;
      final whole = [
        for (final row in find.byType(ServerChoiceRow).evaluate())
          if (tester.getRect(find.byWidget(row.widget)).bottom <= foot) row,
      ];
      expect(whole.length, greaterThanOrEqualTo(2));

      // What stands over the list scrolls, down to Auto.
      await tester.ensureVisible(_field);
      await pumpFrames(tester);
      await _type(tester, 'berlin');
      expect(find.text('Berlin 1'), findsOne);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('over the keyboard the hidden shelf and head take no focus', (
    tester,
  ) async {
    await pumpTabletHome(tester, keyboard: true);
    await _type(tester, 'amsterdam');

    for (var step = 0; step < 24; step++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await pumpFrames(tester, frames: 2);
      expect(_focusedIn(TabletShelf), isFalse, reason: 'step $step');
      expect(_focusedIn(ProviderPaneHead), isFalse, reason: 'step $step');
    }
  });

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

  for (final everywhere in [false, true]) {
    final scope = everywhere ? 'every provider' : 'one provider';

    testWidgets('an arrow reaches a result that is not built, in $scope', (
      tester,
    ) async {
      await _pumpThousands(tester, everywhere: everywhere);
      await _type(tester, 'node');

      // The last row built of the first country, past the pane's foot.
      final origin = tester
          .widgetList<ServerChoiceRow>(
            find.byType(ServerChoiceRow, skipOffstage: false),
          )
          .lastWhere((row) => row.serverId < 1000);
      FocusManager.instance.rootScope.traversalDescendants
          .firstWhere(
            (node) =>
                node.context
                    ?.findAncestorWidgetOfExactType<ServerChoiceRow>() ==
                origin,
          )
          .requestFocus();
      await tester.pump();
      expect(_focusedRow()?.serverId, origin.serverId);

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await pumpFrames(tester);

      expect(_focusedRow()?.serverId, origin.serverId + 1);
    });

    testWidgets('the keyboard climbing ranks nothing again, in $scope', (
      tester,
    ) async {
      final height = ValueNotifier(0.0);
      addTearDown(height.dispose);
      await _pumpThousands(
        tester,
        everywhere: everywhere,
        keyboardHeight: height,
      );
      await _type(tester, 'node 2');

      var sorts = 0;
      final lists = <Type>[];
      onServerListSort = () => sorts++;
      debugOnRebuildDirtyWidget = (element, _) {
        final type = element.widget.runtimeType;
        if (type == ProviderListArea || type == EveryServerResults) {
          lists.add(type);
        }
      };
      addTearDown(() {
        onServerListSort = null;
        debugOnRebuildDirtyWidget = null;
      });
      for (var step = 1; step <= 16; step++) {
        height.value = tabletKeyboardHeight * step / 16;
        await tester.pump(const Duration(milliseconds: 16));
      }
      debugOnRebuildDirtyWidget = null;

      expect(sorts, 0);
      expect(lists, isEmpty);
      expect(find.byType(TabletShelf), findsNothing);
    });
  }
}

/// Three thousand servers of one provider, open or behind Auto's tile.
Future<void> _pumpThousands(
  WidgetTester tester, {
  required bool everywhere,
  ValueNotifier<double>? keyboardHeight,
}) async {
  await pumpTabletHome(
    tester,
    keyboardHeight: keyboardHeight,
    groups: glitchWithServers(
      3000,
      perCountry: 1000,
      countries: const ['nl', 'de', 'fi'],
    ),
  );
  if (everywhere) await _openTile(tester, _labels.auto.title);
}

class _ExampleOpen extends OpenProviderTile {
  @override
  Object? build() => const ProviderGroupKey(2);
}
