// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/app/shell/bottom_bar.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/ui/glitch_surface.dart';
import 'package:glitch/core/ui/play_button.dart';
import 'package:glitch/data/repositories/config_repository.dart';
import 'package:glitch/features/home/presentation/provider_servers.dart';
import 'package:glitch/features/home/presentation/servers_table.dart';
import 'package:glitch/i18n/translations.g.dart';

import '../../support/advanced_home_harness.dart';
import '../../support/fixtures.dart';
import '../../support/home_harness.dart';
import '../../support/long_list_groups.dart';
import '../../support/play_home_harness.dart';
import '../../support/pump_screen.dart';

final _button = find.byTooltip('Back to top');
final _circle = find.descendant(
  of: _button,
  matching: find.byType(GlitchSurface),
);

void main() {
  setUpAll(() async {
    await loadAppFonts();
    await preloadFlags(const ['nl', 'de', 'fi', 'gb']);
  });

  for (final (name, pump) in [
    ('the phone', _phone),
    ('a narrow phone', _narrowPhone),
    ('the tablet upright', _portrait),
    ('the tablet on its side', _tablet),
    ('the desktop List', _desktop),
    ('the Table', _table),
  ]) {
    testWidgets('$name shows the way to the top past one height of the list, '
        'and a press goes there', (tester) async {
      await pump(tester);
      final list = longListPosition(tester);
      final height = list.viewportDimension;
      expect(list.pixels, 0);
      expect(_button, findsNothing);

      await scrollLongList(tester, list, height);
      expect(_button, findsNothing);
      await scrollLongList(tester, list, height + 1);
      expect(_button.hitTestable(), findsOneWidget);
      await scrollLongList(tester, list, height);
      expect(_button, findsNothing);

      await scrollLongList(tester, list, list.maxScrollExtent);
      await tester.tap(_circle);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(list.pixels, inExclusiveRange(0, 3 * height));
      await tester.pump(const Duration(milliseconds: 300));
      expect(list.pixels, 0);
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump();
      expect(_button, findsNothing);
    });
  }

  testWidgets('it stands clear of the pill, of Play and of the last server on '
      'every phone', (tester) async {
    for (final (pump, gap) in [
      (_phone, 16.0),
      (_narrowPhone, 16.0),
      (_portrait, 24.0),
    ]) {
      await pump(tester);
      final list = longListPosition(tester);
      await scrollLongList(tester, list, list.maxScrollExtent);
      final circle = tester.getRect(_circle);
      expect(circle.size, const Size(40, 40));
      final screen = tester.view.physicalSize / tester.view.devicePixelRatio;
      expect(screen.height - 32 - 56 - circle.bottom, gap);
      expect(find.byType(GlitchBottomBar), findsOneWidget);
      expect(
        circle.inflate(4).overlaps(tester.getRect(find.byType(PlayButton))),
        isFalse,
      );
      expect(
        tester.getRect(find.text('London 25')).bottom,
        lessThan(circle.top - 8),
      );
      await tester.pumpWidget(const SizedBox.shrink());
    }
  });

  testWidgets('a touch beside the circle, within 48, still presses it', (
    tester,
  ) async {
    await _phone(tester);
    final list = longListPosition(tester);
    await scrollLongList(tester, list, list.maxScrollExtent);
    await tester.tapAt(tester.getCenter(_circle) + const Offset(0, -23));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(list.pixels, 0);
  });

  testWidgets('with Reduce motion it goes at once', (tester) async {
    await _desktop(tester, reduceMotion: true);
    final list = longListPosition(tester);
    list.jumpTo(list.maxScrollExtent);
    await tester.pump();
    await tester.pump();
    await tester.tap(_circle);
    expect(list.pixels, 0);
    await tester.pump();
    await tester.pump();
    expect(_button, findsNothing);
  });

  testWidgets('the wheel stops the list on its way', (tester) async {
    await _desktop(tester);
    final list = longListPosition(tester);
    await scrollLongList(tester, list, list.maxScrollExtent);
    await tester.tap(_circle);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 60));
    final mouse = TestPointer(1, PointerDeviceKind.mouse)
      ..hover(tester.getCenter(_circle) - const Offset(0, 120));
    await tester.sendEventToBinding(mouse.scroll(const Offset(0, 40)));
    final stopped = list.pixels;
    expect(stopped, greaterThan(0));
    await tester.pump(const Duration(milliseconds: 400));
    expect(list.pixels, stopped);
  });

  testWidgets('the mark of the country goes to the first with the list', (
    tester,
  ) async {
    await _desktop(tester);
    final state =
        tester.state(
              find.byWidgetPredicate(
                (widget) => '${widget.runtimeType}' == 'PlayHome',
              ),
            )
            as ProviderServersState;
    state.scrollToCountry('gb');
    await pumpFrames(tester);
    await tester.pump(const Duration(milliseconds: 400));
    expect(state.countryInView.value, 'gb');
    await tester.tap(_circle);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(state.countryInView.value, 'nl');
  });

  for (final (name, pump, first) in [
    ('the desktop List', _desktop, 'Amsterdam 1'),
    ('the Table', _table, AppLocale.en.translations.serverSelection.auto.title),
  ]) {
    testWidgets('the keyboard reaches it before the servers in $name, and it '
        'leaves the focus on the first line', (tester) async {
      await pump(tester);
      final list = longListPosition(tester);
      await scrollLongList(tester, list, list.maxScrollExtent);

      var tabs = 0;
      while (!_focusWithin(_button) && tabs++ < 40) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        expect(list.pixels, list.maxScrollExtent, reason: 'Tab $tabs');
      }
      expect(_focusWithin(_button), isTrue);

      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      for (var frame = 0; frame < 12; frame++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(list.pixels, 0);
      expect(_button, findsNothing);
      final focused = FocusManager.instance.primaryFocus!;
      final line = tester.getRect(find.text(first).last);
      expect(focused.rect.top, lessThanOrEqualTo(line.top));
      expect(focused.rect.bottom, greaterThanOrEqualTo(line.bottom));
    });
  }

  testWidgets('a list of less than two heights never has it, nor room for it', (
    tester,
  ) async {
    await pumpPlayHome(
      tester,
      mode: ShellMode.desktopSimple,
      groups: longListGroups(perCountry: 3),
    );
    final list = longListPosition(tester);
    expect(list.maxScrollExtent, greaterThan(0));
    await scrollLongList(tester, list, list.maxScrollExtent);
    expect(_button, findsNothing);
    final foot =
        tester
            .getRect(
              find.ancestor(
                of: find.text('London 3'),
                matching: find.byType(CustomScrollView),
              ),
            )
            .bottom;
    expect(foot - tester.getRect(find.text('London 3')).bottom, lessThan(32));
  });
}

Future<void> _phone(WidgetTester tester) =>
    pumpPlayHome(tester, groups: longListGroups(), size: playPhone360);

Future<void> _narrowPhone(WidgetTester tester) =>
    pumpPlayHome(tester, groups: longListGroups(), size: playPhoneNarrow);

Future<void> _portrait(WidgetTester tester) =>
    pumpPlayHome(tester, groups: longListGroups(), size: playTabletPortrait);

Future<void> _tablet(WidgetTester tester) =>
    pumpPlayHome(tester, groups: longListGroups(), mode: ShellMode.tablet);

Future<void> _desktop(WidgetTester tester, {bool reduceMotion = false}) =>
    pumpPlayHome(
      tester,
      groups: longListGroups(),
      mode: ShellMode.desktopSimple,
      reduceMotion: reduceMotion,
    );

Future<void> _table(WidgetTester tester) async {
  await pumpAdvancedHome(
    tester,
    db: inMemoryStore(),
    groups: [
      ProviderWithServers(
        provider: manualProvider,
        servers: [
          for (var index = 1; index <= 120; index++)
            savedServer(index, 't${index.toString().padLeft(3, '0')}'),
        ],
      ),
    ],
  );
  await pumpFrames(tester);
  expect(find.byType(ServersTable), findsOneWidget);
}

bool _focusWithin(Finder finder) {
  final root = finder.evaluate().firstOrNull;
  final focused = FocusManager.instance.primaryFocus?.context;
  if (root == null || focused == null) return false;
  var within = false;
  focused.visitAncestorElements((element) {
    within = element == root;
    return !within;
  });
  return within;
}
