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
import 'package:glitch/data/vpn/process_end.dart';
import 'package:glitch/features/home/presentation/stopped_tunnel_notice.dart';
import 'package:glitch/i18n/translations.g.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart';
import 'package:glitch_vpn_core/vpn_status_channel.dart';

import '../../support/fake_system_consents.dart';
import '../../support/fake_vpn_service.dart';
import '../../support/pump_screen.dart';

final _labels = AppLocale.en.buildSync();

const _crash = 4;
const _userRequested = 10;
const _packageUpdated = 16;

PreviousProcessFacts _end({
  int? reason = processExitLowMemory,
  int currentBootCount = 4,
  bool available = true,
  int recordedProcessId = 10,
  int currentProcessId = 11,
  List<RecordedProcessExit>? exits,
}) {
  return PreviousProcessFacts(
    available: available,
    recordedBootCount: 4,
    currentBootCount: currentBootCount,
    recordedProcessId: recordedProcessId,
    currentProcessId: currentProcessId,
    exits:
        exits ??
        [
          if (reason != null)
            RecordedProcessExit(processId: recordedProcessId, reason: reason),
        ],
  );
}

class _FixedEnd implements PreviousProcessEnd {
  const _FixedEnd(this.facts);

  final PreviousProcessFacts facts;

  @override
  Future<void> rememberBoot() async {}

  @override
  Future<PreviousProcessFacts> read() async => facts;
}

Future<({ActiveConnection connection, AppDatabase database})> _endedSession([
  PreviousProcessFacts? facts,
]) async {
  facts ??= _end();
  final database = AppDatabase.inMemory();
  final settings = SettingsRepository(database);
  await ActiveConnection(
    FakeVpnService(),
    settings,
    processEnd: _FixedEnd(facts),
  ).started([7]);
  final connection = ActiveConnection(
    FakeVpnService(),
    settings,
    processEnd: _FixedEnd(facts),
  );
  await connection.restored;
  return (connection: connection, database: database);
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
    final session = await _endedSession();
    addTearDown(session.database.close);
    final consents = await pumpNotice(tester, active: session.connection);

    expect(find.text(_labels.batteryRequest.stoppedBySystem), findsOneWidget);
    await tester.tap(find.text(_labels.settings.autostart.batteryUsage.title));
    await pumpFrames(tester);
    expect(consents.batteryRequests, 1);
  });

  testWidgets('a reboot, an update, a force-stop and a crash say nothing', (
    tester,
  ) async {
    final ends = [
      _end(currentBootCount: 5),
      _end(reason: _packageUpdated),
      _end(reason: _userRequested),
      _end(reason: _crash),
      _end(reason: processExitOther, available: false),
      _end(
        exits: const [
          RecordedProcessExit(processId: 20, reason: processExitOther),
          RecordedProcessExit(processId: 10, reason: _crash),
        ],
      ),
    ];
    for (final facts in ends) {
      final session = await _endedSession(facts);
      await pumpNotice(tester, active: session.connection);
      expect(find.text(_labels.batteryRequest.stoppedBySystem), findsNothing);
      await session.database.close();
    }
  });

  testWidgets('an unrestricted stock phone says nothing', (tester) async {
    final session = await _endedSession();
    addTearDown(session.database.close);
    await pumpNotice(
      tester,
      active: session.connection,
      battery: VpnBatteryState.unrestricted,
    );

    expect(find.text(_labels.batteryRequest.stoppedBySystem), findsNothing);
  });

  testWidgets('a live tunnel says nothing', (tester) async {
    final db = AppDatabase.inMemory();
    addTearDown(db.close);
    final settings = SettingsRepository(db);
    final facts = _end();
    await ActiveConnection(
      FakeVpnService(),
      settings,
      processEnd: _FixedEnd(facts),
    ).started([7]);
    final vpn =
        FakeVpnService()
          ..reportedStatus = VpnStatusUpdate.now(VpnStatus.connected);
    final active = ActiveConnection(
      vpn,
      settings,
      processEnd: _FixedEnd(facts),
    );
    await active.restored;

    expect(await active.systemStoppedTheTunnel, isFalse);
    await pumpNotice(tester, active: active);

    expect(find.text(_labels.batteryRequest.stoppedBySystem), findsNothing);
  });
}
