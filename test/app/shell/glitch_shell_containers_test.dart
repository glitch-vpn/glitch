// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/app/shell/glitch_shell.dart';
import 'package:glitch/app/shell/glitch_top_bar.dart';
import 'package:glitch/app/shell/shell_destination.dart';
import 'package:glitch/app/shell/side_rail.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/theme/glitch_tokens.dart';
import 'package:glitch/core/ui/glitch_container_route.dart';
import 'package:glitch/core/ui/glitch_drawer.dart';
import 'package:glitch/core/ui/glitch_surface.dart';
import 'package:glitch/core/ui/select_server_button.dart';
import 'package:glitch/core/ui/glitch_button.dart';

import '../../support/pump_screen.dart';

const _bodyKey = Key('shell-body');
const _railWidth = 56.0;

Widget _shell({
  required List<String> log,
  VoidCallback? onAdd,
  ShellDestination selected = ShellDestination.home,
}) => GlitchShell(
  selected: selected,
  onSelected: (destination) => log.add('select ${destination.name}'),
  onToggleTheme: () {},
  onAdd: onAdd ?? () => log.add('add'),
  onMinimize: () => log.add('minimize'),
  onClose: () => log.add('close'),
  body: const SizedBox.expand(key: _bodyKey),
);

GlitchPanelContent _content(BuildContext context) =>
    const GlitchPanelContent(title: 'Drawer', body: Text('Body'));

BuildContext _bodyContext(WidgetTester tester) =>
    tester.element(find.byKey(_bodyKey));

class _Counter extends StatefulWidget {
  const _Counter();

  @override
  State<_Counter> createState() => _CounterState();
}

class _CounterState extends State<_Counter> {
  int taps = 0;

  @override
  Widget build(BuildContext context) => GestureDetector(
    key: _bodyKey,
    behavior: HitTestBehavior.opaque,
    onTap: () => setState(() => taps++),
    child: Align(alignment: Alignment.topLeft, child: Text('taps $taps')),
  );
}

void main() {
  setUpAll(loadAppFonts);

  testWidgets('the simple desktop keeps the body mounted through a drawer', (
    tester,
  ) async {
    await pumpScreen(
      tester,
      GlitchShell(
        selected: ShellDestination.home,
        onSelected: (_) {},
        onToggleTheme: () {},
        onAdd: () {},
        onMinimize: () {},
        onClose: () {},
        body: const _Counter(),
      ),
      mode: ShellMode.desktopSimple,
    );
    await tester.tap(find.byKey(_bodyKey));
    await tester.pump();
    final state = tester.state(find.byType(_Counter));

    unawaited(showGlitchDrawer<void>(_bodyContext(tester), builder: _content));
    await tester.pumpAndSettle();
    expect(tester.state(find.byType(_Counter)), same(state));
    expect(find.text('taps 1'), findsOneWidget);
    expect(tester.takeException(), isNull);

    Navigator.of(_bodyContext(tester)).pop();
    await tester.pumpAndSettle();
    expect(tester.state(find.byType(_Counter)), same(state));
  });

  group('the simple desktop body sliding under a drawer', () {
    Future<(Rect, Rect, Rect)> rectsAround(
      WidgetTester tester, {
      required bool reducedMotion,
    }) async {
      await pumpScreen(
        tester,
        MediaQuery(
          data: MediaQueryData(disableAnimations: reducedMotion),
          child: _shell(log: []),
        ),
        mode: ShellMode.desktopSimple,
        // The body's slide needs live tickers, which the shell's mascot never
        // lets settle.
        tickersEnabled: true,
        settle: false,
      );
      final whole = tester.getRect(find.byKey(_bodyKey));

      unawaited(
        showGlitchDrawer<void>(_bodyContext(tester), builder: _content),
      );
      // The route reports it is open after its first frame; the body starts
      // sliding on the frame that follows.
      await tester.pump();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 20));
      final shortlyAfter = tester.getRect(find.byKey(_bodyKey));
      await tester.pump(const Duration(milliseconds: 600));
      final settled = tester.getRect(find.byKey(_bodyKey));

      expect(settled.width, whole.width, reason: 'the body is never narrowed');
      expect(shortlyAfter.width, whole.width);
      return (whole, shortlyAfter, settled);
    }

    testWidgets('slides left with the drawer\'s motion, keeping its width', (
      tester,
    ) async {
      final (whole, shortlyAfter, settled) = await rectsAround(
        tester,
        reducedMotion: false,
      );

      expect(settled.left, lessThan(whole.left));
      expect(shortlyAfter.left, lessThan(whole.left));
      expect(shortlyAfter.left, greaterThan(settled.left));
    });

    testWidgets('slides by what centres its content in the strip', (
      tester,
    ) async {
      final (whole, _, settled) = await rectsAround(
        tester,
        reducedMotion: false,
      );

      // The content centres in the strip the drawer leaves, and stops short of
      // the body's edge by the page padding.
      final spacing =
          tester.element(find.byKey(_bodyKey)).tokens.metrics.spacingMd;
      final room = (whole.width - SelectServerButton.maxWidth) / 2 - spacing;
      final centring = GlitchDrawer.width / 2;
      expect(settled.left, closeTo(whole.left - min(centring, room), 0.01));
    });

    testWidgets('stays aside as one drawer opens over another', (tester) async {
      await pumpScreen(
        tester,
        _shell(log: []),
        mode: ShellMode.desktopSimple,
        tickersEnabled: true,
        settle: false,
      );
      final whole = tester.getRect(find.byKey(_bodyKey));
      Future<void> settle() async {
        for (var frame = 0; frame < 60; frame++) {
          await tester.pump(const Duration(milliseconds: 16));
        }
      }

      unawaited(
        showGlitchDrawer<void>(_bodyContext(tester), builder: _content),
      );
      await settle();
      final aside = tester.getRect(find.byKey(_bodyKey));
      expect(aside.left, lessThan(whole.left));

      unawaited(
        showGlitchDrawer<void>(_bodyContext(tester), builder: _content),
      );
      for (var frame = 0; frame < 60; frame++) {
        await tester.pump(const Duration(milliseconds: 16));
        expect(tester.getRect(find.byKey(_bodyKey)), aside);
      }

      Navigator.of(_bodyContext(tester)).pop();
      await settle();
      expect(tester.getRect(find.byKey(_bodyKey)), whole);
    });

    testWidgets('moves without easing under reduced motion', (tester) async {
      final (whole, shortlyAfter, settled) = await rectsAround(
        tester,
        reducedMotion: true,
      );

      expect(shortlyAfter, settled);
      expect(settled.left, lessThan(whole.left));
    });
  });

  for (final width in [744.0, 760.0]) {
    testWidgets('Home as List stays whole under a drawer at $width wide', (
      tester,
    ) async {
      await pumpScreen(
        tester,
        GlitchShell(
          selected: ShellDestination.home,
          homeFillsItsPlace: true,
          onSelected: (_) {},
          onToggleTheme: () {},
          onAdd: () {},
          onMinimize: () {},
          onClose: () {},
          body: const SizedBox.expand(key: _bodyKey),
        ),
        mode: ShellMode.desktopSimple,
        size: Size(width, 600),
      );
      final whole = tester.getRect(find.byKey(_bodyKey));
      final rail = tester.getRect(find.byType(GlitchSideRail));

      unawaited(
        showGlitchDrawer<void>(_bodyContext(tester), builder: _content),
      );
      await tester.pumpAndSettle();

      expect(tester.getRect(find.byKey(_bodyKey)), whole);
      expect(tester.getRect(find.byType(GlitchSideRail)), rail);
      expect(find.byType(GlitchDrawer), findsOneWidget);
    });
  }

  testWidgets('the simple desktop keeps a settings body whole under a drawer', (
    tester,
  ) async {
    await pumpScreen(
      tester,
      _shell(log: [], selected: ShellDestination.settings),
      mode: ShellMode.desktopSimple,
    );
    final whole = tester.getRect(find.byKey(_bodyKey));
    unawaited(showGlitchDrawer<void>(_bodyContext(tester), builder: _content));
    await tester.pumpAndSettle();

    expect(tester.getRect(find.byKey(_bodyKey)), whole);
    expect(find.byType(GlitchDrawer), findsOneWidget);
  });

  for (final mode in [ShellMode.desktopSimple, ShellMode.desktopAdvanced]) {
    group('a drawer on ${mode.name}', () {
      testWidgets('starts at the body, right of the rail and under the bar', (
        tester,
      ) async {
        await pumpScreen(tester, _shell(log: []), mode: mode);
        unawaited(
          showGlitchDrawer<void>(_bodyContext(tester), builder: _content),
        );
        await tester.pumpAndSettle();

        final body = tester.getRect(find.byKey(_bodyKey));
        final drawer = tester.getRect(find.byType(GlitchDrawer));
        expect(drawer.right, mode.frame.width);
        expect(drawer.top, body.top);
        expect(drawer.bottom, body.bottom);
      });

      testWidgets(
        mode == ShellMode.desktopSimple
            ? 'slides the body clear of the drawer, whole'
            : 'leaves the body whole under the scrim',
        (tester) async {
          await pumpScreen(tester, _shell(log: []), mode: mode);
          final whole = tester.getRect(find.byKey(_bodyKey));
          unawaited(
            showGlitchDrawer<void>(_bodyContext(tester), builder: _content),
          );
          await tester.pumpAndSettle();

          final body = tester.getRect(find.byKey(_bodyKey));
          final drawer = tester.getRect(find.byType(GlitchDrawer));
          if (mode == ShellMode.desktopSimple) {
            expect(body.width, whole.width);
            expect(body.left, lessThan(whole.left));
            expect(drawer.left, lessThan(body.right));
          } else {
            expect(body, whole);
          }

          Navigator.of(_bodyContext(tester)).pop();
          await tester.pumpAndSettle();
          expect(tester.getRect(find.byKey(_bodyKey)), whole);
        },
      );

      testWidgets('leaves the rail and the window controls live', (
        tester,
      ) async {
        final log = <String>[];
        await pumpScreen(tester, _shell(log: log), mode: mode);
        unawaited(
          showGlitchDrawer<void>(_bodyContext(tester), builder: _content),
        );
        await tester.pumpAndSettle();

        final tokens = tester.element(find.byType(GlitchTopBar)).tokens;
        await tester.tap(
          find
              .descendant(
                of: find.byType(GlitchTopBar),
                matching: find.byType(GlitchSurface),
              )
              .first,
        );
        await tester.tap(find.byIcon(tokens.icons.settings));
        await tester.pump();

        expect(log, ['minimize', 'select settings']);
        expect(find.byType(GlitchDrawer), findsOneWidget);
      });

      testWidgets('dims from the rail edge, with no strip beside it', (
        tester,
      ) async {
        await pumpScreen(tester, _shell(log: []), mode: mode);
        unawaited(
          showGlitchDrawer<void>(_bodyContext(tester), builder: _content),
        );
        await tester.pumpAndSettle();

        await tester.tapAt(const Offset(_railWidth - 1, 600));
        await tester.pumpAndSettle();
        expect(find.byType(GlitchDrawer), findsOneWidget);

        await tester.tapAt(const Offset(_railWidth + 1, 600));
        await tester.pumpAndSettle();
        expect(find.byType(GlitchDrawer), findsNothing);
      });

      testWidgets('follows a resized window in the same frame', (tester) async {
        await pumpScreen(tester, _shell(log: []), mode: mode);
        unawaited(
          showGlitchDrawer<void>(_bodyContext(tester), builder: _content),
        );
        await tester.pumpAndSettle();

        final width = mode.frame.width + 100;
        tester.view.physicalSize = Size(width, mode.frame.height);
        await tester.pump();

        expect(tester.getRect(find.byType(GlitchDrawer)).right, width);
      });

      testWidgets('closes on a click on the scrim over the body', (
        tester,
      ) async {
        await pumpScreen(tester, _shell(log: []), mode: mode);
        unawaited(
          showGlitchDrawer<void>(_bodyContext(tester), builder: _content),
        );
        await tester.pumpAndSettle();

        // Midway between the rail and the panel, whatever the window's width.
        final scrimEdge = tester.getRect(find.byType(GlitchDrawer)).left;
        await tester.tapAt(Offset((_railWidth + scrimEdge) / 2, 300));
        await tester.pumpAndSettle();

        expect(find.byType(GlitchDrawer), findsNothing);
      });
    });
  }

  group('a dialog on the desktop', () {
    Future<void> open(WidgetTester tester) async {
      unawaited(
        showGlitchDialog(
          _bodyContext(tester),
          title: 'Remove device?',
          cancel: 'Cancel',
          verb: 'Remove',
          mode: ShellMode.desktopSimple,
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('is centred in the window under the top bar', (tester) async {
      await pumpScreen(tester, _shell(log: []), mode: ShellMode.desktopSimple);
      await open(tester);

      final dialog = tester.getRect(find.text('Remove device?'));
      expect(dialog.center.dx, closeTo(450, 200));
      expect(tester.getRect(find.byType(GlitchTopBar)).bottom, 40);
    });

    testWidgets('holds the top bar\'s actions and leaves the window live', (
      tester,
    ) async {
      final log = <String>[];
      await pumpScreen(tester, _shell(log: log), mode: ShellMode.desktopSimple);
      final tokens = tester.element(find.byType(GlitchTopBar)).tokens;
      final add = find.descendant(
        of: find.byType(GlitchTopBar),
        matching: find.byIcon(tokens.icons.add),
      );
      await open(tester);

      await tester.tap(add);
      await tester.tap(
        find
            .descendant(
              of: find.byType(GlitchTopBar),
              matching: find.byType(GlitchSurface),
            )
            .first,
      );
      await tester.pump();

      expect(log, ['minimize']);
      expect(
        tester
            .widget<GlitchButton>(
              find.ancestor(of: add, matching: find.byType(GlitchButton)),
            )
            .onPressed,
        isNull,
      );

      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      await tester.tap(add);
      expect(log, ['minimize', 'add']);
    });

    testWidgets('dims the rail too', (tester) async {
      final log = <String>[];
      await pumpScreen(tester, _shell(log: log), mode: ShellMode.desktopSimple);
      await open(tester);

      final tokens = tester.element(find.byType(GlitchTopBar)).tokens;
      await tester.tap(find.byIcon(tokens.icons.settings));

      expect(log, isEmpty);
    });
  });
}
