// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';
import 'dart:ui' show Tristate;

import 'package:flutter/gestures.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/result.dart';
import 'package:glitch/core/ui/choice_rows.dart';
import 'package:glitch/core/ui/country_flag.dart';
import 'package:glitch/core/ui/glitch_focus_group.dart';
import 'package:glitch/data/data_providers.dart';
import 'package:glitch/data/repositories/active_connection.dart';
import 'package:glitch/data/repositories/config_repository.dart';
import 'package:glitch/data/repositories/repository_failure.dart';
import 'package:glitch/data/repositories/server_group.dart';
import 'package:glitch/data/repositories/server_selection.dart';
import 'package:glitch/data/repositories/settings_repository.dart';
import 'package:glitch/features/home/application/home_notifier.dart';
import 'package:glitch/features/home/presentation/ping_all_button.dart';
import 'package:glitch/features/home/presentation/servers_table.dart';
import 'package:glitch/i18n/translations.g.dart';

import '../../support/advanced_home_harness.dart';
import '../../support/fake_vpn_service.dart';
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
    final store = await _pump(tester);
    final top = _top(tester);
    await _scrollTo(tester, _headTop(tester, 'Alpha') - top + 500);

    await tester.tap(find.text('Alpha'));
    await pumpFrames(tester);
    expect(store.folds, [(_alpha, true)]);
    expect(_headTop(tester, 'Alpha'), top);
    expect(_headTop(tester, 'Beta'), top + _headHeight + _groupsGap);

    await tester.tap(find.text('Alpha'));
    await pumpFrames(tester);
    expect(store.folds.last, (_alpha, false));
    expect(_headTop(tester, 'Alpha'), top);
    expect(_rowTop(tester, 'a00'), top + _headHeight);
  });

  testWidgets('the last provider folded where it holds leaves the table at its '
      'end, with no room under it', (tester) async {
    final store = await _pump(tester);
    final position = _position(tester);
    await _scrollTo(tester, position.maxScrollExtent);
    await tester.tap(find.text('Beta'));
    await pumpFrames(tester);

    expect(store.folds, [(_beta, true)]);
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

    // Back over the same edge, onto the last control of the row.
    await _press(tester, LogicalKeyboardKey.tab, shift: true);
    expect(_focusedIn(tester), 'Alpha');
    expect(_inside<MenuSlot>(), isTrue);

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

  testWidgets('Tab and Right bring back a row that is half pushed out', (
    tester,
  ) async {
    await _pump(tester);
    final top = _top(tester);
    final pushed =
        _headTop(tester, 'Alpha') - top + 40 * _rowHeight + _headHeight - 3;
    for (final key in [LogicalKeyboardKey.tab, LogicalKeyboardKey.arrowRight]) {
      await _scrollTo(tester, pushed - 200);
      await focusInside(tester, find.text('Alpha'), deepest: true);
      final fold = FocusManager.instance.primaryFocus;
      await _scrollTo(tester, pushed);
      expect(_headTop(tester, 'Alpha'), top + 3 - _headHeight);

      await _press(tester, key);
      expect(_focusedIn(tester), 'Alpha');
      expect(FocusManager.instance.primaryFocus, isNot(fold));
      expect(_headTop(tester, 'Alpha'), top, reason: '$key');
    }
  });

  testWidgets('what is left of a row that is pushed out still answers', (
    tester,
  ) async {
    final store = await _pump(tester);
    final top = _top(tester);
    final place = _headTop(tester, 'Alpha') - top;
    await _scrollTo(tester, place + 40 * _rowHeight + 10);
    expect(_headTop(tester, 'Alpha'), top - 10);

    Finder inAlpha(Finder control) =>
        find.descendant(of: _rowOf('Alpha'), matching: control);
    await tester.tap(inAlpha(find.text(_labels.serverSelection.auto.chip)));
    await pumpFrames(tester);
    expect(
      advancedHomeContainer(tester).read(homeControllerProvider).selection,
      const SelectedBalancer(ProviderGroupKey(_alpha)),
    );

    await tester.tap(inAlpha(find.byType(MenuSlot)));
    await pumpFrames(tester);
    expect(find.text(_labels.home.delete), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await pumpFrames(tester);

    await tester.tap(find.text('Alpha'));
    await pumpFrames(tester);
    expect(store.folds, [(_alpha, true)]);
  });

  testWidgets(
    'Enter folds a held row and opens it, and the focus stays on it',
    (tester) async {
      final store = await _pump(tester);
      await _scrollTo(tester, _headTop(tester, 'Alpha') - _top(tester) + 500);
      await focusInside(tester, find.text('Alpha'), deepest: true);
      final focused = FocusManager.instance.primaryFocus;

      await _press(tester, LogicalKeyboardKey.enter);
      expect(store.folds, [(_alpha, true)]);
      expect(FocusManager.instance.primaryFocus, focused);
      expect(_headTop(tester, 'Alpha'), _top(tester));

      await _press(tester, LogicalKeyboardKey.enter);
      expect(store.folds.last, (_alpha, false));
      expect(FocusManager.instance.primaryFocus, focused);

      // Scrolled out of sight, the row still has the focus.
      await _scrollTo(tester, _position(tester).maxScrollExtent);
      expect(FocusManager.instance.primaryFocus, focused);
    },
  );

  testWidgets('Shift+Tab from the held first row of a search goes to the '
      'control before the table', (tester) async {
    await _pump(tester);
    await _type(tester, 'a');
    await _scrollTo(tester, 400);
    expect(_headTop(tester, 'Alpha'), _top(tester));
    await focusInside(tester, find.text('Alpha'), deepest: true);

    await _press(tester, LogicalKeyboardKey.tab, shift: true);
    final context = FocusManager.instance.primaryFocus!.context!;
    final before = context.findAncestorWidgetOfExactType<PingAllButton>();
    expect(before?.everyProvider, isTrue);
  });

  testWidgets('a provider folded among the results folds there only, and the '
      'end of the search gives back what was stored', (tester) async {
    final store = await _pump(tester, folded: {_beta});
    await _type(tester, 'a');
    await _scrollTo(tester, 400);

    await tester.tap(find.text('Alpha'));
    await pumpFrames(tester);
    expect(_headTop(tester, 'Alpha'), _top(tester));
    expect(_headTop(tester, 'Beta'), _top(tester) + _headHeight + _groupsGap);
    expect(find.text('ba00'), findsOneWidget);
    await tester.tap(find.text('Beta'));
    await pumpFrames(tester);
    expect(find.text('ba00'), findsNothing);

    await tester.tap(find.text('Alpha'));
    await pumpFrames(tester);
    expect(find.text('a00'), findsOneWidget);

    await _type(tester, '');
    expect(store.folds, isEmpty);
    expect(find.text('a00'), findsOneWidget);
    await _scrollTo(tester, _position(tester).maxScrollExtent);
    expect(find.text('Beta'), findsOneWidget);
    expect(find.text('ba39'), findsNothing);
  });

  testWidgets('another query starts at its first result', (tester) async {
    await _pump(tester);
    await _scrollTo(tester, 1500);
    await _type(tester, 'a1');
    expect(_position(tester).pixels, 0);
    expect(find.text('a10').hitTestable(), findsOneWidget);

    await tester.tap(find.text('Alpha'));
    await pumpFrames(tester);
    expect(find.text('a10'), findsNothing);
    await _type(tester, 'a10');
    expect(find.text('a10').hitTestable(), findsNWidgets(2));
  });

  testWidgets('fifty providers build and lay out the rows near the view', (
    tester,
  ) async {
    await _pump(
      tester,
      groups: [
        for (var id = 10; id < 60; id++)
          ProviderWithServers(
            provider: subscriptionProvider(id, 'P$id'),
            servers: [
              for (var index = 0; index < 6; index++)
                savedServer(id * 100 + index, 's$id$index', providerId: id),
            ],
          ),
      ],
    );
    final heads = find.byWidgetPredicate(
      (widget) =>
          widget is Text && RegExp(r'^P\d\d$').hasMatch(widget.data ?? ''),
      skipOffstage: false,
    );
    // A provider takes 240: the view, its cache and the held row.
    final most = ((tester.getSize(_scrollView).height + 500) / 240).ceil() + 2;
    final end = _position(tester).maxScrollExtent;
    for (final part in [0.0, 0.3, 0.7, 1.0]) {
      await _scrollTo(tester, end * part);
      expect(heads.evaluate().length, inInclusiveRange(2, most));
    }

    await _scrollTo(tester, 5000);
    final built = heads.evaluate().toSet();
    final widgets = [for (final head in built) head.widget];
    await _scrollTo(tester, 5001);
    expect([for (final head in built) head.widget], widgets);
    expect(heads.evaluate().toSet(), built);
  });

  testWidgets('a screen reader hears a provider folded or open, and Automatic '
      'on', (tester) async {
    final semantics = tester.ensureSemantics();
    await _pump(tester);
    SemanticsNode node(String label) =>
        find.semantics
            .byPredicate((node) => node.label.contains(label))
            .evaluate()
            .first;
    expect(node('Alpha').flagsCollection.isExpanded, Tristate.isTrue);
    await tester.tap(find.text('Alpha'));
    await pumpFrames(tester);
    expect(node('Alpha').flagsCollection.isExpanded, Tristate.isFalse);

    final chip = _labels.serverSelection.auto.chip;
    Iterable<Tristate> chips() => [
      for (final node
          in find.semantics
              .byPredicate((node) => node.label == chip)
              .evaluate())
        node.flagsCollection.isSelected,
    ];
    expect(chips(), everyElement(Tristate.isFalse));
    await tester.tap(
      find.descendant(of: _rowOf('Alpha'), matching: find.text(chip)),
    );
    await pumpFrames(tester);
    expect(chips().where((state) => state == Tristate.isTrue), hasLength(1));
    semantics.dispose();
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

/// Takes each fold as the app's own store does, and gives it back to the table.
class _FoldStore extends ConfigRepository {
  _FoldStore(super.db, super.active, this._groups);

  List<ProviderWithServers> _groups;
  final folds = <(int, bool)>[];
  final _changes = StreamController<List<ProviderWithServers>>();

  Stream<List<ProviderWithServers>> get changes => _changes.stream;

  void close() => unawaited(_changes.close());

  void show() => _changes.add(_groups);

  @override
  Future<Result<void, RepositoryFailure>> setProviderFolded(
    int providerId,
    bool folded,
  ) async {
    folds.add((providerId, folded));
    _groups = [
      for (final group in _groups)
        group.provider.id == providerId
            ? ProviderWithServers(
              provider: group.provider.copyWith(folded: folded),
              servers: group.servers,
            )
            : group,
    ];
    show();
    return const Ok(null);
  }
}

Future<_FoldStore> _pump(
  WidgetTester tester, {
  Set<int> folded = const {},
  List<ProviderWithServers>? groups,
}) async {
  final db = inMemoryStore();
  final store = _FoldStore(
    db,
    ActiveConnection(FakeVpnService(), SettingsRepository(db)),
    groups ?? _groups(folded: folded),
  )..show();
  addTearDown(store.close);
  await pumpAdvancedHome(
    tester,
    db: db,
    groups: const [],
    groupsStream: store.changes,
    extra: [configRepositoryProvider.overrideWithValue(store)],
  );
  await pumpFrames(tester);
  return store;
}

Future<void> _type(WidgetTester tester, String query) async {
  await tester.enterText(find.byType(EditableText), query);
  await pumpFrames(tester);
}

/// The line of the provider called [name].
Finder _rowOf(String name) =>
    find
        .ancestor(of: find.text(name), matching: find.byType(GlitchFocusGroup))
        .first;

/// Whether the focus is in a [T].
bool _inside<T extends Widget>() =>
    FocusManager.instance.primaryFocus!.context!
        .findAncestorWidgetOfExactType<T>() !=
    null;

final _labels = AppLocale.en.translations;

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
