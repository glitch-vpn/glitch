// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/app/home_shell.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/ui/glitch_toast.dart';
import 'package:glitch/data/vpn/windows_kill_switch.dart';
import 'package:glitch/features/home/application/home_notifier.dart';
import 'package:glitch/features/home/presentation/server_actions.dart';
import 'package:glitch/features/settings/presentation/app_update_row.dart';
import 'package:glitch/i18n/translations.g.dart';

import '../../support/fake_vpn_service.dart';
import '../../support/fixtures.dart';
import '../../support/home_harness.dart';
import '../../support/pump_screen.dart';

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
}
