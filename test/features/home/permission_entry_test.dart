// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/app/home_shell.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/ui/connect_button.dart';
import 'package:glitch/core/ui/permission_screen.dart';
import 'package:glitch/core/ui/play_button.dart';
import 'package:glitch/data/data_providers.dart';
import 'package:glitch/data/vpn/autostart_permissions.dart';
import 'package:glitch/i18n/translations.g.dart';
import 'package:glitch_vpn_core/vpn_status_channel.dart';

import '../../support/fake_system_consents.dart';
import '../../support/play_home_harness.dart';
import '../../support/pump_screen.dart';
import '../../support/tv_harness.dart';

// Where the permission screens enter the app: a press on Connect, a press on
// Play and the shell's first Connected, each through the page that owns it.

final _labels = AppLocale.en.translations;

void main() {
  setUpAll(loadAppFonts);

  testWidgets(
    'a press on Connect shows the VPN disclosure and connects nothing',
    (tester) async {
      final service = await pumpHomeOver(
        tester,
        root: const HomeShell(animate: false),
        mode: ShellMode.mobile,
        extraOverrides: [
          systemConsentsProvider.overrideWithValue(FakeSystemConsents()),
          vpnConsentProvider.overrideWith((ref) async => false),
        ],
      );

      await tester.tap(find.byType(ConnectButton));
      await pumpFrames(tester);

      expect(find.byType(PermissionScreen), findsOneWidget);
      expect(find.text(_labels.onboarding.vpnDisclosure.title), findsWidgets);
      expect(service.connected, isNull);
    },
  );

  testWidgets('a press on Play shows the VPN disclosure and connects nothing', (
    tester,
  ) async {
    final service = await pumpPlayHome(
      tester,
      extraOverrides: [
        systemConsentsProvider.overrideWithValue(FakeSystemConsents()),
        vpnConsentProvider.overrideWith((ref) async => false),
      ],
    );

    await tester.tap(find.byType(PlayButton));
    await pumpFrames(tester);

    expect(find.byType(PermissionScreen), findsOneWidget);
    expect(service.connected, isNull);
  });

  testWidgets('the first Connected of the shell opens the notifications ask', (
    tester,
  ) async {
    final service = await pumpPlayHome(
      tester,
      extraOverrides: [
        systemConsentsProvider.overrideWithValue(FakeSystemConsents()),
      ],
    );
    expect(find.byType(PermissionScreen), findsNothing);

    service.emit(VpnStatus.connected);
    await pumpFrames(tester);

    expect(find.byType(PermissionScreen), findsOneWidget);
    expect(find.text(_labels.onboarding.notifications.title), findsWidgets);
  });
}
