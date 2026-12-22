// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/ui/glitch_qr_code.dart';
import 'package:glitch/core/ui/link_address.dart';
import 'package:glitch/core/ui/link_warning.dart';
import 'package:glitch/i18n/translations.g.dart';

import '../../support/pump_screen.dart';

final _words = AppLocale.en.translations;

const shortAddress = 'https://status.example.net/a';
const twoLinesAddress =
    'https://status.example.net/incidents/2026/frankfurt-exit';
const longAddress =
    'https://glitch-vpn.github.io.example-login.net/account/verify/session/'
    'abcdefghijklmnopqrstuvwxyz0123456789/abcdefghijklmnopqrstuvwxyz012345678'
    '9/continue?return=https%3A%2F%2Fglitch-vpn.github.io%2Fdocs&token=0123456'
    '789abcdef0123456789abcdef0123456789abcdef';

void main() {
  setUpAll(loadAppFonts);

  final opened = <String>[];
  setUp(opened.clear);

  Future<void> raise(
    WidgetTester tester,
    String address, {
    ShellMode mode = ShellMode.mobile,
  }) async {
    await pumpScreen(
      tester,
      framed(
        Builder(
          builder:
              (context) => Center(
                child: TextButton(
                  onPressed:
                      () => showLinkWarning(
                        context,
                        address,
                        open: (url) async => opened.add(url),
                      ),
                  child: const Text('raise'),
                ),
              ),
        ),
      ),
      mode: mode,
      // A dialog opens on a ticker.
      tickersEnabled: true,
    );
    await tester.tap(find.text('raise'));
    await tester.pumpAndSettle();
  }

  Finder addressView() => find.descendant(
    of: find.byType(LinkAddressScope),
    matching: find.byType(SingleChildScrollView),
  );

  double addressHeight(WidgetTester tester) =>
      tester.getSize(addressView()).height;

  for (final mode in [ShellMode.mobile, ShellMode.desktopSimple]) {
    group('on ${mode.name}', () {
      testWidgets('asks with the host on a line of its own', (tester) async {
        await raise(tester, longAddress, mode: mode);

        expect(find.text(_words.linkWarning.title), findsOneWidget);
        expect(find.text(_words.linkWarning.line), findsOneWidget);
        expect(find.text('glitch-vpn.github.io.example-login.net'), findsOne);
        expect(find.text(longAddress), findsOneWidget);
      });

      testWidgets('Cancel opens nothing', (tester) async {
        await raise(tester, shortAddress, mode: mode);

        await tester.tap(find.text(_words.common.cancel));
        await tester.pumpAndSettle();

        expect(opened, isEmpty);
        expect(find.text(_words.linkWarning.title), findsNothing);
      });

      testWidgets('Open hands the address over', (tester) async {
        await raise(tester, shortAddress, mode: mode);

        await tester.tap(find.text(_words.linkWarning.open));
        await tester.pumpAndSettle();

        expect(opened, [shortAddress]);
        expect(find.text(_words.linkWarning.title), findsNothing);
      });

      for (final (name, address, height, scrolls) in [
        ('one line', shortAddress, 16.0, false),
        ('two lines', twoLinesAddress, 32.0, false),
        ('two and a half lines', longAddress, 40.0, true),
      ]) {
        testWidgets('an address of $name stands $height tall', (tester) async {
          await raise(tester, address, mode: mode);

          expect(addressHeight(tester), height);
          final scrollable = find.descendant(
            of: addressView(),
            matching: find.byType(Scrollable),
          );
          expect(
            tester.state<ScrollableState>(scrollable).position.maxScrollExtent >
                0,
            scrolls,
          );
        });
      }
    });
  }

  testWidgets('the television shows the address as a code and offers Close', (
    tester,
  ) async {
    await raise(tester, longAddress, mode: ShellMode.television);

    expect(find.byType(GlitchQrCode), findsOneWidget);
    expect(find.text(_words.common.scanWithPhone), findsOneWidget);
    expect(find.text(_words.common.close), findsOneWidget);
    expect(find.text(_words.linkWarning.open), findsNothing);
    expect(find.text(_words.common.cancel), findsNothing);

    await tester.tap(find.text(_words.common.close));
    await tester.pumpAndSettle();
    expect(opened, isEmpty);
    expect(find.byType(GlitchQrCode), findsNothing);
  });

  testWidgets('on the television up stands on a long address, up and down '
      'scroll it a line, and down from its end returns to Close', (
    tester,
  ) async {
    await raise(tester, longAddress, mode: ShellMode.television);
    final scrollable = find.descendant(
      of: addressView(),
      matching: find.byType(Scrollable),
    );
    ScrollPosition position() =>
        tester.state<ScrollableState>(scrollable).position;
    expect(position().maxScrollExtent, greaterThan(0));

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pump();
    expect(position().pixels, greaterThan(0));

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    await tester.pump();
    expect(position().pixels, 0);

    for (var i = 0; i < 20; i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
    }
    expect(position().pixels, position().maxScrollExtent);

    await tester.sendKeyEvent(LogicalKeyboardKey.select);
    await tester.pumpAndSettle();
    expect(find.byType(GlitchQrCode), findsNothing);
  });
}
