// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/ui/choice_rows.dart';
import 'package:glitch/data/repositories/server_group.dart';
import 'package:glitch/data/repositories/server_selection.dart';
import 'package:glitch/features/home/application/home_notifier.dart';
import 'package:glitch/features/home/presentation/country_server_list.dart';
import 'package:glitch/features/home/presentation/country_strip.dart';
import 'package:glitch/features/home/presentation/open_provider_tile.dart';
import 'package:glitch/features/home/presentation/play_status_head.dart';
import 'package:glitch/features/home/presentation/provider_servers.dart';
import 'package:glitch/i18n/translations.g.dart';

import '../../support/home_harness.dart';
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

Future<void> _scrollTo(WidgetTester tester, double offset) async {
  _list(tester).jumpTo(offset);
  await pumpFrames(tester);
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
            of: find.byType(SliverFixedExtentList),
            matching: find.text('Amsterdam 1'),
          )
          .hitTestable(),
      findsOneWidget,
    );
  });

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
    await pumpPlayHome(
      tester,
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
}
