// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/theme/glitch_tokens.dart';
import 'package:glitch/core/ui/glitch_toast.dart';
import 'package:glitch/features/notifications/presentation/notice_toast.dart';
import 'package:glitch/i18n/translations.g.dart';

import '../../support/pump_screen.dart';

void main() {
  setUpAll(loadAppFonts);

  Future<BuildContext> pump(
    WidgetTester tester, {
    ShellMode mode = ShellMode.mobile,
  }) async {
    await pumpScreen(
      tester,
      framed(const SizedBox.expand(key: Key('body'))),
      mode: mode,
      // The toast counts down on a ticker.
      tickersEnabled: true,
    );
    return tester.element(find.byKey(const Key('body')));
  }

  testWidgets('shows the title over the text without its markup', (
    tester,
  ) async {
    final context = await pump(tester);

    noticeToast(
      type: GlitchToastType.info,
      title: 'SecureNet VPN',
      text: 'We move **Frankfurt** to [new hardware](https://a.example/x)',
      openCentre: () {},
    ).show(context);
    await tester.pump();

    expect(find.text('SecureNet VPN'), findsOneWidget);
    expect(find.text('We move Frankfurt to new hardware'), findsOneWidget);
  });

  testWidgets('a press opens the centre and closes the toast', (tester) async {
    final context = await pump(tester);
    var opened = 0;

    noticeToast(
      type: GlitchToastType.info,
      title: 'SecureNet VPN',
      text: 'Maintenance on Friday',
      openCentre: () => opened++,
    ).show(context);
    await tester.pump();
    await tester.tap(find.text('Maintenance on Friday'));
    await tester.pumpAndSettle();

    expect(opened, 1);
    expect(find.text('Maintenance on Friday'), findsNothing);
  });

  testWidgets('the close button closes it without opening the centre', (
    tester,
  ) async {
    final context = await pump(tester);
    var opened = 0;

    noticeToast(
      type: GlitchToastType.info,
      title: 'SecureNet VPN',
      text: 'Maintenance on Friday',
      openCentre: () => opened++,
    ).show(context);
    await tester.pump();
    await tester.tap(
      find.bySemanticsLabel(AppLocale.en.translations.accessibility.close),
    );
    await tester.pumpAndSettle();

    expect(opened, 0);
    expect(find.text('Maintenance on Friday'), findsNothing);
  });

  testWidgets('a text longer than two lines ends in an ellipsis', (
    tester,
  ) async {
    final context = await pump(tester);

    noticeToast(
      type: GlitchToastType.info,
      title: 'SecureNet VPN',
      text: List.filled(40, 'plenty').join(' '),
      openCentre: () {},
    ).show(context);
    await tester.pump();

    final message = tester.widget<Text>(find.textContaining('plenty').first);
    expect(message.maxLines, 2);
    expect(message.overflow, TextOverflow.ellipsis);
  });

  testWidgets('several notices make one toast naming the providers', (
    tester,
  ) async {
    final context = await pump(tester);

    severalNoticesToast(
      context,
      providerNames: const ['Alpha', 'Beta', 'Alpha'],
      count: 3,
      openCentre: () {},
    ).show(context);
    await tester.pump();

    expect(find.text('3 new notifications'), findsOneWidget);
    expect(find.text('Alpha, Beta'), findsOneWidget);
  });

  testWidgets('the list ends between names when another would not fit', (
    tester,
  ) async {
    final context = await pump(tester);
    severalNoticesToast(
      context,
      providerNames: ['Alpha', 'W' * 120],
      count: 2,
      openCentre: () {},
    ).show(context);
    await tester.pump();
    expect(find.text('Alpha …'), findsOneWidget);
  });

  testWidgets('a name that needs two lines is still shown whole', (
    tester,
  ) async {
    final context = await pump(tester);
    final name = List.filled(6, 'Provider').join(' ');
    expect(toastProviderNames(context, [name], pushed: true), name);
  });

  testWidgets('only the count remains when no name fits', (tester) async {
    final context = await pump(tester);
    severalNoticesToast(
      context,
      providerNames: ['W' * 128, 'M' * 128],
      count: 2,
      openCentre: () {},
    ).show(context);
    await tester.pump();
    expect(find.text('2 new notifications'), findsOneWidget);
    expect(find.byType(Text), findsOneWidget);
  });

  testWidgets('a long first name leaves room for the next whole name', (
    tester,
  ) async {
    final context = await pump(tester);
    severalNoticesToast(
      context,
      providerNames: ['W' * 128, 'Beta'],
      count: 2,
      openCentre: () {},
    ).show(context);
    await tester.pump();
    expect(find.textContaining('Beta'), findsOneWidget);
    expect(find.textContaining('WW'), findsNothing);
  });

  testWidgets('an app notice carries its kind glyph before the title', (
    tester,
  ) async {
    final context = await pump(tester);

    noticeToast(
      type: GlitchToastType.error,
      title: 'VPN Cloud',
      text: "Couldn't update the subscription",
      icon: context.tokens.icons.noticeRefused,
      openCentre: () {},
    ).show(context);
    await tester.pump();

    expect(find.byIcon(context.tokens.icons.noticeRefused), findsOneWidget);
  });

  testWidgets('on the desktop it stands at the right under the header', (
    tester,
  ) async {
    final context = await pump(tester, mode: ShellMode.desktopSimple);

    noticeToast(
      type: GlitchToastType.info,
      title: 'SecureNet VPN',
      text: 'Maintenance on Friday',
      openCentre: () {},
    ).show(context);
    await tester.pump();

    final box = tester.getRect(find.byType(GlitchToast));
    final metrics = context.tokens.metrics;
    expect(box.top, metrics.windowHeader + metrics.spacingMd);
    expect(box.right, ShellMode.desktopSimple.frame.width - metrics.spacingMd);
  });

  testWidgets('the timer stands while the pointer is on the toast', (
    tester,
  ) async {
    final context = await pump(tester, mode: ShellMode.desktopSimple);
    noticeToast(
      type: GlitchToastType.info,
      title: 'SecureNet VPN',
      text: 'Maintenance on Friday',
      openCentre: () {},
    ).show(context);
    await tester.pump();

    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    addTearDown(mouse.removePointer);
    await mouse.moveTo(tester.getCenter(find.byType(GlitchToast)));
    await tester.pump();
    await tester.pump(GlitchToast.actionDuration * 3);
    expect(find.text('Maintenance on Friday'), findsOneWidget);

    await mouse.moveTo(Offset.zero);
    await tester.pump();
    await tester.pump(GlitchToast.actionDuration + const Duration(seconds: 1));
    await tester.pump();
    expect(find.text('Maintenance on Friday'), findsNothing);
  });

  testWidgets('keeps bold and italic and shows a link as its text', (
    tester,
  ) async {
    final context = await pump(tester);

    noticeToast(
      type: GlitchToastType.info,
      title: 'SecureNet VPN',
      text: 'a **b** _c_ [d](https://x.example/y)',
      openCentre: () {},
    ).show(context);
    await tester.pump();

    final text = tester.widget<Text>(find.textContaining('a b c d'));
    final spans = (text.textSpan! as TextSpan).children!.cast<TextSpan>();
    final byText = {for (final span in spans) span.text!: span.style!};
    expect(byText['b']!.fontWeight, FontWeight.w500);
    expect(byText['c']!.fontStyle, FontStyle.italic);
    expect(byText['d']!.decoration, isNull);
    expect(byText['d']!.color, isNull);
  });

  testWidgets('several notices of the app\'s own draw no text line', (
    tester,
  ) async {
    final context = await pump(tester);

    severalNoticesToast(
      context,
      providerNames: const [],
      count: 2,
      openCentre: () {},
    ).show(context);
    await tester.pump();

    expect(find.text('2 new notifications'), findsOneWidget);
    expect(find.byType(Text), findsOneWidget);
  });

  testWidgets(
    'an action runs and closes the toast without opening the centre',
    (tester) async {
      final context = await pump(tester);
      var action = 0;
      var opened = 0;

      noticeToast(
        type: GlitchToastType.info,
        title: 'Example VPN',
        text: 'This subscription has ended',
        actionLabel: 'Renew',
        onAction: () => action++,
        openCentre: () => opened++,
      ).show(context);
      await tester.pump();
      await tester.tap(find.text('Renew'));
      await tester.pumpAndSettle();

      expect(action, 1);
      expect(opened, 0);
      expect(find.text('This subscription has ended'), findsNothing);
    },
  );
}
