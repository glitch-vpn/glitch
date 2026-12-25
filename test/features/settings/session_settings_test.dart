// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart' show ProviderScope;
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/ui/glitch_select.dart';
import 'package:glitch/core/ui/standard_choice_row.dart';
import 'package:glitch/data/data_providers.dart' hide preferences;
import 'package:glitch/data/db/app_database.dart';
import 'package:glitch/features/settings/presentation/routing_changes.dart';
import 'package:glitch/features/settings/presentation/settings_screen.dart';
import 'package:glitch/i18n/translations.g.dart';
import 'package:glitch_vpn_core/vpn_status_channel.dart';

import '../../support/fake_vpn_service.dart';
import '../../support/fixtures.dart';
import '../../support/held_routing.dart';
import '../../support/pump_screen.dart';

final _labels = AppLocale.en.buildSync();

/// Every setting that only a session's start reads, which a change made while
/// a session is up reconnects for by itself.
void main() {
  setUpAll(loadAppFonts);

  late AppDatabase db;
  late ReconnectsAsked asks;

  setUp(() {
    db = AppDatabase.inMemory();
    asks = ReconnectsAsked();
  });
  tearDown(() => db.close());

  Future<void> pumpSettings(
    WidgetTester tester,
    ShellMode mode, {
    required VpnStatus status,
  }) async {
    final List<Override> overrides = [
      // A drift stream outlives the tree; the section it feeds is not under test.
      subscriptionsProvider.overrideWith((ref) => Stream.value(const {})),
      preferencesProvider.overrideWith(
        (ref) => Stream.value(preferences(desktopAdvanced: true)),
      ),
      appDatabaseProvider.overrideWithValue(db),
      vpnServiceProvider.overrideWithValue(FakeVpnService()..emit(status)),
      ...asks.overrides,
    ];
    await pumpScreen(
      tester,
      const HeldRoutingListener(child: SettingsScreen()),
      mode: mode,
      overrides: overrides,
      settle: false,
      tickersEnabled: true,
    );
    await pumpFrames(tester);
    await pumpFrames(tester);
    if (status != VpnStatus.connected) return;
    // On more than one server, where a balancer's strategy counts.
    await startSession(
      ProviderScope.containerOf(tester.element(find.byType(SettingsScreen))),
      servers: const [1, 2],
    );
    await pumpFrames(tester);
  }

  Future<void> openConnectionTab(WidgetTester tester) async {
    await tester.tap(find.text(_labels.settings.tab.connection));
    await pumpFrames(tester);
  }

  Future<void> tapRow(WidgetTester tester, String label) async {
    await tester.scrollUntilVisible(
      find.text(label),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text(label));
    await pumpFrames(tester);
  }

  Finder choice(String label) => find.descendant(
    of: find.byType(StandardChoiceRow),
    matching: find.text(label),
  );

  final changes = <String, Future<void> Function(WidgetTester tester)>{
    'Disable IPv6': (tester) async {
      await openConnectionTab(tester);
      await tapRow(tester, _labels.settings.disableIpv6.title);
    },
    'Disable UDP': (tester) async {
      await openConnectionTab(tester);
      await tapRow(tester, _labels.settings.disableUdp.title);
    },
    'a balancer strategy': (tester) async {
      await tapRow(tester, _labels.balancer.xrayTitle);
      await tester.tap(choice(_labels.balancer.random));
      await pumpFrames(tester);
    },
    'the TLS fingerprint': (tester) async {
      await openConnectionTab(tester);
      await tester.tap(find.byType(GlitchSelect<String?>));
      await pumpFrames(tester);
      await tester.tap(find.text('firefox'));
      await pumpFrames(tester);
    },
  };

  for (final MapEntry(key: name, value: change) in changes.entries) {
    testWidgets('$name takes hold by itself while a session is up', (
      tester,
    ) async {
      await pumpSettings(
        tester,
        ShellMode.desktopAdvanced,
        status: VpnStatus.connected,
      );

      await change(tester);

      expect(asks.count, 1);
    });

    testWidgets('$name starts nothing with no session', (tester) async {
      await pumpSettings(
        tester,
        ShellMode.desktopAdvanced,
        status: VpnStatus.disconnected,
      );

      await change(tester);

      expect(asks.count, 0);
    });
  }

  for (final (title, row) in [
    ('Disable IPv6', _labels.settings.disableIpv6.title),
    ('Disable UDP', _labels.settings.disableUdp.title),
  ]) {
    testWidgets('$title on the phone takes hold by itself', (tester) async {
      await pumpSettings(tester, ShellMode.mobile, status: VpnStatus.connected);

      await openConnectionTab(tester);
      await tapRow(tester, row);

      expect(asks.count, 1);
    });
  }

  testWidgets('a setting a live session reads at once costs no reconnect', (
    tester,
  ) async {
    await pumpSettings(
      tester,
      ShellMode.desktopAdvanced,
      status: VpnStatus.connected,
    );

    await openConnectionTab(tester);
    await tapRow(tester, _labels.settings.hwid.title);

    expect(asks.count, 0);
  });
}
