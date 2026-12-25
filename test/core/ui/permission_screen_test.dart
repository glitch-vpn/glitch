// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/app/window_seen.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/theme/glitch_theme.dart';
import 'package:glitch/core/theme/theme_variant.dart';
import 'package:glitch/core/ui/permission_screen.dart';
import 'package:glitch/core/ui/vpn_consent.dart';
import 'package:glitch/features/home/presentation/permission_flow.dart';
import 'package:glitch/i18n/translations.g.dart';

import '../../support/pump_screen.dart';
import '../../support/tv_harness.dart';

// TV129: the two ways stand side by side, and the D-pad walks them with → and
// ←; Back is Not now.

String? _focusedLabel(WidgetTester tester) {
  final context = FocusManager.instance.primaryFocus?.context;
  if (context == null) return null;
  final text = find.descendant(
    of: find.byWidget(context.widget),
    matching: find.byType(Text),
  );
  return tester.widgetList<Text>(text).map((text) => text.data).firstOrNull;
}

void main() {
  setUpAll(loadAppFonts);

  testWidgets('right and left walk Continue and Not now, Back is Not now', (
    tester,
  ) async {
    var notNow = 0;
    await pumpScreen(
      tester,
      PermissionScreen(
        icon: Icons.shield,
        title: 'Title',
        subtitle: 'Subtitle',
        systemNote: 'Note',
        continueLabel: 'Continue',
        notNowLabel: 'Not now',
        onContinue: () {},
        onNotNow: () => notNow++,
      ),
      mode: ShellMode.television,
    );
    await tester.pump();
    await tester.pump();
    expect(_focusedLabel(tester), 'Continue');

    await pressKeys(tester, [LogicalKeyboardKey.arrowRight]);
    expect(_focusedLabel(tester), 'Not now');
    await pressKeys(tester, [LogicalKeyboardKey.arrowRight]);
    expect(_focusedLabel(tester), 'Not now');

    await pressKeys(tester, [LogicalKeyboardKey.arrowLeft]);
    expect(_focusedLabel(tester), 'Continue');
    await pressKeys(tester, [LogicalKeyboardKey.arrowLeft]);
    expect(_focusedLabel(tester), 'Continue');

    await tester.binding.handlePopRoute();
    await tester.pump();
    expect(notNow, 1);
  });

  const home = Text('Home');
  final labels = AppLocale.en.buildSync().common;

  final screens = <String, WidgetBuilder>{
    'the VPN disclosure': (_) => const VpnDisclosureScreen(),
    "the notifications' rationale":
        (_) => const NotificationRationaleScreen(again: false),
  };
  for (final MapEntry(key: name, value: screen) in screens.entries) {
    testWidgets("Android's dialog over $name before its way out begins leaves "
        'Home under a second press', (tester) async {
      void report(AppLifecycleState state) =>
          tester.binding.handleAppLifecycleStateChanged(state);
      report(AppLifecycleState.resumed);
      await tester.pumpWidget(
        ProviderScope(
          child: TranslationProvider(
            child: WindowSeenTickers(
              child: ShellModeScope(
                mode: ShellMode.mobile,
                child: MaterialApp(
                  theme: glitchTheme(ThemeVariant.dark),
                  home: home,
                ),
              ),
            ),
          ),
        ),
      );
      final below = tester.element(find.byWidget(home));
      unawaited(pushPermissionScreen<bool>(below, screen));
      await tester.pumpAndSettle();

      await tester.tap(find.text(labels.kContinue));
      report(AppLifecycleState.inactive);
      await tester.pump();
      await tester.tap(find.text(labels.notNow));
      report(AppLifecycleState.resumed);
      await tester.pumpAndSettle();

      expect(find.byType(PermissionScreen), findsNothing);
      expect(find.byWidget(home), findsOneWidget);
    });
  }
}
