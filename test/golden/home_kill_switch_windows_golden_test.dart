// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/app/home_shell.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/ui/glitch_toast.dart';
import 'package:glitch/data/repositories/config_repository.dart';
import 'package:glitch/data/repositories/server_selection.dart';
import 'package:glitch/features/home/application/home_notifier.dart';
import 'package:glitch/features/home/application/subscription_status.dart';
import 'package:glitch/features/home/presentation/home_screen.dart';
import 'package:glitch/features/home/presentation/server_actions.dart';
import 'package:glitch/data/vpn/windows_kill_switch.dart';
import 'package:glitch/features/settings/presentation/app_update_row.dart';
import 'package:glitch/i18n/translations.g.dart';
import 'package:glitch_vpn_core/vpn_stats_channel.dart';
import 'package:glitch_vpn_core/vpn_status_channel.dart';

import '../support/fake_vpn_service.dart';
import '../support/fixtures.dart';
import '../support/home_harness.dart';
import '../support/pump_screen.dart';

void main() {
  setUpAll(loadAppFonts);
  const windows = TargetPlatformVariant({TargetPlatform.windows});
  final words = AppLocale.en.buildSync();

  for (final mode in [ShellMode.desktopSimple, ShellMode.desktopAdvanced]) {
    testWidgets('collecting leaves out the held line on $mode', (tester) async {
      await pumpHome(
        tester,
        mode: mode,
        root: const HomeShell(animate: false),
        overrides: [
          ...homeOverrides(vpn: FakeVpnService()),
          homeCollectingProvider.overrideWithValue(true),
          windowsKillSwitchProvider.overrideWithValue(
            const WindowsKillSwitchState(on: true, reported: true),
          ),
        ],
      );
      expect(find.text(words.home.status.collecting), findsOneWidget);
      expect(find.text(words.home.killSwitchHolds), findsNothing);
    }, variant: windows);
  }

  for (final update in [false, true]) {
    testWidgets(
      '${update ? 'Update check' : 'Server ping'} warns with no action',
      (tester) async {
        final vpn = FakeVpnService();
        late WidgetRef actionRef;
        await pumpHome(
          tester,
          mode: ShellMode.desktopSimple,
          root: Consumer(
            builder: (context, ref, _) {
              actionRef = ref;
              return const Material(child: AppUpdateGroup());
            },
          ),
          overrides: [
            ...homeOverrides(vpn: vpn),
            windowsKillSwitchProvider.overrideWithValue(
              const WindowsKillSwitchState(on: true, reported: true),
            ),
          ],
        );
        if (update) {
          await tester.tap(find.text(words.settings.about.update.checkNow));
        } else {
          final context = tester.element(find.byType(AppUpdateGroup));
          await measureServerPing(
            context,
            actionRef,
            savedServer(1, 'Amsterdam 1'),
          );
        }
        await pumpFrames(tester);

        final toast = tester.widget<GlitchToast>(find.byType(GlitchToast));
        expect(toast.type, GlitchToastType.warning);
        expect(toast.actionLabel, isNull);
        expect(
          find.text(words.settings.killSwitch.connectFirst),
          findsOneWidget,
        );
        expect(vpn.pingedLinks, isEmpty);
      },
      variant: windows,
    );
  }

  for (final variant in goldenVariants.entries) {
    // Design golden: SS36 goldens/home_kill_switch_held_simple
    // Design golden: SS37 goldens/home_kill_switch_error_simple
    // Design golden: SS38 goldens/home_kill_switch_refresh_simple
    // Design golden: SP28 goldens/home_kill_switch_held_advanced
    for (final (scene, shell, phase, refresh) in [
      ('held', 'simple', VpnStatus.disconnected, false),
      ('error', 'simple', VpnStatus.error, false),
      ('refresh', 'simple', VpnStatus.disconnected, true),
      ('held', 'advanced', VpnStatus.disconnected, false),
    ]) {
      testWidgets('$scene on $shell in ${variant.key}', (tester) async {
        final vpn = FakeVpnService();
        final server = savedServer(
          1,
          'Amsterdam 1',
          providerId: 2,
          countryCode: 'nl',
        ).copyWith(lastPingMs: const Value(1200));
        await pumpHome(
          tester,
          root: const HomeShell(animate: false),
          mode: goldenShells[shell]!,
          variant: variant.value,
          overrides: [
            ...homeOverrides(
              vpn: vpn,
              subscriptions: {
                2: meteredSubscription(
                  2,
                  'Example VPN',
                  20,
                  refillAt: refillDate,
                ),
              },
              groups: [
                ProviderWithServers(
                  provider: subscriptionProvider(2, 'Example VPN'),
                  servers: [server],
                ),
              ],
            ),
            statusBarMomentProvider.overrideWithValue(DateTime(2026, 8, 10)),
            windowsKillSwitchProvider.overrideWithValue(
              const WindowsKillSwitchState(on: true, reported: true),
            ),
            homeControllerProvider.overrideWith(
              () => SelectedHomeController(SelectedServer(server.id)),
            ),
          ],
        );
        vpn.emit(phase);
        await pumpFrames(tester);
        expect(find.text(words.home.killSwitchHolds), findsOneWidget);

        if (refresh) {
          final context = tester.element(find.byType(HomeScreen));
          final container = ProviderScope.containerOf(context);
          unawaited(
            refreshEverySubscription(
              context,
              container.read(homeControllerProvider.notifier),
            ),
          );
          await pumpFrames(tester);
          expect(
            find.text(words.settings.killSwitch.connectFirst),
            findsOneWidget,
          );
        }

        await precacheVisibleImages(tester, settle: false);
        await pumpFrames(tester);
        await expectLater(
          find.byType(MaterialApp),
          matchesGoldenFile(
            'goldens/home_kill_switch_${scene}_${shell}_${variant.key}.png',
          ),
        );

        if (!refresh && phase == VpnStatus.disconnected) {
          vpn.emit(VpnStatus.connecting);
          await pumpFrames(tester);
          expect(find.text(words.home.killSwitchHolds), findsNothing);
          vpn.emit(VpnStatus.connected);
          await pumpFrames(tester);
          vpn.emitStats(VpnStats.now(0, 0, 1000, linkUp: false));
          await pumpFrames(tester);
          expect(find.text(words.home.killSwitchHolds), findsNothing);
        }
      }, variant: windows);
    }
  }
}
