// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/data/data_providers.dart';
import 'package:glitch_vpn/data/repositories/settings_repository.dart';
import 'package:glitch_vpn/data/vpn/autostart_permissions.dart';
import 'package:glitch_vpn/i18n/translations.g.dart';

import '../../../support/fake_system_consents.dart';
import '../../../support/pump_screen.dart';
import '../../../support/tv_harness.dart';
import '../../../support/tv_settings_harness.dart';

final _labels = AppLocale.en.buildSync();

const _down = LogicalKeyboardKey.arrowDown;
const _right = LogicalKeyboardKey.arrowRight;
const _select = LogicalKeyboardKey.select;

Future<AppPreferences> _stored(WidgetTester tester) async {
  final container = ProviderScope.containerOf(
    tester.element(find.byType(Navigator).first),
  );
  return (await tester.runAsync(() async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    return container.read(settingsRepositoryProvider).read();
  }))!;
}

void main() {
  setUpAll(loadAppFonts);

  testWidgets('both off, the D-pad stands on Start automatically', (
    tester,
  ) async {
    await pumpTvSettings(tester);
    await pressKeys(tester, [_down, _right, _down]);

    expect(focusedSpot(), _labels.settings.autostart.title);
    expect(find.text(_labels.settings.connectOnLaunch), findsOneWidget);
    expect(find.text(_labels.settings.autostart.vpnAccess.title), findsNothing);
  });

  testWidgets('OK on each switch stores the opposite', (tester) async {
    await pumpTvSettings(tester);
    await pressKeys(tester, [_down, _right, _select]);
    expect((await _stored(tester)).connectOnLaunch, isTrue);

    await pressKeys(tester, [_down, _select]);
    expect((await _stored(tester)).startWithSystem, isTrue);
  });

  testWidgets('a missing VPN row is a stop and OK asks for consent', (
    tester,
  ) async {
    final consents = FakeSystemConsents();
    await pumpTvSettings(
      tester,
      startWithSystem: true,
      connectOnLaunch: true,
      extraOverrides: [
        vpnConsentProvider.overrideWith((ref) async => false),
        systemConsentsProvider.overrideWithValue(consents),
      ],
    );
    await pumpFrames(tester);
    await pressKeys(tester, [_down, _right, _down, _down]);

    expect(focusedSpot(), _labels.settings.autostart.vpnAccess.title);
    final paddings = tester.widgetList<Padding>(
      find.ancestor(
        of: find.text(_labels.settings.autostart.vpnAccess.title),
        matching: find.byType(Padding),
      ),
    );
    expect(
      paddings.map((padding) => padding.padding),
      contains(const EdgeInsets.only(left: 35)),
    );

    await pressKeys(tester, [_select]);
    expect(consents.vpnConsentsRequested, 1);
  });

  testWidgets('a granted VPN row is drawn and skipped', (tester) async {
    await pumpTvSettings(
      tester,
      startWithSystem: true,
      extraOverrides: [vpnConsentProvider.overrideWith((ref) async => true)],
    );
    await pumpFrames(tester);
    await pressKeys(tester, [_down, _right, _down, _down]);

    expect(
      find.text(_labels.settings.autostart.vpnAccess.allowed),
      findsOneWidget,
    );
    expect(focusedSpot(), _labels.settings.tlsFingerprint.title);
  });
}
