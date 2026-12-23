// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/theme/glitch_tokens.dart';
import 'package:glitch/core/ui/choice_rows.dart';
import 'package:glitch/core/ui/glitch_container_route.dart';
import 'package:glitch/core/ui/glitch_drawer.dart';
import 'package:glitch/core/ui/glitch_options_menu.dart';
import 'package:glitch/core/ui/inline_name_field.dart';
import 'package:glitch/core/ui/glitch_prefix_extent_list.dart';
import 'package:glitch/i18n/translations.g.dart';
import 'package:glitch/core/ui/glitch_search_field.dart';
import 'package:glitch/features/home/presentation/country_server_list.dart';
import 'package:glitch/data/db/app_database.dart';
import 'package:glitch/data/repositories/config_repository.dart';
import 'package:glitch/data/repositories/server_group.dart';
import 'package:glitch/features/home/presentation/provider_pick_sheet.dart';
import 'package:glitch/features/home/presentation/server_selection_panel.dart';

import '../../support/fake_vpn_service.dart';
import '../../support/fixtures.dart';
import '../../support/home_harness.dart';
import '../../support/lazy_list_rows.dart';
import '../../support/panel_host.dart';
import '../../support/pump_screen.dart';

const _count = 4000;
final _now = DateTime.utc(2026, 8, 26);

List<SavedServer> _servers() => [
  for (var index = 0; index < _count; index++)
    savedServer(index + 1, 'n${index.toString().padLeft(4, '0')}'),
];

void main() {
  testWidgets(
    'K11 builds the rows in view and the keyboard reaches the last',
    (tester) async {
      final servers = _servers();
      final groups = StreamController<List<ProviderWithServers>>();
      addTearDown(groups.close);
      groups.add([
        ProviderWithServers(provider: manualProvider, servers: servers),
      ]);

      await pumpPanelHost(
        tester,
        overrides: homeOverrides(
          vpn: FakeVpnService(),
          groupsStream: groups.stream,
        ),
      );

      await _show(
        tester,
        (_) => GlitchPanelContent.slivers(
          title: manualProvider.name,
          focusesField: false,
          slivers: [
            ServerChoiceBody(
              group: ProviderGroupKey(manualProvider.id),
              now: _now,
              onShare: (_) {},
              onSendToTv: (_) {},
              onPicked: () {},
            ),
          ],
        ),
      );
      var pumps = 0;
      while (find.text('n0000').evaluate().isEmpty && pumps < 40) {
        await tester.pump(const Duration(milliseconds: 100));
        pumps++;
      }
      _expectInView(tester);
      expect(find.text('n0000'), findsOneWidget);
      expect(find.text('n3999'), findsNothing);

      final built = _builtNames(tester);
      await _focusTile(tester, find.byType(ServerChoiceTile).last);
      final stepped = await _arrowDown(tester);
      expect(built.contains(stepped), isFalse);

      await _scrollToEnd(tester);
      expect(find.text('n3999'), findsOneWidget);
      _expectInView(tester);
      await _retreatAndReach(tester, 'n3999');

      final saved = [
        servers.first.copyWith(lastPingMs: const Value(12)),
        ...servers.skip(1),
      ];
      groups.add([
        ProviderWithServers(provider: manualProvider, servers: saved),
      ]);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      _expectInView(tester);
    },
    timeout: const Timeout(Duration(minutes: 5)),
  );

  testWidgets(
    'K10 search builds the matching rows in view',
    (tester) async {
      await _pumpChoice(tester);
      await _show(
        tester,
        (_) => GlitchPanelContent.slivers(
          title: 'Choose a provider',
          focusesField: false,
          slivers: [
            ProviderChoiceBody(
              now: _now,
              onOpen: (_) {},
              onDetails: (_) {},
              onShare: (_) {},
              onSendToTv: (_) {},
              onPicked: () {},
            ),
          ],
        ),
      );
      expect(find.byType(ProviderChoiceRow), findsOneWidget);
      await _search(tester);
      expect(find.byType(ProviderChoiceRow), findsNothing);
      _expectInView(tester);
      expect(find.text('n3999'), findsNothing);
      await _scrollToEnd(tester);
      expect(find.text('n3999'), findsOneWidget);
      _expectInView(tester);
      await _retreatAndReach(tester, 'n3999');
    },
    timeout: const Timeout(Duration(minutes: 5)),
  );

  testWidgets(
    'K42 search builds the matching rows in view',
    (tester) async {
      await _pumpChoice(tester);
      await _show(
        tester,
        (_) => GlitchPanelContent.slivers(
          title: 'Choose a provider',
          focusesField: false,
          slivers: [ProviderPickBody(onPicked: () {})],
        ),
      );
      await _search(tester);
      _expectInView(tester);
      expect(find.text('n3999'), findsNothing);
      await _scrollToEnd(tester);
      expect(find.text('n3999'), findsOneWidget);
      _expectInView(tester);
      await _retreatAndReach(tester, 'n3999');
    },
    timeout: const Timeout(Duration(minutes: 5)),
  );

  testWidgets(
    'K42 results under country heads lay out the rows in view',
    (tester) async {
      const countries = ['nl', 'de', 'fi', 'fr', 'se', 'no', 'pl', 'es'];
      final servers = [
        for (var index = 0; index < _count; index++)
          savedServer(
            index + 1,
            'n${index.toString().padLeft(4, '0')}',
            countryCode: countries[index * countries.length ~/ _count],
          ),
      ];
      await pumpPanelHost(
        tester,
        overrides: homeOverrides(
          vpn: FakeVpnService(),
          groups: [
            ProviderWithServers(provider: manualProvider, servers: servers),
          ],
        ),
      );
      await _show(
        tester,
        (_) => GlitchPanelContent.slivers(
          title: 'Choose a provider',
          focusesField: false,
          slivers: [ProviderPickBody(onPicked: () {})],
        ),
      );
      await _search(tester);
      expect(find.byType(CountryHead), findsWidgets);
      expect(find.byType(SliverPrefixExtentList), findsOneWidget);
      _expectInView(tester);

      await _scrollToEnd(tester);
      expect(find.text('n3999'), findsOneWidget);
      _expectInView(tester);
    },
    timeout: const Timeout(Duration(minutes: 5)),
  );

  testWidgets('the desktop drawer tabs past the first and last row', (
    tester,
  ) async {
    final servers = [
      for (var index = 0; index < 48; index++)
        savedServer(index + 1, 'd${index.toString().padLeft(2, '0')}'),
    ];
    await pumpPanelHost(
      tester,
      mode: ShellMode.desktopSimple,
      overrides: homeOverrides(
        vpn: FakeVpnService(),
        groups: [
          ProviderWithServers(provider: manualProvider, servers: servers),
        ],
      ),
    );
    await _show(
      tester,
      (_) => GlitchPanelContent.slivers(
        title: manualProvider.name,
        focusesField: false,
        slivers: [
          ServerChoiceBody(
            group: ProviderGroupKey(manualProvider.id),
            now: _now,
            onShare: (_) {},
            onSendToTv: (_) {},
            onPicked: () {},
          ),
        ],
      ),
    );
    expect(find.byType(GlitchDrawer), findsOneWidget);
    expect(find.text('d00'), findsOneWidget);

    await _focusTile(tester, find.byType(ServerChoiceTile).first);
    for (var step = 0; step < 6 && !_searchFocused(tester); step++) {
      await _shiftTab(tester);
      final name = _focusedName();
      if (name != null) expect(name, 'd00');
    }
    expect(_searchFocused(tester), isTrue);

    await _jumpUntil(tester, 'd47', toEnd: true);
    expect(find.text('d00'), findsNothing);
    await _focusTile(tester, _drawerClose);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    // The controls above the rows come before the first row.
    expect(_focusedName(), isNull);
    expect(_focusInside(tester, _drawerClose), isFalse);
    for (var step = 0; step < 6 && _focusedName() != 'd00'; step++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      for (var pump = 0; pump < 8; pump++) {
        await tester.pump();
      }
    }
    expect(_focusedName(), 'd00');
    expect(_focusedInMenu(), isFalse);

    await _jumpUntil(tester, 'd47', toEnd: true);
    await _focusTile(tester, find.widgetWithText(ServerChoiceTile, 'd47'));
    for (
      var step = 0;
      step < 6 && !_focusInside(tester, _drawerClose);
      step++
    ) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      final name = _focusedName();
      if (name != null) expect(name, 'd47');
    }
    expect(_focusInside(tester, _drawerClose), isTrue);

    await _retreat(tester);
    expect(find.text('d47'), findsNothing);
    await _focusTile(tester, _drawerClose);
    await _shiftTab(tester);
    for (var pump = 0; pump < 40 && _focusedName() != 'd47'; pump++) {
      await tester.pump();
    }
    expect(_focusedName(), 'd47');
    expect(_focusedInMenu(), isTrue);

    await _jumpUntil(tester, 'd00', toEnd: false);
    await _focusTile(tester, find.byType(ServerChoiceTile).at(1));
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    await tester.pump();
    expect(_focusedName(), 'd00');
    expect(_focusedInMenu(), isFalse);

    await _jumpUntil(tester, 'd47', toEnd: true);
    await _focusTile(tester, find.byType(ServerChoiceTile).first);
    final before = _focusedName()!;
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    String? after;
    for (
      var pump = 0;
      pump < 12 && (after == null || after == before);
      pump++
    ) {
      await tester.pump();
      after = _focusedName();
    }
    expect(after, isNotNull);
    expect(after!.compareTo(before), lessThan(0));
    expect(_focusedInMenu(), isFalse);
  });

  testWidgets('Tab and Shift+Tab step onto the stops next to the list', (
    tester,
  ) async {
    final servers = [
      for (var index = 0; index < 48; index++)
        savedServer(index + 1, 'd${index.toString().padLeft(2, '0')}'),
    ];
    await pumpPanelHost(
      tester,
      mode: ShellMode.desktopSimple,
      overrides: homeOverrides(
        vpn: FakeVpnService(),
        groups: [
          ProviderWithServers(provider: manualProvider, servers: servers),
        ],
      ),
    );
    await _show(
      tester,
      (_) => GlitchPanelContent.slivers(
        title: 'Choose a provider',
        focusesField: false,
        onBack: () {},
        slivers: [
          ProviderChoiceBody(
            now: _now,
            onOpen: (_) {},
            onDetails: (_) {},
            onShare: (_) {},
            onSendToTv: (_) {},
            onPicked: () {},
          ),
        ],
      ),
    );
    await tester.enterText(find.byType(EditableText), 'd');
    await tester.pump();
    expect(find.text('d00'), findsOneWidget);
    expect(_searchFocused(tester), isTrue);

    // The order is the search, the rows, Back and Close.
    await _shiftTab(tester);
    expect(_focusInside(tester, _drawerClose), isTrue);
    await _shiftTab(tester);
    expect(_focusInside(tester, _drawerBack), isTrue);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect(_focusInside(tester, _drawerClose), isTrue);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect(_searchFocused(tester), isTrue);

    await _jumpUntil(tester, 'd47', toEnd: true);
    await _retreat(tester);
    expect(find.text('d47'), findsNothing);
    await _focusTile(tester, _drawerClose);
    await _shiftTab(tester);
    expect(_focusInside(tester, _drawerBack), isTrue);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect(_focusInside(tester, _drawerClose), isTrue);
  });

  testWidgets('an arrow key in a row being renamed moves the caret', (
    tester,
  ) async {
    final servers = [
      for (var index = 0; index < 6; index++)
        savedServer(index + 1, 'm${index.toString().padLeft(2, '0')}'),
    ];
    await pumpPanelHost(
      tester,
      mode: ShellMode.desktopSimple,
      overrides: homeOverrides(
        vpn: FakeVpnService(),
        groups: [
          ProviderWithServers(provider: manualProvider, servers: servers),
        ],
      ),
    );
    await _show(
      tester,
      (_) => GlitchPanelContent.slivers(
        title: manualProvider.name,
        focusesField: false,
        slivers: [
          ServerChoiceBody(
            group: ProviderGroupKey(manualProvider.id),
            now: _now,
            onShare: (_) {},
            onSendToTv: (_) {},
            onPicked: () {},
          ),
        ],
      ),
    );
    await _focusTile(tester, find.widgetWithText(ServerChoiceTile, 'm01'));
    await tester.tap(
      find
          .descendant(
            of: find.widgetWithText(ServerChoiceTile, 'm01'),
            matching: find.byType(GlitchOptionsMenu),
          )
          .first,
    );
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text(AppLocale.en.translations.home.rename));
    for (var frame = 0; frame < 6; frame++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    final field = find.descendant(
      of: find.byType(InlineNameField),
      matching: find.byType(EditableText),
    );
    expect(field, findsOneWidget);
    final focus = tester.widget<EditableText>(field).focusNode;
    // The field autofocuses in a screen; this panel's scope holds no focus yet.
    focus.requestFocus();
    await tester.pump();
    expect(focus.hasFocus, isTrue);

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    await tester.pump();
    expect(find.byType(InlineNameField), findsOneWidget);
    expect(focus.hasFocus, isTrue);
  });

  testWidgets('a country head takes the height the lists give it', (
    tester,
  ) async {
    for (final textScale in [1.0, 1.6]) {
      late double given;
      await pumpScreen(
        tester,
        Builder(
          builder: (context) {
            final data = MediaQuery.of(context);
            return MediaQuery(
              data: data.copyWith(textScaler: TextScaler.linear(textScale)),
              child: Builder(
                builder: (context) {
                  given = CountryHead.heightIn(context);
                  return SingleChildScrollView(
                    child: CountryHead(
                      country: CountryServers(
                        code: 'nl',
                        name: 'Netherlands',
                        servers: [savedServer(1, 's1')],
                      ),
                    ),
                  );
                },
              ),
            );
          },
        ),
      );
      expect(
        tester.getSize(find.byType(CountryHead)).height,
        closeTo(given, 0.01),
        reason: 'text scale $textScale',
      );
    }
  });

  testWidgets('K42 arrowing through mixed row heights only scrolls onward', (
    tester,
  ) async {
    const countries = [
      'nl',
      'de',
      'fi',
      'fr',
      'se',
      'no',
      'pl',
      'es',
      'it',
      'pt',
      'gb',
      'us',
    ];
    final servers = [
      for (var country = 0; country < countries.length; country++)
        for (var index = 0; index < 4; index++)
          savedServer(
            country * 4 + index + 1,
            's$country$index',
            countryCode: countries[country],
          ),
    ];
    await pumpPanelHost(
      tester,
      overrides: homeOverrides(
        vpn: FakeVpnService(),
        groups: [
          ProviderWithServers(provider: manualProvider, servers: servers),
        ],
      ),
    );
    await _show(
      tester,
      (_) => GlitchPanelContent.slivers(
        title: 'Choose a provider',
        focusesField: false,
        slivers: [ProviderPickBody(onPicked: () {})],
      ),
    );
    await tester.enterText(find.byType(EditableText), 's');
    await tester.pump();
    expect(find.byType(CountryHead), findsWidgets);
    expect(find.text('s00'), findsOneWidget);

    await _focusTile(tester, find.byType(ServerChoiceTile).first);
    final pixels = <double>[_position(tester).pixels];
    for (var step = 0; step < 24; step++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      for (var pump = 0; pump < 6; pump++) {
        await tester.pump();
      }
      pixels.add(_position(tester).pixels);
      expect(_focusedName(), isNotNull);
    }
    for (var index = 1; index < pixels.length; index++) {
      expect(pixels[index], greaterThanOrEqualTo(pixels[index - 1] - 1));
    }
    expect(pixels.last, greaterThan(pixels.first));
  });

  testWidgets('a key repeat scrolls onward and a search stops the reveal', (
    tester,
  ) async {
    final servers = [
      for (var index = 0; index < 40; index++)
        savedServer(index + 1, 'r${index.toString().padLeft(2, '0')}'),
    ];
    await pumpPanelHost(
      tester,
      overrides: homeOverrides(
        vpn: FakeVpnService(),
        groups: [
          ProviderWithServers(provider: manualProvider, servers: servers),
        ],
      ),
    );
    await _show(
      tester,
      (_) => GlitchPanelContent.slivers(
        title: manualProvider.name,
        focusesField: false,
        slivers: [
          ServerChoiceBody(
            group: ProviderGroupKey(manualProvider.id),
            now: _now,
            onShare: (_) {},
            onSendToTv: (_) {},
            onPicked: () {},
          ),
        ],
      ),
    );
    expect(find.text('r00'), findsOneWidget);

    await _focusTile(tester, find.byType(ServerChoiceTile).last);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.arrowDown);
    for (var repeat = 0; repeat < 16; repeat++) {
      await tester.sendKeyRepeatEvent(LogicalKeyboardKey.arrowDown);
    }
    await tester.sendKeyUpEvent(LogicalKeyboardKey.arrowDown);
    final samples = <double>[];
    for (var pump = 0; pump < 16; pump++) {
      await tester.pump();
      samples.add(_position(tester).pixels);
    }
    expect(tester.takeException(), isNull);
    for (var index = 1; index < samples.length; index++) {
      expect(samples[index], greaterThanOrEqualTo(samples[index - 1] - 1));
    }
    expect(_focusedName(), isNotNull);

    await _jumpUntil(tester, 'r00', toEnd: false);
    await _focusTile(tester, find.byType(ServerChoiceTile).last);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.arrowDown);
    final field = tester.widget<EditableText>(
      find.byType(EditableText, skipOffstage: false),
    );
    field.focusNode.requestFocus();
    FocusManager.instance.applyFocusChangesIfNeeded();
    await tester.pump();
    await tester.pump();
    expect(FocusManager.instance.primaryFocus, field.focusNode);
    expect(_focusedName(), isNull);

    await _jumpUntil(tester, 'r00', toEnd: false);
    final clearSearch =
        tester
            .widget<GlitchSearchField>(
              find.byType(GlitchSearchField, skipOffstage: false),
            )
            .onChanged;
    await _focusTile(tester, find.byType(ServerChoiceTile).last);
    final built = _builtNames(tester);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.arrowDown);
    clearSearch('zzz');
    await tester.pump();
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(find.byType(ServerChoiceTile), findsNothing);
    final name = _focusedName();
    expect(name == null || built.contains(name), isTrue);
  });

  testWidgets('a click after the reveal keeps the focus it moved', (
    tester,
  ) async {
    final servers = _servers();
    await pumpPanelHost(
      tester,
      overrides: homeOverrides(
        vpn: FakeVpnService(),
        groups: [
          ProviderWithServers(provider: manualProvider, servers: servers),
        ],
      ),
    );
    await _show(
      tester,
      (_) => GlitchPanelContent.slivers(
        title: manualProvider.name,
        focusesField: false,
        slivers: [
          ServerChoiceBody(
            group: ProviderGroupKey(manualProvider.id),
            now: _now,
            onShare: (_) {},
            onSendToTv: (_) {},
            onPicked: () {},
          ),
        ],
      ),
    );
    // The last row that is built, off screen in the cache too, so the row
    // after it is not built.
    await _focusTile(
      tester,
      find.byType(ServerChoiceTile, skipOffstage: false).last,
    );
    final origin = _focusedName();
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    for (var pump = 0; pump < 12 && _focusedName() == origin; pump++) {
      await tester.pump();
    }
    final revealed = _focusedName();
    expect(revealed, isNot(origin));

    // A click in the frame after the reveal lands on a row that is not the
    // revealed one.
    final clicked = find.byWidgetPredicate(
      (widget) =>
          widget is ServerChoiceTile &&
          widget.server.name != revealed &&
          widget.server.name != origin,
    );
    await _focusTile(tester, clicked.first);
    final stayed = _focusedName();
    await tester.pump();
    await tester.pump();
    expect(stayed, isNot(revealed));
    expect(_focusedName(), stayed);
  });

  testWidgets('a row keeps its state when the list reorders', (tester) async {
    final alpha = savedServer(1, 'Alpha').copyWith(lastPingMs: const Value(10));
    final beta = savedServer(2, 'Beta').copyWith(lastPingMs: const Value(20));
    final groups = StreamController<List<ProviderWithServers>>();
    addTearDown(groups.close);
    groups.add([
      ProviderWithServers(provider: manualProvider, servers: [alpha, beta]),
    ]);
    await pumpPanelHost(
      tester,
      overrides: homeOverrides(
        vpn: FakeVpnService(),
        groupsStream: groups.stream,
      ),
    );
    await _show(
      tester,
      (_) => GlitchPanelContent.slivers(
        title: manualProvider.name,
        focusesField: false,
        slivers: [
          ServerChoiceBody(
            group: ProviderGroupKey(manualProvider.id),
            now: _now,
            onShare: (_) {},
            onSendToTv: (_) {},
            onPicked: () {},
          ),
        ],
      ),
    );
    await tester.pump();
    final tile = find.widgetWithText(ServerChoiceTile, 'Alpha');
    final state = tester.state(tile);

    groups.add([
      ProviderWithServers(
        provider: manualProvider,
        servers: [alpha.copyWith(lastPingMs: const Value(30)), beta],
      ),
    ]);
    await tester.pump();

    expect(
      tester.getTopLeft(find.text('Beta')).dy,
      lessThan(tester.getTopLeft(find.text('Alpha')).dy),
    );
    expect(
      tester.state(find.widgetWithText(ServerChoiceTile, 'Alpha')),
      same(state),
    );
  });
}

Future<void> _pumpChoice(WidgetTester tester) => pumpPanelHost(
  tester,
  overrides: homeOverrides(
    vpn: FakeVpnService(),
    groups: [
      ProviderWithServers(provider: manualProvider, servers: _servers()),
    ],
  ),
);

Future<void> _show(WidgetTester tester, GlitchPanelBuilder builder) async {
  await showPanelOverHost(tester, settle: false, builder: builder);
  await tester.pump();
}

Future<void> _search(WidgetTester tester) async {
  await tester.enterText(find.byType(EditableText), 'n');
  await tester.pump();
  expect(find.text('n0000'), findsOneWidget);
}

void _expectInView(WidgetTester tester) {
  expectRowsFitTheViewport(
    tester,
    rows: find.byType(ServerChoiceTile),
    total: _count,
    strideOf:
        (row) =>
            (row.renderObject! as RenderBox).size.height +
            row.tokens.metrics.listGap,
  );
}

Set<String> _builtNames(WidgetTester tester) => {
  for (final element in find.byType(ServerChoiceTile).evaluate())
    (element.widget as ServerChoiceTile).server.name,
};

ScrollPosition _position(WidgetTester tester) =>
    scrollPositionOf(tester, find.byType(ServerChoiceTile));

Future<void> _scrollToEnd(WidgetTester tester) =>
    jumpUntilVisible(tester, _position(tester), 'n3999');

Future<void> _retreatAndReach(WidgetTester tester, String name) async {
  final element = tester.element(find.byType(ServerChoiceTile).first);
  final viewport =
      element.findAncestorRenderObjectOfType<RenderViewportBase>()!;
  final position = _position(tester);
  final retreat = cacheSpan(viewport);
  position.jumpTo(
    (position.maxScrollExtent - retreat).clamp(0.0, position.maxScrollExtent),
  );
  await tester.pump();
  expect(find.text(name), findsNothing);

  await _focusTile(tester, find.byType(ServerChoiceTile).last);
  String? focused;
  for (var step = 0; step < 50 && focused != name; step++) {
    focused = await _arrowDown(tester);
  }
  expect(focused, name);
}

Future<void> _focusTile(WidgetTester tester, Finder tile) =>
    focusInside(tester, tile);

Future<String?> _arrowDown(WidgetTester tester) async {
  final before = _focusedName();
  await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
  String? name = before;
  for (var pump = 0; pump < 12 && (name == null || name == before); pump++) {
    await tester.pump();
    name = _focusedName();
  }
  return name;
}

String? _focusedName() {
  final context = FocusManager.instance.primaryFocus?.context;
  if (context == null) return null;
  ServerChoiceTile? tile;
  context.visitAncestorElements((element) {
    final widget = element.widget;
    if (widget is ServerChoiceTile) {
      tile = widget;
      return false;
    }
    return true;
  });
  return tile?.server.name;
}

Finder get _drawerClose => find.descendant(
  of: find.byType(GlitchDrawer),
  matching: find.bySemanticsLabel('Close'),
);

Finder get _drawerBack => find.descendant(
  of: find.byType(GlitchDrawer),
  matching: find.bySemanticsLabel('Back'),
);

bool _searchFocused(WidgetTester tester) {
  final context = FocusManager.instance.primaryFocus?.context;
  if (context == null) return false;
  return context.findAncestorWidgetOfExactType<GlitchSearchField>() != null;
}

bool _focusedInMenu() {
  final context = FocusManager.instance.primaryFocus?.context;
  if (context == null) return false;
  var found = false;
  context.visitAncestorElements((element) {
    if (element.widget is GlitchOptionsMenu) {
      found = true;
      return false;
    }
    return true;
  });
  return found;
}

bool _focusInside(WidgetTester tester, Finder finder) {
  if (finder.evaluate().isEmpty) return false;
  final target = tester.element(finder);
  final context = FocusManager.instance.primaryFocus?.context;
  if (context == null) return false;
  if (context == target) return true;
  var found = false;
  context.visitAncestorElements((element) {
    if (element == target) {
      found = true;
      return false;
    }
    return true;
  });
  return found;
}

Future<void> _shiftTab(WidgetTester tester) => shiftTab(tester);

Future<void> _jumpUntil(
  WidgetTester tester,
  String name, {
  required bool toEnd,
}) async {
  await jumpUntilVisible(tester, _position(tester), name, toEnd: toEnd);
  expect(find.text(name), findsOneWidget);
}

Future<void> _retreat(WidgetTester tester) async {
  final element = tester.element(find.byType(ServerChoiceTile).first);
  final viewport =
      element.findAncestorRenderObjectOfType<RenderViewportBase>()!;
  final position = _position(tester);
  final retreat = cacheSpan(viewport);
  position.jumpTo(
    (position.maxScrollExtent - retreat).clamp(0.0, position.maxScrollExtent),
  );
  await tester.pump();
}
