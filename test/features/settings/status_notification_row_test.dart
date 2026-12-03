// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/ui/glitch_settings_group.dart';
import 'package:glitch_vpn/data/data_providers.dart';
import 'package:glitch_vpn/features/settings/presentation/status_notification_row.dart';
import 'package:glitch_vpn/i18n/translations.g.dart';

import '../../support/fake_system_consents.dart';
import '../../support/pump_screen.dart';

final _labels = AppLocale.en.translations.settings.statusNotification;

Future<FakeSystemConsents> _pump(
  WidgetTester tester, {
  required bool allowed,
}) async {
  final consents = FakeSystemConsents(allowed: allowed);
  await pumpScreen(
    tester,
    const Material(
      child: GlitchSettingsGroup(children: [StatusNotificationRow()]),
    ),
    overrides: [systemConsentsProvider.overrideWithValue(consents)],
  );
  return consents;
}

void main() {
  setUpAll(loadAppFonts);

  testWidgets('says On where Android shows the notification', (tester) async {
    await _pump(tester, allowed: true);

    expect(find.text(_labels.title), findsOneWidget);
    expect(find.text(_labels.on), findsOneWidget);
  });

  testWidgets(
    'says Off where Android holds it back, and a tap opens its page',
    (tester) async {
      final consents = await _pump(tester, allowed: false);

      expect(find.text(_labels.off), findsOneWidget);

      await tester.tap(find.text(_labels.title));
      await tester.pump();

      expect(consents.settingsOpened, 1);
    },
  );
}
