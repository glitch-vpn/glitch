// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart' show Tooltip;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/app/shell/bottom_bar.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/ui/country_flag.dart';
import 'package:glitch/core/ui/glitch_surface.dart';
import 'package:glitch/core/ui/glitch_toast.dart';
import 'package:glitch/core/ui/play_button.dart';
import 'package:glitch/data/repositories/config_repository.dart';
import 'package:glitch/features/home/presentation/country_server_list.dart';
import 'package:glitch/features/home/presentation/country_strip.dart';
import 'package:glitch/features/home/presentation/provider_servers.dart';
import 'package:glitch/features/home/presentation/servers_table.dart';
import 'package:glitch/i18n/translations.g.dart';

import '../../support/advanced_home_harness.dart';
import '../../support/fixtures.dart';
import '../../support/home_harness.dart';
import '../../support/lazy_list_rows.dart';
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
    await preloadFlags(const [
      'nl',
      'de',
      'fi',
      'gb',
      'pl',
      'se',
      'fr',
      'us',
      'jp',
      'sg',
      'es',
      'it',
    ]);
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
      final play = tester.getRect(find.byType(PlayButton));
      expect(circle.inflate(gap - 1).overlaps(play), isFalse);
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

  testWidgets('the wheel over the button stops the list on its way', (
    tester,
  ) async {
    await _desktop(tester);
    final list = longListPosition(tester);
    await scrollLongList(tester, list, list.maxScrollExtent);
    final mouse = TestPointer(1, PointerDeviceKind.mouse)
      ..hover(tester.getCenter(_circle));

    // At rest it moves the list, as anywhere on it.
    await tester.sendEventToBinding(mouse.scroll(const Offset(0, -40)));
    await tester.pump();
    expect(list.pixels, list.maxScrollExtent - 40);

    await tester.tap(_circle);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 60));
    await tester.sendEventToBinding(mouse.scroll(const Offset(0, 40)));
    final stopped = list.pixels;
    expect(stopped, greaterThan(0));
    await tester.pump(const Duration(milliseconds: 400));
    expect(list.pixels, stopped);
  });

  testWidgets('a finger on the button stops the list on its way and moves it', (
    tester,
  ) async {
    await _phone(tester);
    final list = longListPosition(tester);
    await scrollLongList(tester, list, list.maxScrollExtent);
    await tester.tap(_circle);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 60));
    final finger = await tester.startGesture(tester.getCenter(_circle));
    await tester.pump();
    final held = list.pixels;
    expect(held, greaterThan(0));
    await tester.pump(const Duration(milliseconds: 400));
    expect(list.pixels, held);

    await finger.moveBy(const Offset(0, -30));
    await finger.moveBy(const Offset(0, -100));
    await tester.pump();
    expect(list.pixels, greaterThan(held + 90));
    await finger.up();
    await pumpFrames(tester);
    expect(list.pixels, greaterThan(held + 90));

    await tester.tap(_circle);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(list.pixels, 0);
  });

  testWidgets('over the keyboard and in a short window it is whole, or it is '
      'not there', (tester) async {
    for (final (size, keyboard, there) in const [
      (Size(360, 780), 300.0, true),
      // The head that stays over the servers leaves it no room.
      (Size(360, 780), 480.0, false),
      (Size(360, 780), 620.0, false),
      (Size(780, 360), 0.0, true),
      // The touch over the circle would start at 200, under a toast to 202.
      (Size(780, 348), 0.0, false),
      (Size(780, 308), 0.0, false),
      (Size(780, 360), 200.0, false),
      (Size(360, 280), 0.0, false),
      (Size(800, 1280), 500.0, true),
    ]) {
      final reason = '$size, keyboard $keyboard';
      await pumpPlayHome(tester, groups: longListGroups(), size: size);
      tester.view.viewInsets = FakeViewPadding(
        bottom: keyboard * tester.view.devicePixelRatio,
      );
      addTearDown(tester.view.resetViewInsets);
      await pumpFrames(tester);
      final list = longListPosition(tester);
      await scrollLongList(tester, list, list.maxScrollExtent / 2);
      expect(list.pixels, greaterThan(list.viewportDimension), reason: reason);

      expect(
        _button.hitTestable(),
        there ? findsOneWidget : findsNothing,
        reason: reason,
      );
      if (there) {
        final circle = tester.getRect(_circle);
        final foot = keyboard == 0 ? size.height - 88 : size.height - keyboard;
        expect(foot - circle.bottom, size.width == 800 ? 24 : 16);
        // Six lines of a toast and its action, 16 under the window's top.
        expect(circle.top - 4, greaterThanOrEqualTo(202), reason: reason);
      } else {
        expect(_button, findsNothing, reason: reason);
      }
      await tester.pumpWidget(const SizedBox.shrink());
    }
  });

  testWidgets('the tallest toast leaves it the whole of its press', (
    tester,
  ) async {
    await pumpPlayHome(
      tester,
      groups: longListGroups(),
      size: const Size(780, 360),
    );
    final list = longListPosition(tester);
    await scrollLongList(tester, list, list.maxScrollExtent / 2);
    GlitchToastMessenger.maybeOf(
      tester.element(find.byType(GlitchBottomBar)),
    )!.show(
      type: GlitchToastType.warning,
      message: 'Long words of a toast ' * 60,
      actionLabel: 'Retry',
      onAction: () {},
    );
    await pumpFrames(tester);
    await tester.pump(const Duration(milliseconds: 300));

    final press = tester.getRect(_circle).top - 4;
    expect(tester.getRect(find.byType(GlitchToast)).bottom, 202);
    expect(press, greaterThanOrEqualTo(202));
    await tester.tapAt(Offset(tester.getCenter(_circle).dx, press + 1));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(list.pixels, 0);
    await tester.pump(const Duration(seconds: 6));
  });

  testWidgets('it goes at once where its room does, on its way too', (
    tester,
  ) async {
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await pumpPlayHome(
      tester,
      groups: longListGroups(),
      size: const Size(780, 360),
    );
    final list = longListPosition(tester);
    await scrollLongList(tester, list, list.maxScrollExtent / 2);
    expect(_button.hitTestable(), findsOneWidget);
    tester.platformDispatcher.textScaleFactorTestValue = 1.5;
    await tester.pump();
    await tester.pump();
    expect(list.pixels, greaterThan(list.viewportDimension));
    expect(_button, findsNothing);

    tester.platformDispatcher.textScaleFactorTestValue = 1;
    await pumpFrames(tester);
    await tester.pump(const Duration(milliseconds: 300));
    await focusInside(tester, _circle);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(list.pixels, greaterThan(0));
    tester.view.physicalSize =
        const Size(780, 308) * tester.view.devicePixelRatio;
    await tester.pump();
    await tester.pump();
    expect(_button, findsNothing);
    await _settle(tester);
  });

  testWidgets('a deep list that gets short loses it', (tester) async {
    final groups = StreamController<List<ProviderWithServers>>();
    addTearDown(groups.close);
    groups.add(longListGroups());
    await pumpPlayHome(
      tester,
      groups: longListGroups(),
      groupsStream: groups.stream,
      size: playPhone360,
    );
    final list = longListPosition(tester);
    await scrollLongList(tester, list, list.maxScrollExtent);
    expect(_button, findsOneWidget);

    groups.add(longListGroups(perCountry: 3));
    await pumpFrames(tester);
    await tester.pump(const Duration(milliseconds: 300));
    expect(list.pixels, lessThan(list.viewportDimension));
    expect(_button, findsNothing);
  });

  testWidgets('it leaves the search and its text as they are', (tester) async {
    await _phone(tester);
    await tester.enterText(find.byType(EditableText), 'a');
    await pumpFrames(tester);
    final list = longListPosition(tester);
    await scrollLongList(tester, list, list.maxScrollExtent);
    await tester.tap(_circle);
    await _settle(tester);
    expect(list.pixels, 0);
    expect(
      tester.widget<EditableText>(find.byType(EditableText)).controller.text,
      'a',
    );
    expect(find.text('Amsterdam 1').hitTestable(), findsWidgets);
  });

  testWidgets('it is one button as it comes and goes, and one going away takes '
      'no press', (tester) async {
    await _desktop(tester);
    final list = longListPosition(tester);
    final edge = list.viewportDimension;
    await scrollLongList(tester, list, edge + 1);
    for (final offset in [edge, edge + 1, edge, edge + 1, edge]) {
      list.jumpTo(offset);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 40));
      expect(_button, findsOneWidget);
      final shown = offset > edge;
      expect(
        _button.hitTestable(),
        shown ? findsOneWidget : findsNothing,
        reason: '$offset',
      );
      expect(_takesFocus(), shown);
    }
    await tester.pump(const Duration(milliseconds: 300));
    expect(_button, findsNothing);
  });

  for (final (servers, there) in [(36, false), (37, true)]) {
    testWidgets(
      '$servers servers in the Table ${there ? 'show it' : 'end '
              'without it, though the room for it would let them scroll that '
              'far'}',
      (tester) async {
        await _table(tester, servers: servers);
        final list = longListPosition(tester);
        await scrollLongList(tester, list, list.maxScrollExtent);
        expect(list.pixels > list.viewportDimension, there);
        expect(_button, there ? findsOneWidget : findsNothing);
        if (!there) {
          // Within the room of the button.
          expect(
            list.maxScrollExtent + 56,
            greaterThan(list.viewportDimension),
          );
        }
      },
    );
  }

  for (final (name, pump, keyboard) in [
    ('the desktop List', _desktop, 0.0),
    ('the phone', _phone, 0.0),
    ('the phone over the keyboard', _phone, 300.0),
  ]) {
    testWidgets('the mark of the country goes to the first with the list, on '
        '$name', (tester) async {
      await pump(tester);
      tester.view.viewInsets = FakeViewPadding(
        bottom: keyboard * tester.view.devicePixelRatio,
      );
      addTearDown(tester.view.resetViewInsets);
      await pumpFrames(tester);
      final state = _page(tester);
      state.scrollToCountry('gb');
      await pumpFrames(tester);
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump(const Duration(milliseconds: 300));
      expect(state.countryInView.value, 'gb');
      await tester.tap(_circle);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(longListPosition(tester).pixels, 0);
      // Over the first country the phone names none, and its strip lights the
      // first.
      expect(state.countryInView.value, pump == _desktop ? 'nl' : null);
    });
  }

  testWidgets("with the app's Reduce motion a country pressed is there at once "
      'and marked', (tester) async {
    await pumpPlayHome(
      tester,
      groups: longListGroups(),
      size: playPhone360,
      reduceMotion: true,
    );
    await tester.tap(find.text('Finland'));
    await tester.pump();
    await tester.pump();
    expect(_page(tester).countryInView.value, 'fi');
    final head = find.byWidgetPredicate(
      (widget) => widget is CountryHead && widget.country.code == 'fi',
    );
    expect(
      tester.getTopLeft(head).dy,
      closeTo(tester.getBottomLeft(find.byType(CountryStrip)).dy + 4, 1),
    );
  });

  for (final reduceMotion in [false, true]) {
    testWidgets('a strip whose first country has gone far comes back to it, '
        'Reduce motion $reduceMotion', (tester) async {
      await pumpPlayHome(
        tester,
        groups: [_twelveCountries()],
        size: playPhoneNarrow,
        reduceMotion: reduceMotion,
      );
      final list = longListPosition(tester);
      final strip = _stripPosition(tester);
      await scrollLongList(tester, list, list.maxScrollExtent);
      strip.jumpTo(strip.maxScrollExtent);
      await pumpFrames(tester);
      expect(
        find.descendant(
          of: find.byType(CountryStrip),
          matching: find.text('Netherlands'),
        ),
        findsNothing,
      );
      await tester.tap(_circle);
      await _settle(tester);
      expect(list.pixels, 0);
      expect(strip.pixels, 0);
    });
  }

  testWidgets('with Reduce motion the strip of countries is at the first at '
      'once', (tester) async {
    await pumpPlayHome(
      tester,
      groups: longListGroups(),
      size: playPhoneNarrow,
      reduceMotion: true,
    );
    final list = longListPosition(tester);
    final strip = _stripPosition(tester);
    list.jumpTo(list.maxScrollExtent);
    await tester.pump();
    await tester.pump();
    expect(strip.pixels, greaterThan(0));
    await tester.tap(_circle);
    await tester.pump();
    expect(strip.pixels, 0);
  });

  testWidgets('pressed by the pointer, it takes the focus of a server down the '
      'list to the first line, and gives the list none it did not have', (
    tester,
  ) async {
    await _table(tester);
    final list = longListPosition(tester);
    await scrollLongList(tester, list, list.maxScrollExtent);
    await focusInside(tester, find.byType(CountryFlag).last, deepest: true);
    await tester.tap(_circle);
    await _settle(tester);
    expect(list.pixels, 0);
    expect(_focusedLine(tester), _auto);

    await tester.showKeyboard(find.byType(EditableText));
    await scrollLongList(tester, list, list.maxScrollExtent);
    await tester.tap(_circle);
    await _settle(tester);
    expect(list.pixels, 0);
    expect(FocusManager.instance.primaryFocus, isA<FocusScopeNode>());
  });

  testWidgets('it does not take the focus back from where the person has moved '
      'it', (tester) async {
    await _table(tester);
    final list = longListPosition(tester);
    await scrollLongList(tester, list, list.maxScrollExtent);
    await focusInside(tester, _circle);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump(const Duration(milliseconds: 50));
    await tester.showKeyboard(find.byType(EditableText));
    final caret = FocusManager.instance.primaryFocus;
    await _settle(tester);
    expect(list.pixels, 0);
    expect(FocusManager.instance.primaryFocus, caret);
  });

  for (final (name, pump, first) in [
    ('the phone', _phone, _auto),
    ('a phone on its side', _phoneSideways, _auto),
    ('the desktop List', _desktop, 'Amsterdam 1'),
    ('the Table', _table, _auto),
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
      await _settle(tester);
      expect(list.pixels, 0);
      expect(_button, findsNothing);
      expect(_focusedLine(tester), first);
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

Future<void> _phoneSideways(WidgetTester tester) =>
    pumpPlayHome(tester, groups: longListGroups(), size: const Size(780, 360));

ProviderServersState _page(WidgetTester tester) =>
    tester.state(
          find.byWidgetPredicate(
            (widget) => '${widget.runtimeType}' == 'PlayHome',
          ),
        )
        as ProviderServersState;

ScrollPosition _stripPosition(WidgetTester tester) =>
    tester
        .state<ScrollableState>(
          find.descendant(
            of: find.byType(CountryStrip),
            matching: find.byType(Scrollable),
          ),
        )
        .position;

ProviderWithServers _twelveCountries() => ProviderWithServers(
  provider: subscriptionProvider(2, 'Example VPN'),
  servers: [
    for (final (at, code)
        in const [
          'nl',
          'de',
          'fi',
          'gb',
          'pl',
          'se',
          'fr',
          'us',
          'jp',
          'sg',
          'es',
          'it',
        ].indexed)
      for (var index = 0; index < 5; index++)
        savedServer(
          11 + at * 5 + index,
          '$code $index',
          providerId: 2,
          countryCode: code,
        ).copyWith(lastPingMs: Value(40 + at * 10 + index)),
  ],
);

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

Future<void> _table(WidgetTester tester, {int servers = 120}) async {
  await pumpAdvancedHome(
    tester,
    db: inMemoryStore(),
    groups: [
      ProviderWithServers(
        provider: manualProvider,
        servers: [
          for (var index = 1; index <= servers; index++)
            savedServer(index, 't${index.toString().padLeft(3, '0')}'),
        ],
      ),
    ],
  );
  await pumpFrames(tester);
  expect(find.byType(ServersTable), findsOneWidget);
}

final _auto = AppLocale.en.translations.serverSelection.auto.title;

Future<void> _settle(WidgetTester tester) async {
  for (var frame = 0; frame < 16; frame++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

/// Whether the keyboard can stop on the button.
bool _takesFocus() => FocusManager.instance.rootScope.traversalDescendants.any(
  (node) =>
      node.context?.findAncestorWidgetOfExactType<Tooltip>()?.message ==
      'Back to top',
);

/// The name of the line that holds the focus itself, not a control in it.
String? _focusedLine(WidgetTester tester) {
  final focused = FocusManager.instance.primaryFocus!.context!;
  final surface = focused.findAncestorWidgetOfExactType<GlitchSurface>()!;
  return tester
      .widgetList<Text>(
        find.descendant(
          of: find.byWidget(surface),
          matching: find.byType(Text),
        ),
      )
      .firstOrNull
      ?.data;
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
