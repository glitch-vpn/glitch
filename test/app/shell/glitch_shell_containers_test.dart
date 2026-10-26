// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/app/shell/glitch_shell.dart';
import 'package:glitch_vpn/app/shell/glitch_top_bar.dart';
import 'package:glitch_vpn/app/shell/shell_destination.dart';
import 'package:glitch_vpn/app/shell/side_rail.dart';
import 'package:glitch_vpn/core/layout/shell_mode.dart';
import 'package:glitch_vpn/core/theme/glitch_tokens.dart';
import 'package:glitch_vpn/core/ui/glitch_container_route.dart';
import 'package:glitch_vpn/core/ui/glitch_drawer.dart';
import 'package:glitch_vpn/core/ui/glitch_button.dart';

import '../../support/pump_screen.dart';

const _bodyKey = Key('shell-body');

Widget _shell({required List<String> log, VoidCallback? onAdd}) => GlitchShell(
  selected: ShellDestination.home,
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

void main() {
  setUpAll(loadAppFonts);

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
            ? 'lays the body out in the strip it leaves'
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
            expect(body.left, whole.left);
            expect(body.right, drawer.left);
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
          find.descendant(
            of: find.byType(GlitchTopBar),
            matching: find.byIcon(tokens.icons.minimize),
          ),
        );
        await tester.tap(find.byIcon(tokens.icons.settings));
        await tester.pump();

        expect(log, ['minimize', 'select settings']);
        expect(find.byType(GlitchDrawer), findsOneWidget);
      });

      testWidgets('dims from the drawn edge of the rail, not its layout box', (
        tester,
      ) async {
        await pumpScreen(tester, _shell(log: []), mode: mode);
        unawaited(
          showGlitchDrawer<void>(_bodyContext(tester), builder: _content),
        );
        await tester.pumpAndSettle();

        // The rail is drawn 76 wide and lays out wider, for the chevron on its
        // edge; the scrim belongs to what the drawn rail leaves.
        const edge = 76.0;
        await tester.tapAt(const Offset(edge - 1, 600));
        await tester.pumpAndSettle();
        expect(find.byType(GlitchDrawer), findsOneWidget);

        await tester.tapAt(const Offset(edge + 1, 600));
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

        await tester.tapAt(const Offset(300, 300));
        await tester.pumpAndSettle();

        expect(find.byType(GlitchDrawer), findsNothing);
      });

      testWidgets('dims from the rail edge, with no strip beside it', (
        tester,
      ) async {
        await pumpScreen(tester, _shell(log: []), mode: mode);
        unawaited(
          showGlitchDrawer<void>(_bodyContext(tester), builder: _content),
        );
        await tester.pumpAndSettle();

        await tester.tapAt(const Offset(GlitchSideRail.width - 4, 600));
        await tester.pumpAndSettle();
        expect(find.byType(GlitchDrawer), findsOneWidget);

        await tester.tapAt(const Offset(GlitchSideRail.width + 4, 600));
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
      expect(
        tester.getRect(find.byType(GlitchTopBar)).bottom,
        GlitchTopBar.desktopHeight,
      );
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
        find.descendant(
          of: find.byType(GlitchTopBar),
          matching: find.byIcon(tokens.icons.minimize),
        ),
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
