// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/layout/shell_mode.dart';
import 'package:glitch_vpn/data/data_providers.dart' hide preferences;
import 'package:glitch_vpn/data/db/app_database.dart';
import 'package:glitch_vpn/data/repositories/settings_repository.dart';
import 'package:glitch_vpn/data/repositories/subscription_repository.dart';
import 'package:glitch_vpn/features/settings/presentation/settings_screen.dart';
import 'package:glitch_vpn/i18n/translations.g.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart' show VpnEngine;

import '../../support/fixtures.dart';
import '../../support/pump_screen.dart';
import '../../support/results.dart';

final _labels = AppLocale.en.buildSync();

void main() {
  setUpAll(loadAppFonts);

  late AppDatabase db;
  late SubscriptionRepository repository;

  setUp(() {
    db = AppDatabase.inMemory();
    repository = SubscriptionRepository(db);
  });
  tearDown(() => db.close());

  List<Override> overrides(
    Map<int, SubscriptionWithProvider> subscriptions,
  ) => [
    preferencesProvider.overrideWith(
      (ref) => Stream.value(preferences(desktopAdvanced: true)),
    ),
    appDatabaseProvider.overrideWithValue(db),
    settingsRepositoryProvider.overrideWithValue(SettingsRepository(db)),
    subscriptionRepositoryProvider.overrideWithValue(repository),
    subscriptionsProvider.overrideWith((ref) => Stream.value(subscriptions)),
    availableEnginesProvider.overrideWith(
      (ref) async => {VpnEngine.xray, VpnEngine.mihomo},
    ),
  ];

  Future<void> pumpSettings(
    WidgetTester tester,
    ShellMode mode,
    Map<int, SubscriptionWithProvider> subscriptions,
  ) async {
    await pumpScreen(
      tester,
      const SettingsScreen(),
      mode: mode,
      overrides: overrides(subscriptions),
      // The screen shows its loader until the preferences stream emits, and that
      // stream rebuilds on a ticker: frames are pumped by hand instead.
      settle: false,
      tickersEnabled: true,
    );
    await pumpFrames(tester);
  }

  for (final mode in [
    ShellMode.mobile,
    ShellMode.desktopSimple,
    ShellMode.desktopAdvanced,
  ]) {
    testWidgets('${mode.name}: a switch for each provider with a '
        'subscription, on by default', (tester) async {
      await pumpSettings(tester, mode, {
        1: subscriptionWithProvider(providerId: 1, providerName: 'Glitch VPN'),
        2: subscriptionWithProvider(
          providerId: 2,
          providerName: 'SpeedyVPN',
          announceEnabled: false,
        ),
      });

      expect(
        find.text(_labels.settings.notificationsSection.toUpperCase()),
        findsOneWidget,
      );
      expect(find.text('Glitch VPN'), findsOneWidget);
      expect(find.text('SpeedyVPN'), findsOneWidget);
    });

    testWidgets('${mode.name}: no subscription, no section', (tester) async {
      await pumpSettings(tester, mode, const {});

      expect(
        find.text(_labels.settings.notificationsSection.toUpperCase()),
        findsNothing,
      );
    });

    testWidgets('${mode.name}: a tap on the row switches the provider off', (
      tester,
    ) async {
      final providerId = await tester.runAsync(() async {
        final created = valueOf(
          await repository.createSubscription('https://panel.example.com/sub'),
        );
        return created.providerId;
      });

      await pumpSettings(tester, mode, {
        providerId!: subscriptionWithProvider(
          providerId: providerId,
          providerName: 'Glitch VPN',
        ),
      });

      await tester.ensureVisible(find.text('Glitch VPN'));
      await tester.tap(find.text('Glitch VPN'));
      await tester.pump();

      final stored = await tester.runAsync(() => repository.watchAll().first);
      expect(stored!.single.announceEnabled, isFalse);
    });
  }
}
