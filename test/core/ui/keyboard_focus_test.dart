// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/theme/glitch_tokens.dart';
import 'package:glitch_vpn/core/ui/chevron_text_button.dart';
import 'package:glitch_vpn/core/ui/connect_button.dart';
import 'package:glitch_vpn/core/ui/mascot_look.dart';
import 'package:glitch_vpn/core/ui/visor_focus_ring.dart';
import 'package:glitch_vpn/data/live_session.dart';
import 'package:glitch_vpn/core/ui/glitch_button.dart';
import 'package:glitch_vpn/core/ui/glitch_options_menu.dart';
import 'package:glitch_vpn/core/ui/glitch_segmented.dart';
import 'package:glitch_vpn/core/ui/glitch_select.dart';
import 'package:glitch_vpn/core/ui/glitch_settings_group.dart';
import 'package:glitch_vpn/core/ui/glitch_surface.dart';
import 'package:glitch_vpn/core/ui/glitch_tap_target.dart';
import 'package:glitch_vpn/core/ui/keyboard_focus.dart';

import '../../support/focus_ring.dart';
import '../../support/pump_screen.dart';

void main() {
  setUpAll(loadAppFonts);

  final signal = GlitchFocusVisibility.instance;

  setUp(signal.reset);

  Finder ring() => focusRing();

  Future<void> press(WidgetTester tester, LogicalKeyboardKey key) async {
    await tester.sendKeyEvent(key);
    await tester.pumpAndSettle();
  }

  group('GlitchFocusVisibility', () {
    Future<void> pumpReader(WidgetTester tester) => pumpScreen(
      tester,
      Align(
        alignment: Alignment.topLeft,
        child: GlitchKeyboardFocus(
          builder:
              (context, focused) => Focus(
                autofocus: true,
                child: Text(focused ? 'ringed' : 'plain'),
              ),
        ),
      ),
    );

    testWidgets('starts hidden, so a control focused by the program shows '
        'no ring', (tester) async {
      await pumpReader(tester);

      expect(find.text('plain'), findsOneWidget);
      expect(signal.visible, isFalse);
    });

    testWidgets('turns on at each navigation and activation key', (
      tester,
    ) async {
      await pumpReader(tester);

      for (final key in [
        LogicalKeyboardKey.tab,
        LogicalKeyboardKey.arrowUp,
        LogicalKeyboardKey.arrowDown,
        LogicalKeyboardKey.arrowLeft,
        LogicalKeyboardKey.arrowRight,
        LogicalKeyboardKey.enter,
        LogicalKeyboardKey.numpadEnter,
        LogicalKeyboardKey.space,
      ]) {
        signal.reset();
        await press(tester, key);
        expect(signal.visible, isTrue, reason: key.debugName);
      }
      expect(find.text('ringed'), findsOneWidget);
    });

    testWidgets('ignores a key that navigates nothing', (tester) async {
      await pumpReader(tester);

      await press(tester, LogicalKeyboardKey.keyA);
      await press(tester, LogicalKeyboardKey.shiftLeft);

      expect(signal.visible, isFalse);
    });

    testWidgets('turns off at a touch, and at a mouse click', (tester) async {
      await pumpReader(tester);

      await press(tester, LogicalKeyboardKey.tab);
      expect(find.text('ringed'), findsOneWidget);
      await tester.tapAt(const Offset(200, 400));
      await tester.pumpAndSettle();
      expect(find.text('plain'), findsOneWidget);

      await press(tester, LogicalKeyboardKey.tab);
      expect(find.text('ringed'), findsOneWidget);
      await clickAt(tester, const Offset(200, 400));
      expect(find.text('plain'), findsOneWidget);
    });

    testWidgets('stays on while the mouse only moves', (tester) async {
      await pumpReader(tester);
      await press(tester, LogicalKeyboardKey.tab);

      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      addTearDown(mouse.removePointer);
      await mouse.addPointer(location: Offset.zero);
      await mouse.moveTo(const Offset(200, 400));
      await tester.pumpAndSettle();

      expect(find.text('ringed'), findsOneWidget);
    });
  });

  group('a control the keyboard reaches draws the ring, and a click or a tap '
      'draws none', () {
    final controls = <String, ({Widget Function() build, Finder target})>{
      'GlitchButton': (
        build: () => GlitchButton.primary(label: 'Go', onPressed: () {}),
        target: find.byType(GlitchButton),
      ),
      'GlitchSelect': (
        build:
            () => SizedBox(
              width: 300,
              child: GlitchSelect<int>(
                value: 1,
                options: const [
                  (value: 1, label: 'One'),
                  (value: 2, label: 'Two'),
                ],
                onChanged: (_) {},
              ),
            ),
        target: find.byType(GlitchSelect<int>),
      ),
      'GlitchSegmented': (
        build:
            () => GlitchSegmented<String>(
              selected: 'a',
              onSelected: (_) {},
              options: const [
                GlitchSegment(value: 'a', label: 'AUTO'),
                GlitchSegment(value: 'b', label: 'XRAY'),
              ],
            ),
        target: find.byType(GlitchSegmented<String>),
      ),
      'GlitchSettingsRow': (
        build:
            () => Builder(
              builder:
                  (context) => GlitchSettingsGroup(
                    children: [
                      GlitchSettingsRow(
                        icon: context.tokens.icons.routing,
                        label: 'Row',
                        trail: GlitchRowTrail.link,
                        onTap: () {},
                      ),
                    ],
                  ),
            ),
        target: find.byType(GlitchSettingsRow),
      ),
      'GlitchSurface': (
        build:
            () => Builder(
              builder:
                  (context) => GlitchSurface(
                    calm: context.tokens.colors.surface,
                    onTap: () {},
                    decoration: (fill, _) => BoxDecoration(color: fill),
                    child: const SizedBox(width: 120, height: 40),
                  ),
            ),
        target: find.byType(GlitchSurface),
      ),
      'GlitchSurface standing off its box': (
        build:
            () => Padding(
              padding: const EdgeInsets.all(8),
              child: Builder(
                builder:
                    (context) => GlitchSurface(
                      calm: context.tokens.colors.bg,
                      focus: GlitchSurfaceFocus.outside,
                      onTap: () {},
                      decoration: (fill, _) => BoxDecoration(color: fill),
                      child: const SizedBox(width: 120, height: 40),
                    ),
              ),
            ),
        target: find.byType(GlitchSurface),
      ),
      'GlitchTapTarget': (
        build:
            () => GlitchTapTarget(
              onTap: () {},
              focus: GlitchSurfaceFocus.outside,
              radius: 8,
              child: const SizedBox(width: 120, height: 40),
            ),
        target: find.byType(GlitchTapTarget),
      ),
      'ChevronTextButton': (
        build:
            () => Builder(
              builder:
                  (context) => ChevronTextButton(
                    label: 'More',
                    icon: context.tokens.icons.chevronDown,
                    calm: context.tokens.colors.bg,
                    onTap: () {},
                  ),
            ),
        target: find.byType(ChevronTextButton),
      ),
      'ConnectButton': (
        build:
            () => Padding(
              padding: const EdgeInsets.all(24),
              child: ConnectButton(
                phase: ConnectionPhase.disconnected,
                look: const MascotLook(label: 'Connect'),
                slotWidth: MascotLook.defaultWidth,
                animate: false,
                onPressed: () {},
              ),
            ),
        target: find.byType(ConnectButton),
      ),
      'GlitchOptionsMenu': (
        build:
            () => GlitchOptionsMenu(
              items: [GlitchMenuItem(label: 'Rename', onSelected: () {})],
            ),
        target: find.byType(GlitchOptionsMenu),
      ),
    };

    for (final MapEntry(key: name, value: control) in controls.entries) {
      Future<void> pumpControl(WidgetTester tester) => pumpScreen(
        tester,
        Align(alignment: Alignment.topLeft, child: control.build()),
        // The menus open and the ink lands on live tickers.
        tickersEnabled: true,
      );

      // The mascot's ring is F4's, in the visor's own shape.
      final controlRing =
          name == 'ConnectButton' ? find.byType(VisorFocusRing) : ring();

      // The ring layer a menu's panel carries is not the control's own.
      int ringsOnControl() =>
          find
              .descendant(of: control.target, matching: controlRing)
              .evaluate()
              .length -
          find
              .descendant(of: find.byType(GlitchMenuPanel), matching: ring())
              .evaluate()
              .length;

      testWidgets('$name: Tab draws it', (tester) async {
        await pumpControl(tester);
        expect(ringsOnControl(), 0);

        await press(tester, LogicalKeyboardKey.tab);

        expect(ringsOnControl(), 1);
      });

      testWidgets('$name: a touch away from it takes it off', (tester) async {
        await pumpControl(tester);
        await press(tester, LogicalKeyboardKey.tab);
        expect(ringsOnControl(), 1);

        await tester.tapAt(const Offset(200, 700));
        await tester.pumpAndSettle();

        expect(ringsOnControl(), 0);
      });

      testWidgets('$name: a mouse click on it leaves no ring', (tester) async {
        await pumpControl(tester);
        await press(tester, LogicalKeyboardKey.tab);
        expect(ringsOnControl(), 1);

        final at = tester.getCenter(control.target);
        if (name == 'ConnectButton') {
          // Not clickAt: it settles, and a hovered ConnectButton cycles for as
          // long as the pointer stays.
          final mouse = await tester.createGesture(
            kind: PointerDeviceKind.mouse,
          );
          addTearDown(mouse.removePointer);
          await mouse.addPointer(location: at);
          await mouse.down(at);
          await mouse.up();
          await tester.pump(const Duration(milliseconds: 300));
        } else {
          await clickAt(tester, at);
        }

        expect(ringsOnControl(), 0);
      });

      testWidgets('$name: a touch on it, with nothing focused before, draws '
          'none', (tester) async {
        await pumpControl(tester);

        await tester.tap(control.target);
        await tester.pumpAndSettle();

        expect(ringsOnControl(), 0);
      });
    }
  });

  group('GlitchRevealKeyboardFocus', () {
    final outside = FocusNode();
    final first = FocusNode();

    Future<void> pumpList(WidgetTester tester, {required bool reveal}) async {
      final list = SingleChildScrollView(
        child: Column(
          children: [
            for (var index = 0; index < 30; index++)
              SizedBox(
                height: 80,
                child: Focus(
                  focusNode: index == 0 ? first : null,
                  child: Text('row $index'),
                ),
              ),
          ],
        ),
      );
      await pumpScreen(
        tester,
        Column(
          children: [
            Expanded(
              child: reveal ? GlitchRevealKeyboardFocus(child: list) : list,
            ),
            Focus(focusNode: outside, child: const Text('outside')),
          ],
        ),
      );
      await tester.drag(
        find.byType(SingleChildScrollView),
        const Offset(0, -5000),
      );
      await tester.pumpAndSettle();
      outside.requestFocus();
      await tester.pump();
    }

    // Tab moving focus in from outside, with the keyboard the last input.
    Future<void> enterFirstRow(WidgetTester tester) async {
      signal.onKey(
        KeyDownEvent(
          physicalKey: PhysicalKeyboardKey.tab,
          logicalKey: LogicalKeyboardKey.tab,
          timeStamp: Duration.zero,
        ),
      );
      first.requestFocus();
      await tester.pumpAndSettle();
    }

    bool firstRowOnScreen(WidgetTester tester) {
      final viewport = tester.getRect(find.byType(SingleChildScrollView));
      return viewport.contains(first.rect.center);
    }

    double scrollPixels(WidgetTester tester) =>
        tester.state<ScrollableState>(find.byType(Scrollable)).position.pixels;

    testWidgets('Tab from outside into a control above the view scrolls it '
        'into view', (tester) async {
      await pumpList(tester, reveal: true);

      await enterFirstRow(tester);

      expect(first.hasPrimaryFocus, isTrue);
      expect(firstRowOnScreen(tester), isTrue);
    });

    testWidgets('without it that control takes focus out of view', (
      tester,
    ) async {
      await pumpList(tester, reveal: false);

      await enterFirstRow(tester);

      expect(first.hasPrimaryFocus, isTrue);
      expect(firstRowOnScreen(tester), isFalse);
    });

    testWidgets('a click into a control does not scroll', (tester) async {
      await pumpList(tester, reveal: true);
      final before = scrollPixels(tester);

      await clickAt(tester, tester.getCenter(find.text('row 29')));

      expect(scrollPixels(tester), before);
    });
  });
}
