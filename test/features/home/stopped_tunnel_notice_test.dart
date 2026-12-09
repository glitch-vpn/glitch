// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/data/data_providers.dart';
import 'package:glitch/data/db/app_database.dart';
import 'package:glitch/data/repositories/active_connection.dart';
import 'package:glitch/data/repositories/settings_repository.dart';
import 'package:glitch/data/vpn/autostart_permissions.dart';
import 'package:glitch/features/home/presentation/stopped_tunnel_notice.dart';
import 'package:glitch/i18n/translations.g.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart';

import '../../support/fake_system_consents.dart';
import '../../support/fake_vpn_service.dart';
import '../../support/pump_screen.dart';

final _labels = AppLocale.en.buildSync();

Future<ActiveConnection> _endedSession() async {
  final db = AppDatabase.inMemory();
  addTearDown(db.close);
  final settings = SettingsRepository(db);
  await ActiveConnection(FakeVpnService(), settings).started([7]);
  final relaunched = ActiveConnection(FakeVpnService(), settings);
  await relaunched.restored;
  return relaunched;
}

void main() {
  setUpAll(loadAppFonts);

  Future<FakeSystemConsents> pumpNotice(
    WidgetTester tester, {
    required ActiveConnection active,
    VpnBatteryState? battery = VpnBatteryState.optimized,
    XiaomiAutostart? xiaomi,
  }) async {
    final consents = FakeSystemConsents();
    await pumpScreen(
      tester,
      const StoppedTunnelNotice(child: SizedBox.shrink()),
      settle: false,
      overrides: [
        activeConnectionProvider.overrideWithValue(active),
        systemConsentsProvider.overrideWithValue(consents),
        batteryStateProvider.overrideWith((ref) async => battery),
        xiaomiAutostartProvider.overrideWith((ref) async => xiaomi),
      ],
    );
    await pumpFrames(tester);
    return consents;
  }

  testWidgets('a tunnel the system ended offers Battery usage', (tester) async {
    final consents = await pumpNotice(tester, active: await _endedSession());

    expect(find.text(_labels.batteryRequest.stoppedBySystem), findsOneWidget);
    await tester.tap(find.text(_labels.settings.autostart.batteryUsage.title));
    await pumpFrames(tester);
    expect(consents.batteryRequests, 1);
  });

  testWidgets('an unrestricted stock phone says nothing', (tester) async {
    await pumpNotice(
      tester,
      active: await _endedSession(),
      battery: VpnBatteryState.unrestricted,
    );

    expect(find.text(_labels.batteryRequest.stoppedBySystem), findsNothing);
  });

  testWidgets('a live tunnel says nothing', (tester) async {
    final db = AppDatabase.inMemory();
    addTearDown(db.close);
    final settings = SettingsRepository(db);
    final active = ActiveConnection(FakeVpnService(), settings);
    await active.restored;

    await pumpNotice(tester, active: active);

    expect(find.text(_labels.batteryRequest.stoppedBySystem), findsNothing);
  });
}
