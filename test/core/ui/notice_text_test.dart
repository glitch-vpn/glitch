// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/layout/shell_mode.dart';
import 'package:glitch_vpn/core/ui/link_address.dart';
import 'package:glitch_vpn/core/ui/notice_text.dart';
import 'package:glitch_vpn/i18n/translations.g.dart';

import '../../support/pump_screen.dart';

const _address = 'https://status.example.net/incidents/42?from=app';

void main() {
  setUpAll(loadAppFonts);

  final opened = <String>[];
  setUp(opened.clear);

  Future<void> pump(
    WidgetTester tester,
    String text, {
    ShellMode mode = ShellMode.mobile,
    double top = 120,
  }) => pumpScreen(
    tester,
    framed(
      Align(
        alignment: Alignment.topLeft,
        child: Padding(
          padding: EdgeInsets.fromLTRB(16, top, 16, 16),
          child: SizedBox(
            width: 320,
            child: NoticeText(text, onOpenLink: opened.add),
          ),
        ),
      ),
    ),
    mode: mode,
    // A long press waits on a timer.
    tickersEnabled: true,
  );

  Offset linkPoint(WidgetTester tester) =>
      tester.getTopLeft(find.byType(NoticeText)) + const Offset(10, 10);

  testWidgets('draws italic and bold as their own faces', (tester) async {
    await pump(tester, 'a *slanted* and **heavy** and ***both*** word');

    final root =
        tester.widget<RichText>(find.byType(RichText).first).text as TextSpan;
    final styles = {
      for (final span in root.children!.cast<TextSpan>())
        span.text!: span.style!,
    };

    expect(styles['slanted']!.fontStyle, FontStyle.italic);
    expect(styles['heavy']!.fontWeight, FontWeight.w500);
    expect(styles['both']!.fontStyle, FontStyle.italic);
    expect(styles['both']!.fontWeight, FontWeight.w500);
    expect(styles['a ']!.fontStyle, isNot(FontStyle.italic));
  });

  testWidgets('a tap on a link hands its address over', (tester) async {
    await pump(tester, '[status]($_address) after');

    await tester.tapAt(linkPoint(tester));
    await tester.pump();

    expect(opened, [_address]);
  });

  testWidgets('a link with another scheme is text that does not tap', (
    tester,
  ) async {
    await pump(tester, '[our support](tg://resolve?domain=x) after');

    await tester.tapAt(linkPoint(tester));
    await tester.pump();
    await tester.longPressAt(linkPoint(tester));
    await tester.pump();

    expect(opened, isEmpty);
    expect(find.byType(LinkAddressBubble), findsNothing);
    expect(find.textContaining('tg://'), findsNothing);
  });

  testWidgets(
    'a long press shows the host and the whole address, and the next touch '
    'only takes them away',
    (tester) async {
      await pump(tester, '[status page]($_address) after');

      await tester.longPressAt(linkPoint(tester));
      await tester.pump();

      expect(find.byType(LinkAddressBubble), findsOneWidget);
      expect(find.text('status.example.net'), findsOneWidget);
      expect(find.text(_address), findsOneWidget);
      expect(opened, isEmpty);

      // The bubble stands over the link, so the touch lands on the link itself.
      await tester.tapAt(linkPoint(tester));
      await tester.pump();

      expect(find.byType(LinkAddressBubble), findsNothing);
      expect(opened, isEmpty);

      await tester.tapAt(linkPoint(tester));
      await tester.pump();
      expect(opened, [_address]);
    },
  );

  testWidgets('a touch away from the link takes the bubble away and the next '
      'tap on the link still opens it', (tester) async {
    await pump(tester, '[status page]($_address) after');

    await tester.longPressAt(linkPoint(tester));
    await tester.pump();
    expect(find.byType(LinkAddressBubble), findsOneWidget);

    await tester.tapAt(const Offset(300, 600));
    await tester.pump();
    expect(find.byType(LinkAddressBubble), findsNothing);
    expect(opened, isEmpty);

    await tester.tapAt(linkPoint(tester));
    await tester.pump();
    expect(opened, [_address]);
  });

  testWidgets('near the top of the area the bubble stands under the link', (
    tester,
  ) async {
    await pump(tester, '[status page]($_address) after', top: 8);

    await tester.longPressAt(linkPoint(tester));
    await tester.pump();

    expect(
      tester.getTopLeft(find.byType(LinkAddressBubble)).dy,
      greaterThan(tester.getBottomLeft(find.byType(NoticeText)).dy),
    );
  });

  testWidgets('an http address carries the unencrypted mark in its bubble', (
    tester,
  ) async {
    await pump(tester, '[plain](http://plain.example.net/x)');

    await tester.longPressAt(linkPoint(tester));
    await tester.pump();

    expect(
      find.text(AppLocale.en.translations.serverSelection.unencrypted),
      findsOneWidget,
    );
  });

  testWidgets('the pointer resting on a link shows the bubble below it', (
    tester,
  ) async {
    await pump(
      tester,
      '[status]($_address) after',
      mode: ShellMode.desktopSimple,
    );

    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    addTearDown(mouse.removePointer);
    await mouse.moveTo(linkPoint(tester));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byType(LinkAddressBubble), findsNothing);

    await tester.pump(const Duration(milliseconds: 600));
    expect(find.byType(LinkAddressBubble), findsOneWidget);
    expect(
      tester.getTopLeft(find.byType(LinkAddressBubble)).dy,
      greaterThan(tester.getBottomLeft(find.byType(NoticeText)).dy - 1),
    );

    await mouse.moveTo(const Offset(700, 20));
    await tester.pump();
    expect(find.byType(LinkAddressBubble), findsNothing);
  });

  testWidgets('a link is a stop of the keyboard and of the D-pad', (
    tester,
  ) async {
    await pump(
      tester,
      '[one](https://one.example/a) and [two](https://two.example/b)',
      mode: ShellMode.television,
    );

    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect(find.byType(LinkAddressBubble), findsOneWidget);
    expect(find.text('one.example'), findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect(find.text('two.example'), findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.select);
    await tester.pump();
    expect(opened, ['https://two.example/b']);
  });
}
