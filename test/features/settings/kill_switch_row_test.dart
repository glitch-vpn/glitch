// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/layout/shell_mode.dart';
import 'package:glitch_vpn/data/data_providers.dart';
import 'package:glitch_vpn/features/settings/presentation/kill_switch_row.dart';
import 'package:glitch_vpn/i18n/translations.g.dart';

import '../../support/fake_system_kill_switch.dart';
import '../../support/pump_screen.dart';

final _labels = AppLocale.en.buildSync().settings.killSwitch;

void main() {
  setUpAll(loadAppFonts);

  Future<FakeSystemKillSwitch> pumpRow(WidgetTester tester, bool? on) async {
    final system = FakeSystemKillSwitch(on);
    await pumpScreen(
      tester,
      const KillSwitchRow(),
      mode: ShellMode.mobile,
      overrides: [systemKillSwitchProvider.overrideWithValue(system)],
    );
    return system;
  }

  testWidgets('says On when the system holds traffic', (tester) async {
    await pumpRow(tester, true);

    expect(find.text(_labels.on), findsOneWidget);
    expect(find.text(_labels.off), findsNothing);
  });

  testWidgets('says Off when it does not', (tester) async {
    await pumpRow(tester, false);

    expect(find.text(_labels.off), findsOneWidget);
  });

  testWidgets('shows no value where the system does not say', (tester) async {
    await pumpRow(tester, null);

    expect(find.text(_labels.title), findsOneWidget);
    expect(find.text(_labels.on), findsNothing);
    expect(find.text(_labels.off), findsNothing);
  });

  testWidgets('a tap opens the system settings', (tester) async {
    final system = await pumpRow(tester, false);

    await tester.tap(find.text(_labels.title));

    expect(system.settingsOpened, 1);
  });

  testWidgets('reads the setting again when the app returns', (tester) async {
    final system = await pumpRow(tester, false);

    system.on = true;
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();

    expect(find.text(_labels.on), findsOneWidget);
  });
}
