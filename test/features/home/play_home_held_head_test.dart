// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/ui/choice_rows.dart';
import 'package:glitch/data/db/tables.dart';
import 'package:glitch/data/repositories/config_repository.dart';
import 'package:glitch/data/repositories/server_group.dart';
import 'package:glitch/data/repositories/server_selection.dart';
import 'package:glitch/features/home/application/home_notifier.dart';
import 'package:glitch/features/home/presentation/country_server_list.dart';
import 'package:glitch/features/home/presentation/country_strip.dart';
import 'package:glitch/features/home/presentation/open_provider_tile.dart';
import 'package:glitch/features/home/presentation/play_status_head.dart';
import 'package:glitch/features/home/presentation/provider_servers.dart';
import 'package:glitch/i18n/translations.g.dart';

import '../../support/fixtures.dart';
import '../../support/home_harness.dart';
import '../../support/lazy_list_rows.dart';
import '../../support/no_servers_store.dart';
import '../../support/play_home_harness.dart';
import '../../support/pump_screen.dart';
import '../../support/small_phone.dart';
import '../../support/tv_harness.dart' show glitchWithServers, homeGroups;

// What of the List home's head stays over the servers while they scroll (K42),
// by the room left for them.

const _bars = FakeViewPadding(top: 24, bottom: 24);
const _header = 24.0 + 56;

const _roomForFour = Size(360, 780);
const _roomForThree = Size(360, 640);
const _roomForTwo = Size(360, 540);

final _state = find.byType(PlayStatusHead);
final _block = find.byType(ProviderTopBlock);
final _strip = find.byType(CountryStrip);

ScrollPosition _list(WidgetTester tester) =>
    tester
        .state<ScrollableState>(
          find
              .descendant(
                of: find.byType(RefreshIndicator),
                matching: find.byType(Scrollable),
              )
              .first,
        )
        .position;

Future<void> _pump(
  WidgetTester tester,
  Size size, {
  bool connected = false,
}) async {
  useSystemBars(tester, _bars);
  await pumpPlayHome(
    tester,
    size: size,
    connected: connected,
    groups: homeGroups(long: true),
  );
}

/// The keyboard over the page's foot, or gone at 0, as Android reports it.
Future<void> _setKeyboard(WidgetTester tester, double height) async {
  tester.view
    ..viewInsets = FakeViewPadding(bottom: height)
    ..padding = height == 0 ? _bars : FakeViewPadding(top: _bars.top);
  await pumpFrames(tester);
}

Future<void> _scrollTo(WidgetTester tester, double offset) async {
  _list(tester).jumpTo(offset);
  await pumpFrames(tester);
}

/// Draws the one frame a change of the window brings.
Future<void> _resizeInOneFrame(WidgetTester tester, Size size) async {
  tester.view.physicalSize = size * tester.view.devicePixelRatio;
  await tester.pump();
}

Future<void> _resize(WidgetTester tester, Size size) async {
  tester.view.physicalSize = size * tester.view.devicePixelRatio;
  await pumpFrames(tester);
}

/// What is on screen of the head, under the header.
({bool state, bool block, bool strip}) _shown(WidgetTester tester) {
  bool shown(Finder finder) =>
      finder.evaluate().isNotEmpty && tester.getTopLeft(finder).dy >= _header;
  return (state: shown(_state), block: shown(_block), strip: shown(_strip));
}

/// The server whose row stands first under what stays.
String _firstServer(WidgetTester tester, double under) {
  final names = {
    for (final group in homeGroups(long: true))
      for (final server in group.servers) server.name,
  };
  final rows = [
    for (final element in find.byType(Text).evaluate())
      if (element.widget case Text(:final data?) when names.contains(data))
        (name: data, top: tester.getTopLeft(find.byWidget(element.widget)).dy),
  ]..sort((a, b) => a.top.compareTo(b.top));
  return rows.firstWhere((row) => row.top > under).name;
}

double _foot(WidgetTester tester) => tester.getBottomLeft(_strip).dy + 4;

double _topOf(WidgetTester tester, String server) =>
    tester.getTopLeft(find.text(server)).dy;

/// Example VPN's servers, 60 of them by fives, in the order of [ids]: the ping
/// ranks them, and each keeps its country.
ProviderWithServers _provider(
  List<int> ids, {
  int id = 2,
  String name = 'Example VPN',
  int first = 0,
}) => ProviderWithServers(
  provider: subscriptionProvider(id, name, lastUsedAt: DateTime(2026, 7, 19)),
  servers: [
    for (final (rank, server) in ids.indexed)
      savedServer(
        first + server,
        '$name $server',
        providerId: id,
        countryCode: _countries[(server - 1) ~/ 10],
      ).copyWith(
        rawLink: xrayCarriedLink('vless', 'node-$id-$server'),
        lastPingMs: Value(40 + rank),
      ),
  ],
);

const _countries = ['nl', 'de', 'fi', 'pl', 'se', 'fr'];
final _sixty = [for (var id = 1; id <= 60; id++) id];

/// Pumps Example VPN's servers and answers how to change them.
Future<Future<void> Function(List<int> ids)> _pumpChanging(
  WidgetTester tester,
  Size size,
) async {
  useSystemBars(tester, _bars);
  final groups = StreamController<List<ProviderWithServers>>();
  addTearDown(groups.close);
  groups.add([_provider(_sixty)]);
  await pumpPlayHome(
    tester,
    size: size,
    groups: [_provider(_sixty)],
    groupsStream: groups.stream,
    selection: const SelectedServer(1),
  );
  return (ids) async {
    groups.add([_provider(ids)]);
    await pumpFrames(tester);
  };
}

void main() {
  setUpAll(() async {
    await loadAppFonts();
    await preloadFlags(const ['nl', 'de', 'fi', 'pl', 'se', 'fr']);
  });

  for (final (size, room, held) in [
    (_roomForFour, 'four servers', (state: true, block: true, strip: true)),
    (_roomForThree, 'three servers', (state: false, block: true, strip: true)),
    (_roomForTwo, 'two servers', (state: false, block: false, strip: false)),
  ]) {
    testWidgets('a room for $room holds $held', (tester) async {
      await _pump(tester, size);
      expect(_shown(tester), (state: true, block: true, strip: true));

      await _scrollTo(tester, 500);

      expect(_shown(tester), held);
      expect(
        find.byType(ProviderAutoRow).hitTestable(),
        findsNothing,
        reason: 'Auto goes with the list',
      );
    });
  }

  testWidgets('a larger text gives up the state sooner', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 1.5;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await _pump(tester, _roomForFour);

    await _scrollTo(tester, 500);

    expect(_shown(tester), (state: false, block: true, strip: true));
  });

  for (final size in [_roomForFour, _roomForThree]) {
    testWidgets('a country is brought under what stays, $size', (tester) async {
      await _pump(tester, size);

      await tester.tap(find.text('Germany'));
      await pumpFrames(tester, frames: 12);

      final head = find.byWidgetPredicate(
        (widget) => widget is CountryHead && widget.country.code == 'de',
      );
      expect(tester.getTopLeft(head).dy, closeTo(_foot(tester), 1));
    });
  }

  testWidgets('the country lit follows the list', (tester) async {
    await _pump(tester, _roomForThree);
    ValueNotifier<String?> lit() =>
        tester.widget<CountryStrip>(_strip).inView as ValueNotifier<String?>;

    await tester.tap(find.text('Germany'));
    await pumpFrames(tester, frames: 12);
    final germany = _list(tester).pixels;

    await tester.drag(find.text('Berlin 1'), const Offset(0, 40));
    await pumpFrames(tester);
    expect(_list(tester).pixels, lessThan(germany));
    expect(lit().value, 'nl');
    await _scrollTo(tester, germany + 2);
    expect(lit().value, 'de');
  });

  testWidgets('a change of the room keeps the place in the list', (
    tester,
  ) async {
    await _pump(tester, _roomForFour);
    await _scrollTo(tester, 420);
    final first = _firstServer(tester, _foot(tester));

    await _resize(tester, _roomForThree);
    expect(_shown(tester), (state: false, block: true, strip: true));
    expect(_firstServer(tester, _foot(tester)), first);

    await _resize(tester, _roomForTwo);
    expect(_shown(tester), (state: false, block: false, strip: false));
    expect(_firstServer(tester, _header), first);

    await _resize(tester, _roomForFour);
    expect(_shown(tester), (state: true, block: true, strip: true));
    expect(_firstServer(tester, _foot(tester)), first);
  });

  testWidgets('a change of the text keeps the place in the list', (
    tester,
  ) async {
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await _pump(tester, _roomForFour);
    await _scrollTo(tester, 420);
    final first = _firstServer(tester, _foot(tester));

    tester.platformDispatcher.textScaleFactorTestValue = 1.5;
    await pumpFrames(tester);

    expect(_shown(tester), (state: false, block: true, strip: true));
    expect(_firstServer(tester, _foot(tester)), first);
  });

  testWidgets('the keyboard is not less room, and the caret stays', (
    tester,
  ) async {
    await _pump(tester, _roomForFour);
    await _scrollTo(tester, 420);

    await tester.showKeyboard(find.byType(EditableText));
    await raiseKeyboard(tester);

    expect(_shown(tester), (state: true, block: true, strip: true));
    expect(_list(tester).pixels, 420);
    EditableText field() =>
        tester.widget<EditableText>(find.byType(EditableText));
    expect(field().focusNode.hasFocus, isTrue);

    await _resize(tester, _roomForThree);
    expect(_shown(tester), (state: false, block: true, strip: true));
    expect(field().focusNode.hasFocus, isTrue);
  });

  testWidgets('a search deep in the list opens on its first result', (
    tester,
  ) async {
    await _pump(tester, _roomForThree);
    await _scrollTo(tester, 700);

    await tester.enterText(find.byType(EditableText), 'a');
    await pumpFrames(tester);

    expect(_shown(tester).block, isTrue);
    expect(
      find
          .descendant(
            of: find.byType(CountryServerSlivers),
            matching: find.text('Amsterdam 1'),
          )
          .hitTestable(),
      findsOneWidget,
    );
  });

  for (final (keyboard, end) in [(0.0, 0.0), (216.0, 32.0)]) {
    testWidgets('one result stands still, the keyboard at $keyboard', (
      tester,
    ) async {
      await _pump(tester, _roomForThree);
      await _setKeyboard(tester, keyboard);
      await _scrollTo(tester, 420);
      final offsets = <double>[];

      await tester.enterText(find.byType(EditableText), 'Rotterdam');
      for (var frame = 0; frame < 20; frame++) {
        tester.binding.addPostFrameCallback(
          (_) => offsets.add(_list(tester).pixels),
        );
        tester.binding.scheduleFrame();
        await tester.pump(const Duration(milliseconds: 16));
      }

      expect(offsets, everyElement(end));
    });
  }

  for (final (size, parts) in [
    (_roomForFour, [_state, _block, _strip]),
    (_roomForThree, [_block, _strip]),
  ]) {
    List<double> tops(WidgetTester tester) => [
      for (final part in parts) tester.getTopLeft(part).dy,
    ];

    testWidgets('what stays does not move as the list is pulled past its end, '
        '$size', (tester) async {
      await _pump(tester, size);
      await _scrollTo(tester, _list(tester).maxScrollExtent);
      await expectHeldWhilePulledUp(
        tester,
        at: Offset(size.width / 2, _foot(tester) + 100),
        held: () => tops(tester),
      );
    });

    testWidgets('nor as it is flung there, $size', (tester) async {
      await _pump(tester, size);
      await _scrollTo(tester, _list(tester).maxScrollExtent - 100);
      final before = tops(tester);
      await tester.flingFrom(
        Offset(size.width / 2, _foot(tester) + 100),
        const Offset(0, -60),
        4000,
      );
      for (var frame = 0; frame < 60; frame++) {
        await tester.pump(const Duration(milliseconds: 16));
        expect(tops(tester), before);
      }
      expect(_list(tester).pixels, _list(tester).maxScrollExtent);
    });

    for (final (name, atEnd, offset) in [
      ('end', true, const Offset(0, -60)),
      ('start', false, const Offset(0, 60)),
    ]) {
      testWidgets('nor as it is flung from its very $name, $size', (
        tester,
      ) async {
        await _pump(tester, size);
        await _scrollTo(tester, atEnd ? _list(tester).maxScrollExtent : 0);
        await expectHeldWhileFlung(
          tester,
          at: Offset(size.width / 2, _foot(tester) + 100),
          offset: offset,
          held: () => tops(tester),
        );
      });
    }
  }

  testWidgets('another provider opens at its top', (tester) async {
    await _pump(tester, _roomForThree);
    await _scrollTo(tester, 700);

    ProviderScope.containerOf(
      tester.element(_block),
    ).read(openProviderTileProvider.notifier).open(const ProviderGroupKey(1));
    await pumpFrames(tester);

    expect(find.text('Home router').hitTestable(), findsOneWidget);
  });

  testWidgets('a line that comes by itself waits for the top of the list', (
    tester,
  ) async {
    addTearDown(CountingRefresh.reset);
    CountingRefresh.fetchFails = true;
    useSystemBars(tester, _bars);
    final rows = NoServersStore(subscriptionWithProvider(providerId: 2));
    await pumpPlayHome(
      tester,
      noServersStore: rows,
      // The least that holds the state: a line more in the block takes it.
      size: const Size(360, 660 + 48),
      groups: homeGroups(long: true),
      selection: null,
      extraOverrides: [
        homeControllerProvider.overrideWith(
          () => CountingRefresh(selection: const SelectedServer(11)),
        ),
      ],
    );
    await _scrollTo(tester, 500);
    expect(_shown(tester).state, isTrue);

    final block = tester.getSize(_block).height;
    await tester.tap(
      find.bySemanticsLabel(AppLocale.en.translations.serverSelection.update),
    );
    rows.row = subscriptionWithProvider(
      providerId: 2,
      state: SubscriptionState.transient,
    );
    await pumpFrames(tester);
    expect(tester.getSize(_block).height, greaterThan(block));
    expect(_shown(tester).state, isTrue);

    await _scrollTo(tester, 0);
    await _scrollTo(tester, 500);
    expect(_shown(tester), (state: false, block: true, strip: true));
  });

  testWidgets('Home at rest draws no frames', (tester) async {
    await _pump(tester, _roomForThree);
    await _scrollTo(tester, 420);
    await tester.pump(const Duration(seconds: 1));

    expect(tester.binding.hasScheduledFrame, isFalse);
  });

  testWidgets('a long list builds only the rows on screen as it scrolls', (
    tester,
  ) async {
    useSystemBars(tester, _bars);
    await pumpPlayHome(
      tester,
      size: _roomForFour,
      groups: glitchWithServers(
        300,
        perCountry: 50,
        countries: const ['nl', 'de', 'fi', 'pl', 'se', 'fr'],
      ),
    );
    final head = tester.widget(_block);

    for (var step = 1; step <= 20; step++) {
      _list(tester).jumpTo(step * 500);
      await tester.pump();
      expect(find.byType(ServerChoiceRow).evaluate().length, lessThan(20));
    }
    expect(
      identical(tester.widget(_block), head),
      isTrue,
      reason: 'a scroll rebuilds nothing of the head',
    );
  });

  group('a window that shrinks at once lays out in its first frame', () {
    for (final (name, keyboard) in [('', 0.0), (', the keyboard up', 200.0)]) {
      testWidgets('360 x 320$name', (tester) async {
        await _pump(tester, _roomForFour);
        await _scrollTo(tester, 100);

        tester.view.viewInsets = FakeViewPadding(bottom: keyboard);
        await _resizeInOneFrame(tester, const Size(360, 320));

        expect(tester.takeException(), isNull);
        expect(_shown(tester).state, isFalse);
      });
    }
  });

  testWidgets('the first frame of another room has the rows in place', (
    tester,
  ) async {
    await _pump(tester, _roomForFour);
    await _scrollTo(tester, 420);
    final first = _firstServer(tester, _foot(tester));
    final under = _topOf(tester, first) - _foot(tester);

    await _resizeInOneFrame(tester, _roomForThree);

    expect(_shown(tester), (state: false, block: true, strip: true));
    expect(_topOf(tester, first) - _foot(tester), closeTo(under, 0.01));
  });

  testWidgets('the first frame of another text has the row in place', (
    tester,
  ) async {
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await _pump(tester, _roomForFour);
    await _scrollTo(tester, 420);
    final first = _firstServer(tester, _foot(tester));

    tester.platformDispatcher.textScaleFactorTestValue = 1.5;
    await tester.pump();

    expect(_firstServer(tester, _foot(tester)), first);
  });

  testWidgets('Auto stays gone where it was just gone', (tester) async {
    await _pump(tester, _roomForFour);
    await _scrollTo(tester, 60);

    await _resizeInOneFrame(tester, _roomForThree);

    expect(_list(tester).pixels, 132);
  });

  testWidgets('the first frame of another provider is its top', (tester) async {
    useSystemBars(tester, _bars);
    await pumpPlayHome(
      tester,
      size: _roomForThree,
      groups: [
        _provider(_sixty),
        _provider(_sixty, id: 3, name: 'SecureNet VPN', first: 100),
      ],
      selection: const SelectedServer(1),
    );
    await _scrollTo(tester, 2000);
    final offsets = <double>[];
    final container = ProviderScope.containerOf(tester.element(_block));

    container
        .read(openProviderTileProvider.notifier)
        .open(const ProviderGroupKey(3));
    for (var frame = 0; frame < 8; frame++) {
      // Asked for before the page's own, so it reads what the frame drew.
      tester.binding.addPostFrameCallback((_) {
        final head = find.descendant(
          of: _block,
          matching: find.textContaining('SecureNet VPN'),
        );
        if (head.evaluate().isNotEmpty) offsets.add(_list(tester).pixels);
      });
      await tester.pump(const Duration(milliseconds: 16));
    }

    expect(offsets, isNotEmpty);
    expect(offsets, everyElement(72));
    expect(tester.widget<CountryStrip>(_strip).inView.value, isNull);
  });

  for (final size in [_roomForFour, _roomForThree, _roomForTwo]) {
    testWidgets('new servers leave the first in sight where it was, $size', (
      tester,
    ) async {
      final change = await _pumpChanging(tester, size);
      await _scrollTo(tester, 1500);
      final foot = size == _roomForTwo ? _header : _foot(tester);
      final first = _firstOf(tester, foot);
      final top = _topOf(tester, first);
      final number = int.parse(first.split(' ').last);

      // One before it goes, and it is the same length for one after.
      await change([
        for (final id in _sixty)
          if (id != 1) id,
        1,
      ]);
      expect(_topOf(tester, first), closeTo(top, 0.01));

      // A ping ranks the servers, and their countries, the other way.
      await change(_sixty.reversed.toList());
      expect(
        _topOf(tester, 'Example VPN ${61 - number}'),
        closeTo(top, 0.01),
        reason: 'the list stands where it stood, in the new order',
      );

      await change(_sixty);
      expect(_topOf(tester, first), closeTo(top, 0.01));
      final next = 'Example VPN ${number + 1}';
      final nextTop = _topOf(tester, next);
      await change([
        for (final id in _sixty)
          if (id != number) id,
      ]);
      expect(find.text(first), findsNothing);
      expect(_topOf(tester, next), closeTo(nextTop, 0.01));
    });
  }

  testWidgets('a server in sight that did not answer takes nobody along', (
    tester,
  ) async {
    final change = await _pumpChanging(tester, _roomForFour);
    await _scrollTo(tester, 1500);
    final first = _firstOf(tester, _foot(tester));
    final number = int.parse(first.split(' ').last);
    final next = 'Example VPN ${number + 1}';
    final top = _topOf(tester, first);

    await change([
      for (final id in _sixty)
        if (id != number) id,
      number,
    ]);

    expect(_list(tester).pixels, 1500);
    expect(_topOf(tester, next), closeTo(top, 0.01));
  });

  for (final (size, offset, gone, next) in [
    (_roomForFour, 296.0, 'Rotterdam 1', ['Frankfurt 1', 'Frankfurt 2']),
    (_roomForThree, 420.0, 'Frankfurt 1', ['Frankfurt 2', 'Berlin 1']),
  ]) {
    testWidgets('$gone goes and the rows in sight stay, $size', (tester) async {
      useSystemBars(tester, _bars);
      final groups = StreamController<List<ProviderWithServers>>();
      addTearDown(groups.close);
      final before = homeGroups(long: true);
      groups.add(before);
      await pumpPlayHome(
        tester,
        size: size,
        groups: before,
        groupsStream: groups.stream,
      );
      await _scrollTo(tester, offset);
      final tops = [for (final server in next) _topOf(tester, server)];

      groups.add([
        ProviderWithServers(
          provider: before.first.provider,
          servers: [
            for (final server in before.first.servers)
              if (server.name != gone) server,
          ],
        ),
        ...before.skip(1),
      ]);
      await pumpFrames(tester);

      expect(find.text(gone), findsNothing);
      expect([for (final server in next) _topOf(tester, server)], tops);
    });
  }

  group('the country lit is the one in sight', () {
    String? lit(WidgetTester tester) =>
        tester.widget<CountryStrip>(_strip).inView.value;

    testWidgets('after a search is cleared', (tester) async {
      await _pump(tester, _roomForFour);
      await tester.tap(find.text('Germany'));
      await pumpFrames(tester, frames: 12);
      expect(lit(tester), 'de');

      await tester.enterText(find.byType(EditableText), 'Amst');
      await pumpFrames(tester);
      await tester.enterText(find.byType(EditableText), '');
      await pumpFrames(tester);

      expect(lit(tester), isNull);
      expect(_firstServer(tester, _foot(tester)), 'Amsterdam 1');
    });

    testWidgets('when the country pressed is gone', (tester) async {
      final change = await _pumpChanging(tester, _roomForFour);
      await tester.tap(find.text('Germany'));
      await pumpFrames(tester, frames: 12);
      expect(lit(tester), 'de');

      await change([
        for (final id in _sixty)
          if (id < 11 || id > 20) id,
      ]);

      final first = _firstOf(tester, _foot(tester));
      final number = int.parse(first.split(' ').last);
      expect(lit(tester), _countries[(number - 1) ~/ 10]);
    });

    testWidgets('when the window grows at the list end', (tester) async {
      await _pump(tester, _roomForFour);
      await _scrollTo(tester, _list(tester).maxScrollExtent);
      expect((_list(tester).pixels, lit(tester)), (1108, 'se'));

      await _resize(tester, const Size(360, 960));

      expect((_list(tester).pixels, lit(tester)), (928, 'pl'));
    });

    testWidgets('when the keyboard goes at the list end', (tester) async {
      await _pump(tester, _roomForFour);
      await _setKeyboard(tester, 216);
      await _scrollTo(tester, _list(tester).maxScrollExtent);
      expect((_list(tester).pixels, lit(tester)), (1268, 'fr'));

      await _setKeyboard(tester, 0);

      expect((_list(tester).pixels, lit(tester)), (1108, 'se'));
    });

    testWidgets('when only a blank is typed', (tester) async {
      await _pump(tester, _roomForFour);
      await tester.tap(find.text('Germany'));
      await pumpFrames(tester, frames: 12);

      await tester.enterText(find.byType(EditableText), ' ');
      await pumpFrames(tester);

      expect((_list(tester).pixels, lit(tester)), (348, 'de'));
    });

    testWidgets('where motion is reduced', (tester) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      await _pump(tester, _roomForFour);

      await tester.tap(find.text('Germany'));
      await tester.pump();

      expect(tester.takeException(), isNull);
      expect((_list(tester).pixels, lit(tester)), (348, 'de'));
    });

    testWidgets('but a country pressed near the end stays lit', (tester) async {
      final change = await _pumpChanging(tester, _roomForFour);
      await change(_sixty.take(52).toList());
      tester.widget<CountryStrip>(_strip).onTap('fr');
      await pumpFrames(tester, frames: 12);
      expect(_list(tester).pixels, _list(tester).maxScrollExtent);
      expect(lit(tester), 'fr');

      await change([
        for (final id in _sixty.take(52))
          if (id != 2) id,
      ]);
      expect(lit(tester), 'fr');
    });
  });

  testWidgets('a failed update leaves the rows under the finger', (
    tester,
  ) async {
    addTearDown(CountingRefresh.reset);
    CountingRefresh.fetchFails = true;
    useSystemBars(tester, _bars);
    final rows = NoServersStore(subscriptionWithProvider(providerId: 2));
    await pumpPlayHome(
      tester,
      noServersStore: rows,
      size: _roomForFour,
      groups: homeGroups(long: true),
      selection: null,
      extraOverrides: [
        homeControllerProvider.overrideWith(
          () => CountingRefresh(selection: const SelectedServer(11)),
        ),
      ],
    );
    await _scrollTo(tester, 420);
    final block = tester.getSize(_block).height;
    final top = _topOf(tester, 'Helsinki 1');

    await tester.tap(
      find.bySemanticsLabel(AppLocale.en.translations.serverSelection.update),
    );
    rows.row = subscriptionWithProvider(
      providerId: 2,
      state: SubscriptionState.transient,
    );
    await pumpFrames(tester);

    expect(tester.getSize(_block).height, greaterThan(block));
    expect(_topOf(tester, 'Helsinki 1'), closeTo(top, 0.01));
  });

  testWidgets('the field typed into stays in sight where nothing stays', (
    tester,
  ) async {
    await _pump(tester, _roomForThree);
    await _scrollTo(tester, 420);
    final field = find.byType(EditableText);
    await tester.showKeyboard(field);

    await _resizeInOneFrame(tester, _roomForTwo);

    void expectInSight() {
      expect(tester.getTopLeft(field).dy, greaterThanOrEqualTo(_header));
      expect(tester.getBottomLeft(field).dy, lessThan(_roomForTwo.height));
    }

    expectInSight();
    await pumpFrames(tester);
    expectInSight();
    await tester.enterText(field, 'Amst');
    await pumpFrames(tester);
    expectInSight();
  });

  testWidgets('a pull to refresh comes out under what stays', (tester) async {
    double edge() =>
        tester
            .widget<RefreshIndicator>(find.byType(RefreshIndicator))
            .edgeOffset;
    await _pump(tester, _roomForFour);
    expect(_header + edge(), _foot(tester));

    await _resize(tester, _roomForThree);
    expect(_header + edge(), _foot(tester));

    await _resize(tester, _roomForTwo);
    expect(edge(), 0);
  });

  group('one pixel decides', () {
    // The heights of K42 with the bars, 48, over them.
    for (final (name, groups, scale, both, provider) in [
      ('with the countries', homeGroups(long: true), 1.0, 660 + 48, 524 + 48),
      (
        'in one country',
        [_provider(_sixty.take(10).toList())],
        1.0,
        620 + 48,
        484 + 48,
      ),
      (
        'at another interface size',
        homeGroups(long: true),
        1.25,
        825 + 48,
        655 + 48,
      ),
      (
        'under a name of two lines',
        [_provider(_sixty, name: _longName)],
        1.0,
        // The second line of the name.
        660 + 48 + 16,
        524 + 48 + 16,
      ),
    ]) {
      testWidgets(name, (tester) async {
        final states = <(int, bool, bool)>[];
        for (final height in [both, both - 1, provider, provider - 1]) {
          useSystemBars(tester, _bars);
          await pumpPlayHome(
            tester,
            size: Size(360 * scale, height.toDouble()),
            scale: scale,
            groups: groups,
            selection: SelectedServer(groups.first.servers.first.id),
          );
          await _scrollTo(tester, 400);
          final top = 24 + 56 * scale;
          bool stays(Finder part) =>
              part.evaluate().isNotEmpty && tester.getTopLeft(part).dy >= top;
          states.add((height, stays(_state), stays(_block)));
          await tester.pumpWidget(const SizedBox());
        }

        expect(states, [
          (both, true, true),
          (both - 1, false, true),
          (provider, false, true),
          (provider - 1, false, false),
        ]);
      });
    }
  });

  testWidgets(
    'a wide window has the band to both sides, the rows in a column',
    (tester) async {
      useSystemBars(tester, _bars);
      await pumpPlayHome(
        tester,
        size: const Size(700, 460),
        groups: homeGroups(long: true),
      );

      expect(tester.getRect(_state).left, 0);
      expect(tester.getRect(_state).right, 700);
      expect(tester.getTopLeft(_block).dx, 116);
      expect(tester.getTopRight(_block).dx, 584);
      expect(tester.getTopLeft(find.byType(ServerChoiceRow).first).dx, 116);
    },
  );

  testWidgets('servers that go while the list is at its end leave it there, '
      'over the way to the top', (tester) async {
    final change = await _pumpChanging(tester, _roomForFour);
    final list = _list(tester);
    await _scrollTo(tester, list.maxScrollExtent);

    await change([1, ..._sixty.sublist(6)]);

    expect(list.pixels, list.maxScrollExtent);
    expect(
      _lastRow(tester).bottom,
      lessThan(tester.getRect(find.byTooltip('Back to top')).top),
    );
  });

  testWidgets('the focus brings back the Auto it lands on', (tester) async {
    await _pump(tester, _roomForFour);
    await _scrollTo(tester, 420);

    Focus.of(
      tester.element(
        find.descendant(
          of: find.byType(ProviderAutoRow),
          matching: find.text('Auto'),
        ),
      ),
    ).requestFocus();
    await pumpFrames(tester);

    expect(find.byType(ProviderAutoRow).hitTestable(), findsOneWidget);
  });
}

const _longName = 'Northern Lights Secure Network of the Long Winter';

Rect _lastRow(WidgetTester tester) => [
  for (final row in find.byType(ServerChoiceRow).evaluate())
    tester.getRect(find.byWidget(row.widget)),
].reduce((a, b) => a.bottom > b.bottom ? a : b);

/// The first of [_provider]'s servers with anything of its row under [foot].
String _firstOf(WidgetTester tester, double foot) {
  final rows = [
    for (final element in find.byType(ServerChoiceRow).evaluate())
      (row: element.widget, box: tester.getRect(find.byWidget(element.widget))),
  ]..sort((a, b) => a.box.top.compareTo(b.box.top));
  final first = rows.firstWhere((row) => row.box.bottom > foot + 0.01);
  final name = find.descendant(
    of: find.byWidget(first.row),
    matching: find.textContaining('Example VPN '),
  );
  return tester.widget<Text>(name.first).data!;
}
