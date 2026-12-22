// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/ui/vpn_consent.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/features/home/presentation/permission_flow.dart';

import '../support/pump_screen.dart';
import '../support/tablet_harness.dart';

// K45's permission screens: the VPN disclosure on the phone, the tablet and
// the television, and the notifications' rationale in its two shapes on the
// phone. The screens are drawn on their own, without the route that shows
// them; a golden cannot see that Back leaves without consent, which
// `permission_flow_test.dart` drives.

Widget _vpnDisclosure() => const VpnDisclosureScreen();

Widget _killSwitchDisclosure() =>
    const VpnDisclosureScreen(asker: VpnConsentAsker.killSwitchRow);

Widget _rationale({required bool again}) =>
    NotificationRationaleScreen(again: again);

void main() {
  setUpAll(loadAppFonts);

  Future<void> expectFrame(WidgetTester tester, String name) =>
      expectLater(find.byKey(frameKey), matchesGoldenFile('goldens/$name.png'));

  for (final variant in goldenVariants.entries) {
    // Design golden: OM6 goldens/permission_vpn_disclosure_mobile
    testWidgets('om6 VPN disclosure, phone, ${variant.key}', (tester) async {
      await pumpScreen(
        tester,
        framed(underStatusBar(_vpnDisclosure())),
        variant: variant.value,
      );

      await expectFrame(
        tester,
        'permission_vpn_disclosure_mobile_${variant.key}',
      );
    });

    // Design golden: OB3 goldens/permission_vpn_disclosure_tablet
    testWidgets('ob3 VPN disclosure, tablet, ${variant.key}', (tester) async {
      await pumpScreen(
        tester,
        framed(_vpnDisclosure()),
        mode: ShellMode.tablet,
        size: tabletPortrait,
        variant: variant.value,
      );

      await expectFrame(
        tester,
        'permission_vpn_disclosure_tablet_${variant.key}',
      );
    });

    // Design golden: OM21 goldens/permission_vpn_disclosure_kill_switch_mobile
    testWidgets('om21 kill switch VPN disclosure, phone, ${variant.key}', (
      tester,
    ) async {
      await pumpScreen(
        tester,
        framed(underStatusBar(_killSwitchDisclosure())),
        variant: variant.value,
      );

      await expectFrame(
        tester,
        'permission_vpn_disclosure_kill_switch_mobile_${variant.key}',
      );
    });

    // OM21's words in OB3's column.
    testWidgets('om21 kill switch VPN disclosure, tablet, ${variant.key}', (
      tester,
    ) async {
      await pumpScreen(
        tester,
        framed(_killSwitchDisclosure()),
        mode: ShellMode.tablet,
        size: tabletPortrait,
        variant: variant.value,
      );

      await expectFrame(
        tester,
        'permission_vpn_disclosure_kill_switch_tablet_${variant.key}',
      );
    });

    // Design golden: OM10 goldens/permission_notifications_mobile
    testWidgets('om10 notifications rationale, phone, ${variant.key}', (
      tester,
    ) async {
      await pumpScreen(
        tester,
        framed(underStatusBar(_rationale(again: false))),
        variant: variant.value,
      );

      await expectFrame(
        tester,
        'permission_notifications_mobile_${variant.key}',
      );
    });

    // Design golden: OM12 goldens/permission_notifications_again_mobile
    testWidgets('om12 notifications rationale again, phone, ${variant.key}', (
      tester,
    ) async {
      await pumpScreen(
        tester,
        framed(underStatusBar(_rationale(again: true))),
        variant: variant.value,
      );

      await expectFrame(
        tester,
        'permission_notifications_again_mobile_${variant.key}',
      );
    });
  }

  for (final variant in goldenTelevisionVariants.entries) {
    // Design golden: TV129 goldens/permission_vpn_disclosure_tv
    testWidgets('tv129 VPN disclosure, television, ${variant.key}', (
      tester,
    ) async {
      await pumpScreen(
        tester,
        framed(_vpnDisclosure()),
        mode: ShellMode.television,
        variant: variant.value,
        // The focus ring of Continue lands only with live tickers.
        settle: false,
        tickersEnabled: true,
      );
      await pumpFrames(tester);

      await expectFrame(tester, 'permission_vpn_disclosure_tv_${variant.key}');
    });
  }
}
