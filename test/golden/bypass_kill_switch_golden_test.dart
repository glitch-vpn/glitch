// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/app/home_shell.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/theme/theme_variant.dart';
import 'package:glitch/core/time/clock.dart';
import 'package:glitch/core/ui/glitch_dialog.dart';
import 'package:glitch/data/db/tables.dart';
import 'package:glitch/data/repositories/config_repository.dart';
import 'package:glitch/features/home/application/home_notifier.dart';
import 'package:glitch/features/home/presentation/bypass_question.dart';
import 'package:glitch/app/home_style.dart';
import 'package:glitch/i18n/translations.g.dart';

import '../support/fixtures.dart';
import '../support/home_harness.dart';
import '../support/kill_switch_hold.dart';
import '../support/pump_screen.dart';

/// The question a press on Update or Update all asks while the kill switch
/// holds (K15), over the table and over the List.
void main() {
  setUpAll(loadAppFonts);
  const windows = TargetPlatformVariant({TargetPlatform.windows});
  const secure = 'https://sub.example.com/sub';
  const long = (
    name: 'Northern Lights Private Network',
    url: 'http://sub.northern-lights.example:8443/sub',
  );

  Future<void> asks(
    WidgetTester tester,
    ThemeVariant variant, {
    required ShellMode mode,
    required void Function(BypassKillSwitch question) ask,
    HomeStyle style = HomeStyle.button,
    AppLocale locale = AppLocale.en,
  }) async {
    final hold = KillSwitchHold();
    await pumpHome(
      tester,
      root: const HomeShell(animate: false),
      mode: mode,
      variant: variant,
      locale: locale,
      overrides: [
        ...homeOverrides(
          vpn: hold.vpn,
          subscriptions: {
            2: meteredSubscription(2, 'Example VPN', 20, refillAt: refillDate),
          },
          groups: [
            ProviderWithServers(
              provider: subscriptionProvider(2, 'Example VPN'),
              servers: [
                savedServer(
                  1,
                  'Amsterdam 1',
                  providerId: 2,
                  countryCode: 'nl',
                ).copyWith(lastPingMs: const Value(1200)),
              ],
            ),
          ],
        ),
        ...hold.stateOverrides,
        homeStyleProvider.overrideWithValue(style),
        homeCollectingProvider.overrideWithValue(false),
        clockProvider.overrideWithValue(() => DateTime(2026, 8, 10)),
      ],
    );
    await pumpFrames(tester);
    ask(BypassKillSwitch(tester.element(find.byType(HomeShell))));
    await pumpFrames(tester);
    FocusManager.instance.primaryFocus?.unfocus();
    await precacheVisibleImages(tester, settle: false);
    await pumpFrames(tester);
  }

  void askOne(BypassKillSwitch question) =>
      unawaited(question.askToUpdate(secure, name: 'Example VPN'));
  void askAll(BypassKillSwitch question) =>
      unawaited(question.askToUpdateAll({1: secure, 2: secure}));

  for (final variant in goldenVariants.entries) {
    // Design golden: SP54 goldens/bypass_kill_switch_sp54
    // Design golden: SP55 goldens/bypass_kill_switch_sp55
    // Design golden: LS33 goldens/bypass_kill_switch_ls33
    // Design golden: LS34 goldens/bypass_kill_switch_ls34
    for (final (id, mode, style, ask) in [
      ('sp54', ShellMode.desktopAdvanced, HomeStyle.button, askOne),
      ('sp55', ShellMode.desktopAdvanced, HomeStyle.button, askAll),
      ('ls33', ShellMode.desktopSimple, HomeStyle.list, askOne),
      ('ls34', ShellMode.desktopSimple, HomeStyle.list, askAll),
    ]) {
      testWidgets('${id.toUpperCase()} in ${variant.key}', (tester) async {
        await asks(tester, variant.value, mode: mode, style: style, ask: ask);
        await expectLater(
          find.byType(MaterialApp),
          matchesGoldenFile(
            'goldens/bypass_kill_switch_${id}_${variant.key}.png',
          ),
        );
      }, variant: windows);
    }

    // The card by itself: the longest question, all of them over http, and the
    // longest again in the language with the longest words.
    for (final (name, locale, ask)
        in <(String, AppLocale, void Function(BypassKillSwitch))>[
          (
            'longest',
            AppLocale.en,
            (question) =>
                unawaited(question.askToUpdate(long.url, name: long.name)),
          ),
          (
            'longest_de',
            AppLocale.de,
            (question) =>
                unawaited(question.askToUpdate(long.url, name: long.name)),
          ),
          (
            'all_unencrypted',
            AppLocale.en,
            (question) =>
                unawaited(question.askToUpdateAll({1: secure, 2: long.url})),
          ),
        ]) {
      testWidgets('$name in ${variant.key}', (tester) async {
        await asks(
          tester,
          variant.value,
          mode: ShellMode.desktopSimple,
          locale: locale,
          ask: ask,
        );
        await expectLater(
          find.byType(GlitchDialog),
          matchesGoldenFile(
            'goldens/bypass_kill_switch_${name}_${variant.key}.png',
          ),
        );
      }, variant: windows);
    }
  }
}
