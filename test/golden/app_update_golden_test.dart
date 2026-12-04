// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/app/app_update_window.dart';
import 'package:glitch_vpn/core/layout/shell_mode.dart';
import 'package:glitch_vpn/core/theme/theme_variant.dart';
import 'package:glitch_vpn/data/updates/app_update.dart';
import 'package:glitch_vpn/data/updates/release_manifest.dart';
import 'package:glitch_vpn/features/settings/presentation/app_update_row.dart';
import 'package:glitch_vpn/i18n/translations.g.dart';

import '../support/pump_screen.dart';

const _notes = {
  'en':
      'Connecting is faster after a network change.\n'
      'Fixes a rare disconnect on Wi-Fi.',
  'ru':
      'Подключение быстрее после смены сети.\n'
      'Исправлен редкий обрыв в Wi-Fi.',
};

ReleaseManifest _release({
  String version = '1.4.0',
  bool security = false,
  Map<String, String> notes = _notes,
}) => ReleaseManifest(
  version: version,
  security: security,
  play: true,
  notes: notes,
);

/// Design frames: VM2, VM3, VM10 and VM12 (the window over Home, from Play),
/// VS1 and VB1 (desktop and tablet), VM4 to VM9 (About's row).
//
// Design golden: VM2 goldens/app_update_window_mobile
// Design golden: VM3 goldens/app_update_window_security
// Design golden: VM10 goldens/app_update_window_no_notes
// Design golden: VM12 goldens/app_update_window_english_notes
// Design golden: VS1 goldens/app_update_window_simple
// Design golden: VB1 goldens/app_update_window_tablet
// Design golden: VM4 goldens/app_update_row_up_to_date_mobile
// Design golden: VM5 goldens/app_update_row_checking_mobile
// Design golden: VM6 goldens/app_update_row_available_mobile
// Design golden: VM7 goldens/app_update_row_available_mobile
// Design golden: VM8 goldens/app_update_row_failed_mobile
// Design golden: VM9 goldens/app_update_row_off_mobile
void main() {
  setUpAll(loadAppFonts);

  Future<void> pumpWindow(
    WidgetTester tester,
    ShellMode mode,
    ThemeVariant variant,
    ReleaseManifest release, {
    AppLocale locale = AppLocale.en,
  }) async {
    await pumpScreen(
      tester,
      Consumer(
        builder:
            (context, ref, _) => Center(
              child: TextButton(
                onPressed: () => showAppUpdateWindow(context, ref, release),
                child: const Text('open'),
              ),
            ),
      ),
      mode: mode,
      variant: variant,
      locale: locale,
      overrides: [installedFromPlayProvider.overrideWith((ref) async => true)],
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  Future<void> expectWindow(WidgetTester tester, String name) => expectLater(
    find.byType(MaterialApp),
    matchesGoldenFile('goldens/$name.png'),
  );

  for (final variant in goldenVariants.entries) {
    for (final shell
        in {
          'mobile': ShellMode.mobile,
          'simple': ShellMode.desktopSimple,
          'tablet': ShellMode.tablet,
        }.entries) {
      testWidgets('update window ${shell.key} ${variant.key}', (tester) async {
        await pumpWindow(tester, shell.value, variant.value, _release());
        expect(find.text('Glitch VPN 1.4.0'), findsOneWidget);
        expect(find.text('Opens Google Play.'), findsOneWidget);
        await expectWindow(
          tester,
          'app_update_window_${shell.key}_${variant.key}',
        );
      });
    }

    testWidgets('update window, a security fix ${variant.key}', (tester) async {
      await pumpWindow(
        tester,
        ShellMode.mobile,
        variant.value,
        _release(security: true),
      );
      expect(find.text('This version fixes a security issue.'), findsOneWidget);
      await expectWindow(tester, 'app_update_window_security_${variant.key}');
    });

    testWidgets('update window without notes ${variant.key}', (tester) async {
      await pumpWindow(
        tester,
        ShellMode.mobile,
        variant.value,
        _release(notes: const {}),
      );
      await expectWindow(tester, 'app_update_window_no_notes_${variant.key}');
    });

    testWidgets('update window in Russian with English notes ${variant.key}', (
      tester,
    ) async {
      await pumpWindow(
        tester,
        ShellMode.mobile,
        variant.value,
        _release(notes: {'en': _notes['en']!}),
        locale: AppLocale.ru,
      );
      expect(
        find.text('Connecting is faster after a network change.'),
        findsOneWidget,
      );
      await expectWindow(
        tester,
        'app_update_window_english_notes_${variant.key}',
      );
    });
  }

  testWidgets('a tap on the scrim is Later', (tester) async {
    await pumpWindow(tester, ShellMode.mobile, ThemeVariant.dark, _release());
    await tester.tapAt(const Offset(195, 40));
    await tester.pumpAndSettle();
    expect(find.text('Glitch VPN 1.4.0'), findsNothing);
  });

  testWidgets('Later closes the window', (tester) async {
    await pumpWindow(tester, ShellMode.mobile, ThemeVariant.dark, _release());
    await tester.tap(find.text('Later'));
    await tester.pumpAndSettle();
    expect(find.text('Glitch VPN 1.4.0'), findsNothing);
  });

  group('About row', () {
    const waiting = WaitingVersion('1.4.0', security: false);
    const urgent = WaitingVersion('1.4.1', security: true);
    final states = <String, (AppUpdateView, String, String)>{
      'up_to_date': (const AppUpdateView(), 'Up to date', 'Check now'),
      'checking': (
        const AppUpdateView(state: AppUpdateState(checking: true)),
        'Checking…',
        'Check now',
      ),
      'available': (
        const AppUpdateView(waiting: waiting),
        '1.4.0 is available',
        "What's new",
      ),
      'security': (
        const AppUpdateView(waiting: urgent),
        '1.4.1 fixes a security issue',
        "What's new",
      ),
      'failed': (
        const AppUpdateView(state: AppUpdateState(failed: true)),
        "Couldn't reach GitHub",
        'Check now',
      ),
      'off': (
        const AppUpdateView(automaticChecks: false),
        'Automatic checks off',
        'Check now',
      ),
    };

    for (final variant in goldenVariants.entries) {
      for (final shell
          in {
            'mobile': ShellMode.mobile,
            'simple': ShellMode.desktopSimple,
          }.entries) {
        for (final state in states.entries) {
          testWidgets('${state.key} ${shell.key} ${variant.key}', (
            tester,
          ) async {
            await pumpScreen(
              tester,
              framed(
                const Padding(
                  padding: EdgeInsets.all(16),
                  child: AppUpdateGroup(),
                ),
              ),
              mode: shell.value,
              size:
                  shell.value == ShellMode.mobile
                      ? const Size(390, 96)
                      : const Size(744, 96),
              variant: variant.value,
              appUpdate: state.value.$1,
            );
            expect(find.text(state.value.$2), findsOneWidget);
            expect(find.text(state.value.$3), findsOneWidget);
            await expectLater(
              find.byKey(frameKey),
              matchesGoldenFile(
                'goldens/app_update_row_${state.key}_${shell.key}_${variant.key}.png',
              ),
            );
          });
        }
      }
    }
  });
}
