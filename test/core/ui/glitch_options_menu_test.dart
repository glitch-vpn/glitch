// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/theme/glitch_colors.dart';
import 'package:glitch/core/theme/glitch_metrics.dart';
import 'package:glitch/core/theme/glitch_tokens.dart';
import 'package:glitch/core/theme/theme_variant.dart';
import 'package:glitch/core/ui/glitch_container_route.dart';
import 'package:glitch/core/ui/glitch_options_menu.dart';
import 'package:glitch/core/ui/keyboard_focus.dart';
import 'package:glitch/core/ui/overlay_back.dart';
import 'package:glitch/i18n/translations.g.dart';

import '../../support/captured_pixels.dart';
import '../../support/focused_menu_item.dart';
import '../../support/pump_screen.dart';
import '../../support/ring_clip.dart';
import '../../support/semantics_expectations.dart';

final _labels = AppLocale.en.translations;

/// The open panel holds the focus, on its scope or on one of its items.
bool _menuHoldsFocus() =>
    FocusManager.instance.primaryFocus?.debugLabel == 'menu' ||
    menuItemInFocus() != null;

void main() {
  setUpAll(loadAppFonts);

  final colors = GlitchColors.of(ThemeVariant.dark);

  // The `spacing-2xs` step, which pads the panel and spaces it from its anchor.
  const panelPadding = 4.0;
  const anchorGap = 4.0;
  var chosen = '';

  var calls = 0;

  List<GlitchMenuItem> items() => [
    GlitchMenuItem(
      label: 'Rename',
      onSelected: () {
        chosen = 'Rename';
        calls++;
      },
    ),
    GlitchMenuItem(label: 'Delete', danger: true, onSelected: () {}),
  ];

  Widget at(Alignment alignment) =>
      Align(alignment: alignment, child: GlitchOptionsMenu(items: items()));

  Rect panelRect(WidgetTester tester) => tester.getRect(
    find.ancestor(
      of: find.text('Rename'),
      matching: find.byType(GlitchMenuPanel),
    ),
  );

  Future<void> open(
    WidgetTester tester,
    Alignment alignment, {
    ShellMode mode = ShellMode.mobile,
  }) async {
    // The tap starts a ripple and the panel an animation, which muted tickers
    // would freeze half way.
    await pumpScreen(tester, at(alignment), mode: mode, tickersEnabled: true);
    await tester.tap(find.byType(GlitchOptionsMenu));
    await tester.pumpAndSettle();
  }

  setUp(() {
    chosen = '';
    calls = 0;
  });

  for (final (mode, height) in [
    (ShellMode.mobile, 48.0),
    (ShellMode.desktopSimple, 32.0),
  ]) {
    testWidgets(
      'an item is $height tall on ${mode.name}, in a panel padded 4',
      (tester) async {
        await open(tester, Alignment.topRight, mode: mode);

        final row = find.ancestor(
          of: find.text('Rename'),
          matching: find.byType(GlitchMenuRow),
        );
        final panel = panelRect(tester);

        expect(tester.getSize(row).height, height);
        expect(panel.height, 2 * height + 2 * panelPadding);
      },
    );
  }

  testWidgets('an item climbs the surface ladder on hover and press', (
    tester,
  ) async {
    await open(tester, Alignment.topLeft);
    final label = find.text('Rename');

    expect(surfaceFillAround(tester, label), colors.surface2);

    final mouse = await hoverOver(tester, label);
    expect(surfaceFillAround(tester, label), colors.surface3);
    await mouse.moveTo(const Offset(300, 600));

    final finger = await tester.startGesture(tester.getCenter(label));
    await tester.pumpAndSettle();
    expect(surfaceFillAround(tester, label), colors.border);
    await finger.cancel();
  });

  testWidgets('the anchor is named', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpScreen(tester, at(Alignment.center));

    expectSelectableButton(
      tester,
      _labels.accessibility.moreOptions,
      selected: false,
    );
    handle.dispose();
  });

  testWidgets('the panel is at least 160 wide', (tester) async {
    await open(tester, Alignment.topRight);

    expect(panelRect(tester).width, GlitchMenuPanel.minWidth);
  });

  testWidgets('opens 4 below the anchor, left edges flush', (tester) async {
    await open(tester, Alignment.topLeft);

    final trigger = tester.getRect(find.byType(GlitchOptionsMenu));
    final panel = panelRect(tester);

    expect(panel.top, trigger.bottom + anchorGap);
    expect(panel.left, trigger.left);
  });

  testWidgets('opens upward, 4 above, with no room below', (tester) async {
    await open(tester, Alignment.bottomLeft);

    final trigger = tester.getRect(find.byType(GlitchOptionsMenu));

    expect(panelRect(tester).bottom, trigger.top - anchorGap);
  });

  testWidgets('puts its right edge on the anchor at the right edge', (
    tester,
  ) async {
    await open(tester, Alignment.topRight);

    final trigger = tester.getRect(find.byType(GlitchOptionsMenu));

    expect(panelRect(tester).right, trigger.right);
  });

  for (final corner
      in const {
        'bottom left': Alignment.bottomLeft,
        'top right': Alignment.topRight,
        'bottom right': Alignment.bottomRight,
        'top left': Alignment.topLeft,
      }.entries) {
    testWidgets('stays inside the window from the ${corner.key}', (
      tester,
    ) async {
      await open(tester, corner.value);

      final window = tester.view.physicalSize / tester.view.devicePixelRatio;
      final panel = panelRect(tester);

      expect(panel.left, greaterThanOrEqualTo(0));
      expect(panel.right, lessThanOrEqualTo(window.width));
      expect(panel.top, greaterThanOrEqualTo(0));
      expect(panel.bottom, lessThanOrEqualTo(window.height));
    });
  }

  // The goldens have no view padding, so a panel under the navigation bar
  // cannot show in them.
  testWidgets('stays clear of the system navigation bar', (tester) async {
    const navigationBar = 48.0;
    tester.view.viewPadding = const FakeViewPadding(bottom: navigationBar);
    tester.view.padding = const FakeViewPadding(bottom: navigationBar);
    addTearDown(tester.view.resetViewPadding);
    addTearDown(tester.view.resetPadding);

    // The panel fits below the trigger inside the window, but not above the bar.
    await pumpScreen(
      tester,
      Padding(
        padding: const EdgeInsets.only(bottom: 134),
        child: at(Alignment.bottomLeft),
      ),
      tickersEnabled: true,
    );
    await tester.tap(find.byType(GlitchOptionsMenu));
    await tester.pumpAndSettle();

    final window = tester.view.physicalSize / tester.view.devicePixelRatio;
    expect(
      panelRect(tester).bottom,
      lessThanOrEqualTo(window.height - navigationBar),
    );
  });

  testWidgets('the anchor is muted while the menu is open', (tester) async {
    await pumpScreen(tester, at(Alignment.topLeft), tickersEnabled: true);
    Color anchorColor() =>
        tester
            .widget<Icon>(
              find
                  .descendant(
                    of: find.byType(InkWell).first,
                    matching: find.byType(Icon),
                  )
                  .first,
            )
            .color!;

    expect(anchorColor(), colors.fg);

    await tester.tap(find.byType(GlitchOptionsMenu));
    await tester.pumpAndSettle();

    expect(anchorColor(), colors.mutedFg);
  });

  testWidgets('choosing an item runs it and closes the menu', (tester) async {
    await open(tester, Alignment.topLeft);

    await tester.tap(find.text('Rename'));
    await tester.pumpAndSettle();

    expect(chosen, 'Rename');
    expect(find.byType(GlitchMenuPanel), findsNothing);
  });

  testWidgets('a click outside closes it', (tester) async {
    await open(tester, Alignment.topLeft);

    await tester.tapAt(const Offset(300, 600));
    await tester.pumpAndSettle();

    expect(find.byType(GlitchMenuPanel), findsNothing);
  });

  testWidgets('Escape closes it', (tester) async {
    await open(tester, Alignment.topLeft);

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();

    expect(find.byType(GlitchMenuPanel), findsNothing);
  });

  group("the system's Back", () {
    Future<void> press(WidgetTester tester) async {
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
    }

    /// What Android is told, in order: whether the app takes the next Back.
    List<Object?> listenForHandledBack(WidgetTester tester) {
      final handled = <Object?>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'SystemNavigator.setFrameworkHandlesBack') {
            handled.add(call.arguments);
          }
          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      return handled;
    }

    /// Opens the menu by a tap over a page with a [PopScope] of its own, and
    /// answers how often a Back reached that one.
    Future<int Function()> openOverGuardedPage(
      WidgetTester tester, {
      ShellMode mode = ShellMode.mobile,
    }) async {
      var reached = 0;
      await pumpScreen(
        tester,
        PopScope(
          canPop: false,
          onPopInvokedWithResult: (_, _) => reached++,
          child: at(Alignment.topLeft),
        ),
        mode: mode,
        tickersEnabled: true,
      );
      await tester.tap(find.byType(GlitchOptionsMenu));
      await tester.pumpAndSettle();
      expect(find.text('Rename'), findsOneWidget);
      return () => reached;
    }

    for (final mode in [ShellMode.mobile, ShellMode.tablet]) {
      testWidgets('closes the menu and nothing behind it on ${mode.name}', (
        tester,
      ) async {
        final reached = await openOverGuardedPage(tester, mode: mode);

        await press(tester);
        expect(find.text('Rename'), findsNothing);
        expect(reached(), 0);
        final focus = FocusManager.instance.primaryFocus!;
        expect(
          find.descendant(
            of: find.byType(GlitchOptionsMenu),
            matching: find.byElementPredicate((e) => e == focus.context),
          ),
          findsOneWidget,
          reason: 'the focus is back on the trigger',
        );

        await press(tester);
        expect(reached(), 1);
      });
    }

    for (final (name, show) in [
      ('sheet', showGlitchSheet<void>),
      ('drawer', showGlitchDrawer<void>),
    ]) {
      testWidgets('closes the menu and then the $name it is in', (
        tester,
      ) async {
        await pumpScreen(
          tester,
          Builder(
            builder:
                (context) => GestureDetector(
                  onTap:
                      () => show(
                        context,
                        builder:
                            (_) => GlitchPanelContent(
                              title: 'Container',
                              body: at(Alignment.topLeft),
                            ),
                      ),
                  child: const Text('open'),
                ),
          ),
          tickersEnabled: true,
        );
        await tester.tap(find.text('open'));
        await tester.pumpAndSettle();
        await tester.tap(find.byType(GlitchOptionsMenu));
        await tester.pumpAndSettle();
        expect(find.text('Rename'), findsOneWidget);

        await press(tester);
        expect(find.text('Rename'), findsNothing);
        expect(find.text('Container'), findsOneWidget);

        await press(tester);
        expect(find.text('Container'), findsNothing);
      });
    }

    testWidgets('goes to a page that came over the open menu', (tester) async {
      await openOverGuardedPage(tester);
      unawaited(
        Navigator.of(tester.element(find.byType(GlitchOptionsMenu))).push(
          PageRouteBuilder<void>(pageBuilder: (_, _, _) => const Text('over')),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('over'), findsOneWidget);

      await press(tester);
      expect(find.text('over'), findsNothing);
      expect(find.text('Rename'), findsOneWidget);
    });

    testWidgets('comes to the app while the menu is open, as the predictive '
        'gesture too', (tester) async {
      final handled = listenForHandledBack(tester);
      Future<void> gesture(String method, [Object? arguments]) async {
        await tester.binding.defaultBinaryMessenger.handlePlatformMessage(
          SystemChannels.backGesture.name,
          const StandardMethodCodec().encodeMethodCall(
            MethodCall(method, arguments),
          ),
          (_) {},
        );
        await tester.pumpAndSettle();
      }

      await open(tester, Alignment.topLeft);
      expect(handled.last, isTrue);

      await gesture('startBackGesture', <String, Object?>{
        'touchOffset': <double>[5, 300],
        'progress': 0.0,
        'swipeEdge': 0,
      });
      await gesture('commitBackGesture');

      expect(find.text('Rename'), findsNothing);
      expect(handled.last, isFalse);
    });

    testWidgets('comes to the app still, once a page over the open menu is '
        'gone', (tester) async {
      final handled = listenForHandledBack(tester);
      await open(tester, Alignment.topLeft);
      unawaited(
        Navigator.of(tester.element(find.byType(GlitchOptionsMenu))).push(
          PageRouteBuilder<void>(pageBuilder: (_, _, _) => const Text('over')),
        ),
      );
      await tester.pumpAndSettle();
      await press(tester);
      expect(find.text('over'), findsNothing);
      expect(find.text('Rename'), findsOneWidget);
      expect(handled.last, isTrue);

      await press(tester);
      expect(find.text('Rename'), findsNothing);
      expect(handled.last, isFalse);
    });

    testWidgets('comes to the app until the last of two is closed', (
      tester,
    ) async {
      final handled = listenForHandledBack(tester);
      await pumpScreen(tester, const Text('page'), tickersEnabled: true);
      final page = tester.element(find.text('page'));
      final first = OverlayBack(() {})..hold(page);
      final second = OverlayBack(() {})..hold(page);
      addTearDown(first.release);
      addTearDown(second.release);
      await tester.pump();

      second.release();
      await tester.pump();
      expect(handled.last, isTrue);

      first.release();
      await tester.pump();
      expect(handled.last, isFalse);
    });
  });

  testWidgets('a menu opened with the mouse after Tab holds the focus', (
    tester,
  ) async {
    final earlier = FocusNode();
    addTearDown(earlier.dispose);
    await pumpScreen(
      tester,
      Column(
        children: [
          Focus(
            focusNode: earlier,
            autofocus: true,
            child: const SizedBox.square(dimension: 24),
          ),
          Align(
            alignment: Alignment.topLeft,
            child: GlitchOptionsMenu(items: items()),
          ),
        ],
      ),
      tickersEnabled: true,
    );
    await tester.pump();
    expect(earlier.hasFocus, isTrue);

    await tester.tap(find.byType(GlitchOptionsMenu));
    await tester.pumpAndSettle();

    expect(find.byType(GlitchMenuPanel), findsOneWidget);
    expect(earlier.hasFocus, isFalse);
    expect(_menuHoldsFocus(), isTrue);

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pump();
    expect(menuItemInFocus(), 'Rename');

    for (final item in ['Delete', 'Rename']) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(menuItemInFocus(), item);
    }
    await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
    await tester.pump();
    expect(menuItemInFocus(), 'Delete');

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();

    expect(find.byType(GlitchMenuPanel), findsNothing);
    expect(earlier.hasFocus, isFalse);
    expect(
      FocusManager.instance.primaryFocus?.context
          ?.findAncestorWidgetOfExactType<GlitchOptionsMenu>(),
      isNotNull,
    );
  });

  testWidgets('a screen reader closes the menu by its scrim', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpScreen(tester, at(Alignment.topLeft), tickersEnabled: true);
    await tester.tap(find.byType(GlitchOptionsMenu));
    await tester.pumpAndSettle();

    tester.semantics.tap(find.semantics.byLabel(_labels.accessibility.close));
    await tester.pumpAndSettle();

    expect(find.byType(GlitchMenuPanel), findsNothing);
    handle.dispose();
  });

  testWidgets('arrows walk down and up across the items and Enter chooses', (
    tester,
  ) async {
    final picked = <String>[];
    await pumpScreen(
      tester,
      Align(
        alignment: Alignment.topLeft,
        child: GlitchOptionsMenu(
          items: [
            for (final label in const ['One', 'Two', 'Three'])
              GlitchMenuItem(label: label, onSelected: () => picked.add(label)),
          ],
        ),
      ),
      tickersEnabled: true,
    );
    await tester.tap(find.byType(GlitchOptionsMenu));
    await tester.pumpAndSettle();

    final visited = <String?>[];
    for (final key in [
      LogicalKeyboardKey.arrowDown,
      LogicalKeyboardKey.arrowDown,
      LogicalKeyboardKey.arrowDown,
      LogicalKeyboardKey.arrowUp,
    ]) {
      await tester.sendKeyEvent(key);
      await tester.pump();
      visited.add(menuItemInFocus());
    }

    expect(visited, ['One', 'Two', 'Three', 'Two']);

    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();

    expect(picked, ['Two']);
  });

  group('the keyboard ring of the trigger', () {
    testWidgets('stands whole above the row below', (tester) async {
      const column = Key('rows');
      await pumpScreen(
        tester,
        Align(
          alignment: Alignment.topLeft,
          child: Column(
            key: column,
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var row = 0; row < 2; row++)
                Container(
                  height: 32,
                  color: colors.surface,
                  child: Row(children: [GlitchOptionsMenu(items: items())]),
                ),
            ],
          ),
        ),
        mode: ShellMode.desktopAdvanced,
      );

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();

      final ring = find.byType(GlitchFocusRing);
      expect(ring, findsOneWidget);
      // A ring painted as part of the column comes before the second row and
      // is covered by it.
      final rows = tester.renderObject(find.byKey(column));
      RenderObject? ancestor = tester.renderObject(ring);
      while (ancestor != null && ancestor != rows) {
        ancestor = ancestor.parent;
      }
      expect(ancestor, isNull);
      expect(
        tester.getRect(ring),
        tester
            .getRect(find.byType(GlitchOptionsMenu).first)
            .inflate(GlitchFocusRing.reach(const GlitchMetrics())),
      );
    });
  });

  group('the keyboard ring of a trigger in a scroll view', () {
    const viewportKey = Key('viewport');
    late ScrollController controller;
    setUp(() => controller = ScrollController());
    tearDown(() => controller.dispose());

    Future<void> pumpScrolling(WidgetTester tester) async {
      await pumpScreen(
        tester,
        Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            key: viewportKey,
            height: 100,
            child: SingleChildScrollView(
              controller: controller,
              child: Column(
                children: [
                  for (var row = 0; row < 20; row++)
                    SizedBox(
                      height: 32,
                      child: Row(children: [GlitchOptionsMenu(items: items())]),
                    ),
                ],
              ),
            ),
          ),
        ),
        mode: ShellMode.desktopAdvanced,
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
    }

    testWidgets('is cut to the viewport while the trigger is partly out', (
      tester,
    ) async {
      await pumpScrolling(tester);
      controller.jumpTo(20);
      await tester.pump();

      final viewport = tester.getRect(find.byKey(viewportKey));
      final reach = GlitchFocusRing.reach(
        tester.element(find.byKey(viewportKey)).tokens.metrics,
      );
      expect(
        ringClip(tester),
        Rect.fromLTRB(
          viewport.left - reach,
          viewport.top,
          viewport.right + reach,
          viewport.bottom,
        ),
      );
    });

    testWidgets('is not drawn once the trigger is wholly out', (tester) async {
      await pumpScrolling(tester);
      controller.jumpTo(400);
      await tester.pump();

      expect(ringClip(tester), Rect.zero);
    });
  });

  group('the keyboard ring', () {
    /// The rows the panel's ring layer is currently attached to.
    Finder ringedRows(WidgetTester tester) {
      final ring = tester.widget<CompositedTransformFollower>(
        find.byType(CompositedTransformFollower),
      );
      return find.byWidgetPredicate(
        (widget) =>
            widget is CompositedTransformTarget && widget.link == ring.link,
      );
    }

    testWidgets('is not drawn on a menu a mouse click opened on Windows', (
      tester,
    ) async {
      // A click leaves a desktop's focus highlight in keyboard mode, so the
      // ring has to follow how the anchor was activated, not the mode.
      debugDefaultTargetPlatformOverride = TargetPlatform.windows;
      try {
        await pumpScreen(tester, at(Alignment.topLeft), tickersEnabled: true);

        final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
        addTearDown(mouse.removePointer);
        final anchor = tester.getCenter(find.byType(GlitchOptionsMenu));
        await mouse.addPointer(location: anchor);
        await mouse.down(anchor);
        await mouse.up();
        await tester.pumpAndSettle();

        expect(find.byType(GlitchMenuPanel), findsOneWidget);
        expect(ringedRows(tester), findsNothing);
      } finally {
        debugDefaultTargetPlatformOverride = null;
      }
    });

    testWidgets('is drawn on the first item of a menu opened with Enter', (
      tester,
    ) async {
      await pumpScreen(tester, at(Alignment.topLeft), tickersEnabled: true);

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();

      expect(ringedRows(tester), findsOneWidget);
    });

    // A golden at the menu's size cannot tell which of the two is on top where
    // they meet, a single pixel.
    testWidgets('lies whole over the panel border where they meet', (
      tester,
    ) async {
      await pumpScreen(tester, at(Alignment.topLeft), tickersEnabled: true);

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();

      final panel = panelRect(tester);
      final ring = tester.getRect(find.byType(GlitchFocusRing));
      expect(
        ring.left,
        lessThanOrEqualTo(panel.left + 1),
        reason: 'the ring reaches the border',
      );

      final pixels = await captureScreenPixels(tester);
      final colour = pixels.at(panel.left.round(), ring.center.dy.round());
      expect(colour.toARGB32(), colors.focus.toARGB32());
    });
  });

  testWidgets('an item tapped twice during the hide runs once', (tester) async {
    await open(tester, Alignment.topLeft);
    final item = tester.getCenter(find.text('Rename'));

    await tester.tapAt(item);
    await tester.pump(const Duration(milliseconds: 20));
    await tester.tapAt(item);
    await tester.pumpAndSettle();

    expect(calls, 1);
  });

  testWidgets('only the current choice carries a check', (tester) async {
    await pumpScreen(
      tester,
      Align(
        alignment: Alignment.topLeft,
        child: GlitchOptionsMenu(
          items: [
            GlitchMenuItem(label: 'Default', onSelected: () {}),
            GlitchMenuItem(label: 'Random', checked: true, onSelected: () {}),
          ],
        ),
      ),
      tickersEnabled: true,
    );
    await tester.tap(find.byType(GlitchOptionsMenu));
    await tester.pumpAndSettle();

    Finder checkIn(String label) => find.descendant(
      of: find.ancestor(
        of: find.text(label),
        matching: find.byType(GlitchMenuRow),
      ),
      matching: find.byType(Icon),
    );

    expect(checkIn('Default'), findsNothing);
    expect(tester.widget<Icon>(checkIn('Random')).color, colors.accentGreen);
  });

  group('opened from code', () {
    final controller = GlitchMenuController();
    final openChanges = <bool>[];

    // The panel's reveal and the tap's ripple need live tickers.
    Future<void> pumpControlled(WidgetTester tester) => pumpScreen(
      tester,
      Align(
        alignment: Alignment.topCenter,
        child: GlitchOptionsMenu(
          controller: controller,
          onOpenChanged: openChanges.add,
          items: items(),
        ),
      ),
      tickersEnabled: true,
    );

    setUp(openChanges.clear);

    testWidgets('puts the right edge on the trigger, 4 below', (tester) async {
      await pumpControlled(tester);
      expect(controller.isAttached, isTrue);

      controller.open();
      await tester.pumpAndSettle();

      final trigger = tester.getRect(find.byType(GlitchOptionsMenu));
      expect(panelRect(tester).top, trigger.bottom + anchorGap);
      expect(panelRect(tester).right, trigger.right);
    });

    testWidgets('leaves a click on the trigger with the left edges flush', (
      tester,
    ) async {
      await pumpControlled(tester);

      await tester.tap(find.byType(GlitchOptionsMenu));
      await tester.pumpAndSettle();

      expect(
        panelRect(tester).left,
        tester.getRect(find.byType(GlitchOptionsMenu)).left,
      );
    });

    testWidgets('says when the panel opens and when it has closed', (
      tester,
    ) async {
      await pumpControlled(tester);

      controller.open();
      await tester.pumpAndSettle();
      expect(openChanges, [true]);

      await tester.tap(find.text('Rename'));
      await tester.pumpAndSettle();
      expect(openChanges, [true, false]);
    });

    testWidgets('does nothing when asked to open an open panel', (
      tester,
    ) async {
      await pumpControlled(tester);

      controller.open();
      controller.open();
      await tester.pumpAndSettle();

      expect(openChanges, [true]);
    });
  });
}
