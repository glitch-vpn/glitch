// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/ui/country_flag.dart';
import 'package:glitch/core/ui/glitch_search_field.dart';
import 'package:glitch/data/repositories/config_repository.dart';
import 'package:glitch/features/home/application/home_notifier.dart';
import 'package:glitch/features/home/presentation/servers_table.dart';

import '../../support/advanced_home_harness.dart';
import '../../support/fixtures.dart';
import '../../support/home_harness.dart';
import '../../support/lazy_list_rows.dart';
import '../../support/pump_screen.dart';

// Goldens show where a held head stands; what it does there, and what the
// keyboard and a screen reader find, they cannot.

const _alpha = 2;
const _beta = 3;
const _headHeight = 40.0;
const _rowHeight = 32.0;
const _groupsGap = 8.0;

void main() {
  setUpAll(loadAppFonts);

  testWidgets("a provider's row holds under the columns' names while its "
      'servers scroll, and the next one pushes it out', (tester) async {
    await _pump(tester);
    final top = _top(tester);
    final alphaPlace = _headTop(tester, 'Alpha') - top;

    for (final into in [1.0, 100.0, 700.0]) {
      await _scrollTo(tester, alphaPlace + into);
      expect(_headTop(tester, 'Alpha'), top, reason: '$into into Alpha');
      expect(find.text('Alpha'), findsOneWidget);
    }

    final betaPlace = alphaPlace + _headHeight + 40 * _rowHeight + _groupsGap;
    await _scrollTo(tester, betaPlace - _headHeight);
    expect(_headTop(tester, 'Beta'), top + _headHeight);
    expect(_headTop(tester, 'Alpha'), top - _groupsGap);

    await _scrollTo(tester, betaPlace + 5);
    expect(_headTop(tester, 'Beta'), top);
    expect(_headTop(tester, 'Alpha'), lessThanOrEqualTo(top - _headHeight));
  });

  testWidgets('folded where it holds, a provider stays under the pointer with '
      'the next one after it, and opens again from its first server', (
    tester,
  ) async {
    final groups = await _pump(tester);
    final top = _top(tester);
    await _scrollTo(tester, _headTop(tester, 'Alpha') - top + 500);

    await tester.tap(find.text('Alpha'));
    groups.add(_groups(folded: {_alpha}));
    await pumpFrames(tester);
    expect(_headTop(tester, 'Alpha'), top);
    expect(_headTop(tester, 'Beta'), top + _headHeight + _groupsGap);

    await tester.tap(find.text('Alpha'));
    groups.add(_groups());
    await pumpFrames(tester);
    expect(_headTop(tester, 'Alpha'), top);
    expect(_rowTop(tester, 'a00'), top + _headHeight);
  });

  testWidgets('the last provider folded where it holds leaves the table at its '
      'end, with no room under it', (tester) async {
    final groups = await _pump(tester);
    final position = _position(tester);
    await _scrollTo(tester, position.maxScrollExtent);
    await tester.tap(find.text('Beta'));
    groups.add(_groups(folded: {_beta}));
    await tester.pump();
    await tester.pump();

    expect(position.pixels, position.maxScrollExtent);
    expect(position.pixels, greaterThan(0));
    expect(find.text('Beta').hitTestable(), findsOneWidget);
  });

  testWidgets('the wheel over a held row scrolls the table, and a press on it '
      'never reaches the server behind', (tester) async {
    await _pump(tester);
    final top = _top(tester);
    await _scrollTo(tester, _headTop(tester, 'Alpha') - top + 500);
    final label = tester.getRect(find.text('Alpha'));
    final onRule = Offset(
      tester.getRect(find.byType(ServersTable)).center.dx,
      label.center.dy,
    );
    final container = advancedHomeContainer(tester);
    final chosen = container.read(homeControllerProvider);

    await tester.tapAt(onRule);
    await tester.pump();
    expect(container.read(homeControllerProvider), chosen);

    final mouse = TestPointer(1, PointerDeviceKind.mouse)..hover(onRule);
    final before = _position(tester).pixels;
    await tester.sendEventToBinding(mouse.scroll(const Offset(0, 60)));
    await tester.pump();
    expect(_position(tester).pixels, before + 60);
  });

  testWidgets('the keyboard finds a held row once, before its servers, and no '
      'focused server stands behind it', (tester) async {
    await _pump(tester);
    final top = _top(tester);
    await _scrollTo(tester, _headTop(tester, 'Alpha') - top + 500);

    await focusInside(tester, find.text('Alpha'), deepest: true);
    expect(_focusedIn(tester), 'Alpha');
    var steps = 0;
    while (_focusedIn(tester) == 'Alpha' && steps++ < 10) {
      expect(_headTop(tester, 'Alpha'), top);
      await _press(tester, LogicalKeyboardKey.tab);
    }
    expect(steps, greaterThan(2), reason: 'each control of the row is a stop');
    expect(_focusedIn(tester), 'a00');
    expect(_rowTop(tester, 'a00'), greaterThanOrEqualTo(top + _headHeight));

    // Up the servers from the middle of the group, each clear of the head.
    await _scrollTo(tester, _position(tester).pixels + 600);
    final first = [
      for (var index = 0; index < 40; index++) _server('a', index),
    ].firstWhere(
      (name) =>
          find.text(name).evaluate().isNotEmpty &&
          _rowTop(tester, name) >= top + _headHeight,
    );
    await focusInside(tester, _flagOf(first), deepest: true);
    final seen = <String?>[];
    for (var step = 0; step < 60 && _focusedIn(tester) != 'Alpha'; step++) {
      await _press(tester, LogicalKeyboardKey.arrowUp);
      final focused = _focusedIn(tester);
      seen.add(focused);
      if (focused != 'Alpha') {
        expect(
          _rowTop(tester, focused!),
          greaterThanOrEqualTo(top + _headHeight - 0.5),
          reason: focused,
        );
      }
    }
    expect(seen.last, 'Alpha');
    expect(seen.length, int.parse(first.substring(1)) + 1);
  });

  testWidgets('Right walks the controls of a held row, past the servers behind '
      'it', (tester) async {
    await _pump(tester);
    await _scrollTo(tester, _headTop(tester, 'Alpha') - _top(tester) + 500);
    await focusInside(tester, find.text('Alpha'), deepest: true);
    final stops = <FocusNode>{};
    for (var step = 0; step < 8; step++) {
      stops.add(FocusManager.instance.primaryFocus!);
      await _press(tester, LogicalKeyboardKey.arrowRight);
      expect(_focusedIn(tester), 'Alpha');
    }
    expect(stops.length, greaterThan(2));
  });

  testWidgets('a focused row keeps the focus while it is held, folded and let '
      'go', (tester) async {
    final groups = await _pump(tester);
    final top = _top(tester);
    final place = _headTop(tester, 'Alpha') - top;
    await focusInside(tester, find.text('Alpha'), deepest: true);
    final focused = FocusManager.instance.primaryFocus;
    await _scrollTo(tester, place + 500);
    groups.add(_groups(folded: {_alpha}));
    await pumpFrames(tester);
    expect(FocusManager.instance.primaryFocus, focused);
    groups.add(_groups());
    await pumpFrames(tester);
    await _scrollTo(tester, _position(tester).maxScrollExtent);
    expect(FocusManager.instance.primaryFocus, focused);
  });

  testWidgets('Shift+Tab from the held first row of a search goes to the '
      'search', (tester) async {
    await _pump(tester);
    await tester.enterText(find.byType(EditableText), 'a');
    await tester.pump(const Duration(milliseconds: 50));
    await _scrollTo(tester, 400);
    expect(_headTop(tester, 'Alpha'), _top(tester));
    await focusInside(tester, find.text('Alpha'), deepest: true);

    await _press(tester, LogicalKeyboardKey.tab, shift: true);
    final context = FocusManager.instance.primaryFocus!.context!;
    // The ping and the refresh of every provider stand between the two.
    expect(context.findAncestorWidgetOfExactType<CustomScrollView>(), isNull);
    expect(context.findAncestorWidgetOfExactType<ServersTable>(), isNotNull);
    expect(find.byType(GlitchSearchField), findsOneWidget);
  });

  testWidgets('a screen reader finds one row of a provider, and the servers '
      'behind it hidden', (tester) async {
    final semantics = tester.ensureSemantics();
    await _pump(tester);
    await _scrollTo(tester, _headTop(tester, 'Alpha') - _top(tester) + 512);

    final nodes = find.semantics.byPredicate(
      (node) => node.label.contains('Alpha'),
    );
    expect(nodes.evaluate(), hasLength(1));
    expect(nodes.evaluate().single.flagsCollection.isHidden, isFalse);

    // 512 is sixteen lines, less the row's own 40: a14 is the last line that
    // stands wholly behind it.
    for (final (name, hidden) in [('a14', true), ('a17', false)]) {
      final row =
          find.semantics
              .byPredicate((node) => node.label.contains(name))
              .evaluate()
              .first;
      expect(row.flagsCollection.isHidden, hidden, reason: name);
    }
    semantics.dispose();
  });
}

String _server(String prefix, int index) =>
    '$prefix${index.toString().padLeft(2, '0')}';

List<ProviderWithServers> _groups({Set<int> folded = const {}}) => [
  ProviderWithServers(
    provider: manualProvider,
    servers: [savedServer(1, 'own1'), savedServer(2, 'own2')],
  ),
  for (final (id, name, prefix) in [
    (_alpha, 'Alpha', 'a'),
    (_beta, 'Beta', 'ba'),
  ])
    ProviderWithServers(
      provider: subscriptionProvider(id, name, folded: folded.contains(id)),
      servers: [
        for (var index = 0; index < 40; index++)
          savedServer(id * 100 + index, _server(prefix, index), providerId: id),
      ],
    ),
];

Future<StreamController<List<ProviderWithServers>>> _pump(
  WidgetTester tester,
) async {
  final groups = StreamController<List<ProviderWithServers>>();
  addTearDown(groups.close);
  groups.add(_groups());
  await pumpAdvancedHome(
    tester,
    db: inMemoryStore(),
    groups: const [],
    groupsStream: groups.stream,
  );
  await pumpFrames(tester);
  return groups;
}

Finder get _scrollView => find.descendant(
  of: find.byType(ServersTable),
  matching: find.byType(CustomScrollView),
);

double _top(WidgetTester tester) => tester.getTopLeft(_scrollView).dy;

ScrollPosition _position(WidgetTester tester) =>
    tester
        .state<ScrollableState>(
          find.descendant(of: _scrollView, matching: find.byType(Scrollable)),
        )
        .position;

Future<void> _scrollTo(WidgetTester tester, double offset) async {
  _position(tester).jumpTo(offset);
  await tester.pump();
  expect(_position(tester).pixels, offset);
}

/// The top of the provider's row, whose name stands in its middle.
double _headTop(WidgetTester tester, String name) =>
    tester.getCenter(find.text(name, skipOffstage: false)).dy - _headHeight / 2;

Finder _flagOf(String server) => find.descendant(
  of:
      find
          .ancestor(
            of: find.text(server, skipOffstage: false),
            matching: find.byType(Row),
          )
          .first,
  matching: find.byType(CountryFlag),
);

double _rowTop(WidgetTester tester, String server) =>
    tester.getCenter(find.text(server, skipOffstage: false)).dy -
    _rowHeight / 2;

/// The provider or the server whose line holds the focus.
String? _focusedIn(WidgetTester tester) {
  final focused = FocusManager.instance.primaryFocus!.context! as Element;
  final name = RegExp(r'^(Alpha|Beta|b?a\d\d|own\d)$');
  String? inside(Element root) {
    String? found;
    void visit(Element element) {
      if (found != null) return;
      if (element.widget case Text(:final data?) when name.hasMatch(data)) {
        found = data;
        return;
      }
      element.visitChildren(visit);
    }

    visit(root);
    return found;
  }

  var found = inside(focused);
  if (found == null) {
    focused.visitAncestorElements((element) {
      found = inside(element);
      return found == null;
    });
  }
  return found;
}

Future<void> _press(
  WidgetTester tester,
  LogicalKeyboardKey key, {
  bool shift = false,
}) async {
  if (shift) await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
  await tester.sendKeyEvent(key);
  if (shift) await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
  for (var frame = 0; frame < 6; frame++) {
    await tester.pump(const Duration(milliseconds: 20));
  }
}
