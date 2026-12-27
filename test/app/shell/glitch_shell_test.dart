// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart' show SemanticsAction;
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/app/shell/bottom_bar.dart';
import 'package:glitch/app/shell/glitch_shell.dart';
import 'package:glitch/app/shell/glitch_top_bar.dart';
import 'package:glitch/app/shell/shell_destination.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/theme/glitch_tokens.dart';
import 'package:glitch/core/ui/glitch/glitch_animator.dart';
import 'package:glitch/core/ui/glitch_pushed_screen.dart';
import 'package:glitch/core/ui/glitch_surface.dart';
import 'package:glitch/i18n/translations.g.dart';

import '../../support/pump_screen.dart';

const _bodyKey = Key('shell-body');

Widget _shell({
  VoidCallback? onDragWindow,
  VoidCallback? onMinimize,
  VoidCallback? onClose,
}) => underStatusBar(
  GlitchShell(
    selected: ShellDestination.home,
    onSelected: (_) {},
    onToggleTheme: () {},
    onAdd: () {},
    onDragWindow: onDragWindow,
    onMinimize: onMinimize,
    onClose: onClose,
    body: const SizedBox.expand(key: _bodyKey),
  ),
);

Finder _inTopBar(Finder matching) =>
    find.descendant(of: find.byType(GlitchTopBar), matching: matching);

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
  testWidgets('the logo stands centred in the 40 bar', (tester) async {
    await pumpScreen(tester, _shell(), mode: ShellMode.desktopSimple);

    final bar = tester.getRect(find.byType(GlitchTopBar));
    final logo = tester.getRect(_inTopBar(find.byType(GlitchAnimator)));
    expect(logo.height, closeTo(16.4, 0.5));
    expect(logo.top - bar.top, closeTo(bar.bottom - logo.bottom, 0.01));
    expect(logo.top - bar.top, greaterThan(11));
  });

  testWidgets('the top bar still clears the status bar', (tester) async {
    await pumpScreen(tester, _shell());

    expect(tester.getRect(find.byType(GlitchTopBar)).top, phoneStatusBar.top);
  });

  testWidgets('the window close button can be activated by its name', (
    tester,
  ) async {
    var closes = 0;
    await pumpScreen(
      tester,
      _shell(onClose: () => closes++),
      mode: ShellMode.desktopSimple,
    );

    final name = AppLocale.en.translations.accessibility.close;
    final close = tester.getSemantics(find.bySemanticsLabel(name));
    expect(close.flagsCollection.isButton, isTrue);
    expect(close.getSemanticsData().hasAction(SemanticsAction.tap), isTrue);
    tester.binding.renderViews.first.owner!.semanticsOwner!.performAction(
      close.id,
      SemanticsAction.tap,
    );
    expect(closes, 1);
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
    Widget pushed() => underStatusBar(
      GlitchShell(
        selected: ShellDestination.settings,
        onSelected: (_) {},
        onToggleTheme: () {},
        body: GlitchPushedScreen(
          title: 'Logs',
          onBack: () {},
          body: const SizedBox.expand(key: _bodyKey),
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
        phoneStatusBar.top + 56,
        reason: 'the header owns the status bar inset and keeps its 56',
      );
      expect(
        tester
            .getTopLeft(
              find.byIcon(tester.element(header.first).tokens.icons.collapse),
            )
            .dy,
        greaterThanOrEqualTo(phoneStatusBar.top),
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

    await tester.tap(_inTopBar(find.byType(GlitchSurface)).first);
    await tester.tap(_inTopBar(find.byType(GlitchSurface)).last);

    expect(pressed, ['minimize', 'close']);
  });

  testWidgets('the phone draws no window controls', (tester) async {
    await pumpScreen(tester, _shell(onMinimize: () {}, onClose: () {}));

    expect(_inTopBar(find.byType(GlitchSurface)), findsNothing);
  });

  // A frameless window moves only where the app starts a drag, and a golden
  // cannot see where that is: this holds that a press on a control is never
  // taken for a move.
  group('the drag area', () {
    Future<int> drags(
      WidgetTester tester,
      Offset Function(Rect bar) from,
    ) async {
      var count = 0;
      await pumpScreen(
        tester,
        _shell(onDragWindow: () => count++, onMinimize: () {}, onClose: () {}),
        mode: ShellMode.desktopSimple,
      );
      final bar = tester.getRect(find.byType(GlitchTopBar));
      await tester.dragFrom(from(bar), const Offset(120, 40));
      return count;
    }

    testWidgets('a drag on the empty part moves the window', (tester) async {
      expect(await drags(tester, (bar) => Offset(40, bar.center.dy)), 1);
    });

    testWidgets('a drag on a control does not', (tester) async {
      await pumpScreen(tester, _shell(), mode: ShellMode.desktopSimple);
      final tokens = tester.element(find.byType(GlitchTopBar)).tokens;
      final centres = [
        tester.getCenter(_inTopBar(find.byIcon(tokens.icons.add))),
        tester.getCenter(_inTopBar(find.byIcon(tokens.icons.notifications))),
        tester.getCenter(_inTopBar(find.byType(GlitchSurface)).first),
        tester.getCenter(_inTopBar(find.byType(GlitchSurface)).last),
      ];

      for (final centre in centres) {
        expect(await drags(tester, (_) => centre), 0, reason: '$centre');
      }
    });
  });

  testWidgets('a page that brings Play keeps its scroll and its state', (
    tester,
  ) async {
    final playing = ValueNotifier(false);
    addTearDown(playing.dispose);
    final page = ScrollController();
    addTearDown(page.dispose);
    await pumpScreen(
      tester,
      underStatusBar(
        ValueListenableBuilder(
          valueListenable: playing,
          builder:
              (context, play, _) => GlitchShell(
                selected: ShellDestination.settings,
                onSelected: (_) {},
                onToggleTheme: () {},
                onAdd: () {},
                play: play ? const SizedBox.square(dimension: 48) : null,
                body: SingleChildScrollView(
                  controller: page,
                  child: const SizedBox(height: 2000),
                ),
              ),
        ),
      ),
    );
    page.jumpTo(200);

    playing.value = true;
    await tester.pump();

    expect(page.positions, hasLength(1));
    expect(page.offset, 200);
  });
}
