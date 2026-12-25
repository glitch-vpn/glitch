// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/app/window_seen.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/theme/glitch_theme.dart';
import 'package:glitch/core/theme/theme_variant.dart';
import 'package:glitch/core/ui/glitch_button.dart';
import 'package:glitch/core/ui/glitch_container_route.dart';
import 'package:glitch/core/ui/permission_screen.dart';
import 'package:glitch/core/ui/vpn_consent.dart';
import 'package:glitch/features/home/presentation/permission_flow.dart';
import 'package:glitch/i18n/translations.g.dart';

void main() {
  final t = AppLocale.en.buildSync();
  final notNow = find.text(t.common.notNow);
  final close = find.byWidgetPredicate(
    (widget) =>
        widget is GlitchButton && widget.semanticLabel == t.accessibility.close,
  );

  const below = Text('The page below');
  final opened = <
    String,
    (Future<Object?> Function(BuildContext context), Finder)
  >{
    'the VPN disclosure': (
      (context) => pushPermissionScreen<bool>(
        context,
        (_) => const VpnDisclosureScreen(),
      ),
      notNow,
    ),
    "the notifications' rationale": (
      (context) => pushPermissionScreen<bool>(
        context,
        (_) => const NotificationRationaleScreen(again: false),
      ),
      notNow,
    ),
    'a dialog': (
      (context) => showGlitchDialog(
        context,
        title: 'Title',
        cancel: t.common.cancel,
        verb: 'Verb',
        mode: ShellMode.mobile,
      ),
      find.text(t.common.cancel),
    ),
    'a drawer': (
      (context) => showGlitchDrawer<void>(
        context,
        fullWidth: true,
        builder:
            (_) => const GlitchPanelContent(title: 'Title', body: Text('Body')),
      ),
      close,
    ),
  };

  for (final MapEntry(key: name, value: (open, way)) in opened.entries) {
    testWidgets('a second press on $name, held whole as it leaves, does not '
        'close the page below', (tester) async {
      void report(AppLifecycleState state) =>
          tester.binding.handleAppLifecycleStateChanged(state);
      report(AppLifecycleState.resumed);
      final navigator = GlobalKey<NavigatorState>();
      await tester.pumpWidget(
        ProviderScope(
          child: TranslationProvider(
            child: WindowSeenTickers(
              child: ShellModeScope(
                mode: ShellMode.mobile,
                child: MaterialApp(
                  navigatorKey: navigator,
                  theme: glitchTheme(ThemeVariant.dark),
                  home: const Text('Home'),
                ),
              ),
            ),
          ),
        ),
      );
      unawaited(
        navigator.currentState!.push(
          MaterialPageRoute<void>(builder: (_) => below),
        ),
      );
      await tester.pumpAndSettle();
      unawaited(open(tester.element(find.byWidget(below))));
      await tester.pumpAndSettle();

      await tester.tap(way);
      report(AppLifecycleState.inactive);
      await tester.pump();
      if (way.hitTestable().evaluate().isNotEmpty) {
        await tester.tap(way);
      } else {
        // A shield takes the taps on a panel or a dialog that leaves, and its own
        // work can still ask it to close.
        final button = find.ancestor(
          of: way,
          matching: find.byType(GlitchButton),
          matchRoot: true,
        );
        tester.widget<GlitchButton>(button).onPressed!();
      }
      report(AppLifecycleState.resumed);
      await tester.pumpAndSettle();

      expect(way, findsNothing);
      expect(find.byWidget(below), findsOneWidget);
    });
  }
}
