// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/app/shell/bottom_bar.dart';
import 'package:glitch_vpn/app/shell/glitch_shell.dart';
import 'package:glitch_vpn/app/shell/glitch_top_bar.dart';
import 'package:glitch_vpn/app/shell/shell_destination.dart';
import 'package:glitch_vpn/core/layout/shell_mode.dart';
import 'package:glitch_vpn/core/theme/glitch_tokens.dart';
import 'package:glitch_vpn/core/ui/glitch/glitch_animator.dart';
import 'package:glitch_vpn/core/ui/glitch_button.dart';
import 'package:glitch_vpn/core/ui/glitch_pushed_screen.dart';

import '../../support/pump_screen.dart';

const _bodyKey = Key('shell-body');
const _statusBar = EdgeInsets.only(top: 48);

Widget _shell({
  VoidCallback? onDragWindow,
  VoidCallback? onMinimize,
  VoidCallback? onClose,
}) => Builder(
  builder:
      (context) => MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(padding: _statusBar, viewPadding: _statusBar),
        child: GlitchShell(
          selected: ShellDestination.home,
          onSelected: (_) {},
          onToggleTheme: () {},
          onAdd: () {},
          onDragWindow: onDragWindow,
          onMinimize: onMinimize,
          onClose: onClose,
          body: const SizedBox.expand(key: _bodyKey),
        ),
      ),
);

Finder _inTopBar(Finder matching) =>
    find.descendant(of: find.byType(GlitchTopBar), matching: matching);

Finder _glyph(WidgetTester tester, IconData Function(GlitchTokens) role) =>
    _inTopBar(
      find.byIcon(role(tester.element(find.byType(GlitchTopBar)).tokens)),
    );

void main() {
  setUpAll(loadAppFonts);

  // The goldens zero the view padding out, so a body paying the status bar
  // twice is invisible to them: it only shows up as a dead band under the top
  // bar on a device that has one.
  for (final entry in goldenShells.entries) {
    testWidgets('the body starts at the top bar on ${entry.key}', (
      tester,
    ) async {
      await pumpScreen(tester, _shell(), mode: entry.value);

      expect(
        tester.getRect(find.byKey(_bodyKey)).top,
        tester.getRect(find.byType(GlitchTopBar)).bottom,
      );
    });
  }

  // A page whose root is a scroll view shrinks to its content, so a body given
  // a loose height sits in the middle of the area instead of at its top.
  testWidgets('a short scroll-view body fills the height right of the rail', (
    tester,
  ) async {
    await pumpScreen(
      tester,
      GlitchShell(
        selected: ShellDestination.home,
        onSelected: (_) {},
        onToggleTheme: () {},
        onAdd: () {},
        body: const SingleChildScrollView(
          child: SizedBox(key: _bodyKey, height: 40),
        ),
      ),
      mode: ShellMode.desktopSimple,
    );

    expect(
      tester.getRect(find.byKey(_bodyKey)).top,
      tester.getRect(find.byType(GlitchTopBar)).bottom,
    );
  });

  testWidgets("the phone's top bar is K1's 56 and the desktop's 40", (
    tester,
  ) async {
    await pumpScreen(tester, _shell());
    expect(tester.getSize(find.byType(GlitchTopBar)).height, 56);

    await pumpScreen(tester, _shell(), mode: ShellMode.desktopSimple);
    expect(tester.getSize(find.byType(GlitchTopBar)).height, 40);
  });

  // The raster is whole device pixels, so the logo's height lands within half
  // a pixel of K1's 16.4 and it stays centred in the bar.
  testWidgets("the logo stands K1's 20 from the left, centred in the 40 bar", (
    tester,
  ) async {
    await pumpScreen(tester, _shell(), mode: ShellMode.desktopSimple);

    final bar = tester.getRect(find.byType(GlitchTopBar));
    final logo = tester.getRect(_inTopBar(find.byType(GlitchAnimator)));
    expect(logo.left - bar.left, 20);
    expect(logo.height, closeTo(16.4, 0.5));
    expect(logo.top - bar.top, closeTo(bar.bottom - logo.bottom, 0.01));
    expect(logo.top - bar.top, greaterThan(11));
  });

  testWidgets('the top bar still clears the status bar', (tester) async {
    await pumpScreen(tester, _shell());

    expect(tester.getRect(find.byType(GlitchTopBar)).top, _statusBar.top);
  });

  group("the phone's floating bar", () {
    const keyboardHeight = 300.0;
    const fieldKey = Key('shell-field');

    Widget shellWithField({required double keyboard}) => Builder(
      builder:
          (context) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(viewInsets: EdgeInsets.only(bottom: keyboard)),
            child: GlitchShell(
              selected: ShellDestination.home,
              onSelected: (_) {},
              onToggleTheme: () {},
              body: const Align(
                alignment: Alignment.bottomCenter,
                child: SizedBox(key: fieldKey, height: 48, width: 200),
              ),
            ),
          ),
    );

    testWidgets('floats over the body while no keyboard is up', (tester) async {
      await pumpScreen(tester, shellWithField(keyboard: 0));

      expect(find.byType(GlitchBottomBar), findsOneWidget);
    });

    testWidgets('leaves a field the keyboard raised uncovered', (tester) async {
      await pumpScreen(tester, shellWithField(keyboard: keyboardHeight));

      final bar = find.byType(GlitchBottomBar);
      final field = tester.getRect(find.byKey(fieldKey));
      expect(
        bar.evaluate().isEmpty || !tester.getRect(bar).overlaps(field),
        isTrue,
      );
      expect(find.byType(GlitchBottomBar), findsNothing);
    });
  });

  group('a pushed screen', () {
    Widget pushed() => Builder(
      builder:
          (context) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(padding: _statusBar, viewPadding: _statusBar),
            child: GlitchShell(
              selected: ShellDestination.settings,
              onSelected: (_) {},
              onToggleTheme: () {},
              body: GlitchPushedScreen(
                title: 'Logs',
                onBack: () {},
                body: const SizedBox.expand(key: _bodyKey),
              ),
            ),
          ),
    );

    testWidgets('paints its header behind the status bar of the phone', (
      tester,
    ) async {
      await pumpScreen(tester, pushed());
      await tester.pump();

      expect(find.byType(GlitchTopBar), findsNothing);
      expect(tester.getTopLeft(find.byType(GlitchPushedScreen)).dy, 0);

      final header = find.descendant(
        of: find.byType(GlitchPushedScreen),
        matching: find.byType(ColoredBox),
      );
      final surface = tester.element(header.first).tokens.colors.surface;
      expect(tester.widget<ColoredBox>(header.first).color, surface);
      expect(
        tester.getSize(header.first).height,
        _statusBar.top + 56,
        reason: 'the header owns the status bar inset and keeps its 56',
      );
      expect(
        tester
            .getTopLeft(
              find.byIcon(tester.element(header.first).tokens.icons.collapse),
            )
            .dy,
        greaterThanOrEqualTo(_statusBar.top),
      );
    });

    testWidgets('leaves the desktop top bar, which holds the window controls', (
      tester,
    ) async {
      await pumpScreen(tester, pushed(), mode: ShellMode.desktopAdvanced);
      await tester.pump();

      expect(find.byType(GlitchTopBar), findsOneWidget);
    });
  });

  testWidgets('the window controls answer with their own callbacks', (
    tester,
  ) async {
    final pressed = <String>[];
    await pumpScreen(
      tester,
      _shell(
        onMinimize: () => pressed.add('minimize'),
        onClose: () => pressed.add('close'),
      ),
      mode: ShellMode.desktopSimple,
    );

    await tester.tap(_glyph(tester, (tokens) => tokens.icons.minimize));
    await tester.tap(_glyph(tester, (tokens) => tokens.icons.close));

    expect(pressed, ['minimize', 'close']);
  });

  testWidgets('the phone draws no window controls', (tester) async {
    await pumpScreen(tester, _shell(onMinimize: () {}, onClose: () {}));

    expect(_glyph(tester, (tokens) => tokens.icons.minimize), findsNothing);
    expect(_glyph(tester, (tokens) => tokens.icons.close), findsNothing);
  });

  // A frameless window moves only where the app starts a drag, and a golden
  // cannot see where that is: this holds the drag to the bar's empty part, so
  // a press on a control is never taken for a move.
  group('the drag area', () {
    Future<List<Rect>> dragAreas(WidgetTester tester) async {
      await pumpScreen(
        tester,
        _shell(onDragWindow: () {}, onMinimize: () {}, onClose: () {}),
        mode: ShellMode.desktopSimple,
      );
      return _inTopBar(find.byType(GestureDetector))
          .evaluate()
          .where(
            (element) => (element.widget as GestureDetector).onPanStart != null,
          )
          .map((element) => tester.getRect(find.byWidget(element.widget)))
          .toList();
    }

    testWidgets('covers the bar from its edge to the first control', (
      tester,
    ) async {
      final areas = await dragAreas(tester);
      final bar = tester.getRect(find.byType(GlitchTopBar));
      final firstControl = tester.getRect(
        _inTopBar(find.byType(GlitchButton)).first,
      );

      expect(
        areas,
        contains(
          predicate<Rect>(
            (area) =>
                area.left == bar.left &&
                area.right == firstControl.left &&
                area.height == bar.height,
          ),
        ),
      );
    });

    testWidgets('lies over no control', (tester) async {
      final areas = await dragAreas(tester);
      final controls = [
        for (final element
            in _inTopBar(find.byType(InkWell)).evaluate().toList())
          tester.getRect(find.byWidget(element.widget)),
      ];

      expect(controls, hasLength(4));
      for (final area in areas) {
        for (final control in controls) {
          expect(
            area.overlaps(control),
            isFalse,
            reason: '$area overlaps the control at $control',
          );
        }
      }
    });

    testWidgets('a drag on the empty part moves the window', (tester) async {
      var drags = 0;
      await pumpScreen(
        tester,
        _shell(onDragWindow: () => drags++, onMinimize: () {}, onClose: () {}),
        mode: ShellMode.desktopSimple,
      );

      final bar = tester.getRect(find.byType(GlitchTopBar));
      final firstControl = tester.getRect(
        _inTopBar(find.byType(GlitchButton)).first,
      );
      await tester.dragFrom(
        Offset(firstControl.left - 40, bar.center.dy),
        const Offset(120, 40),
      );
      await tester.dragFrom(firstControl.center, const Offset(120, 40));

      expect(drags, 1);
    });
  });
}
