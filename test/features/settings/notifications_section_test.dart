// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/ui/glitch_settings_group.dart';
import 'package:glitch/core/ui/glitch_toggle.dart';
import 'package:glitch/data/data_providers.dart';
import 'package:glitch/data/db/app_database.dart';
import 'package:glitch/data/repositories/settings_repository.dart';
import 'package:glitch/data/repositories/subscription_repository.dart';
import 'package:glitch/data/vpn/autostart_permissions.dart';
import 'package:glitch/data/vpn/system_consents.dart';
import 'package:glitch/features/settings/presentation/settings_screen.dart';
import 'package:glitch/i18n/translations.g.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart' show VpnEngine;

import '../../support/fake_system_consents.dart';
import '../../support/pump_screen.dart';
import '../../support/results.dart';

final _labels = AppLocale.en.buildSync();

/// A widget test that unmounts the screen before it ends: the database's
/// streams leave a timer when their listeners go, which the test's own
/// teardown would find pending.
void screenTest(String name, Future<void> Function(WidgetTester) body) =>
    testWidgets(name, (tester) async {
      await body(tester);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(milliseconds: 10));
    });

void main() {
  setUpAll(loadAppFonts);

  late AppDatabase db;
  late SubscriptionRepository subscriptions;
  late SettingsRepository settings;
  late FakeSystemConsents consents;

  setUp(() {
    db = AppDatabase.inMemory();
    subscriptions = SubscriptionRepository(db);
    settings = SettingsRepository(db);
    consents = FakeSystemConsents(
      allowed: true,
      channels: {
        NoticeChannel.vpnStatus: ChannelSound.silent,
        NoticeChannel.announcements: ChannelSound.off,
        NoticeChannel.appUpdates: ChannelSound.sound,
      },
    );
  });
  tearDown(() => db.close());

  List<Override> overrides() => [
    appDatabaseProvider.overrideWithValue(db),
    settingsRepositoryProvider.overrideWithValue(settings),
    subscriptionRepositoryProvider.overrideWithValue(subscriptions),
    systemConsentsProvider.overrideWithValue(consents),
    notificationPermissionProvider.overrideWith(
      (ref) async => consents.allowed,
    ),
    availableEnginesProvider.overrideWith(
      (ref) async => {VpnEngine.xray, VpnEngine.mihomo},
    ),
  ];

  /// Adds [count] providers and returns the id of each.
  Future<List<int>> addProviders(WidgetTester tester, int count) async {
    return (await tester.runAsync(
      () async => [
        for (var index = 0; index < count; index++)
          valueOf(
            await subscriptions.createSubscription(
              'https://panel$index.example.com/sub',
            ),
          ).providerId,
      ],
    ))!;
  }

  Future<void> pumpSettings(
    WidgetTester tester,
    ShellMode mode, {
    String appVersion = '1.0.0',
  }) async {
    await pumpScreen(
      tester,
      const SettingsScreen(),
      mode: mode,
      appVersion: appVersion,
      overrides: overrides(),
      // The screen shows its loader until the preferences stream emits, and that
      // stream rebuilds on a ticker: frames are pumped by hand instead.
      settle: false,
      tickersEnabled: true,
    );
    await pumpFrames(tester);
    if (mode == ShellMode.mobile) {
      await tester.tap(find.text(_labels.notificationCentre.title));
      await pumpFrames(tester);
    }
  }

  Future<void> reveal(WidgetTester tester, String text) async {
    await tester.ensureVisible(find.text(text).first);
    await pumpFrames(tester);
  }

  Future<void> openAnnouncements(WidgetTester tester) async {
    await reveal(tester, _labels.settings.announcementsSection);
    await tester.tap(find.text(_labels.settings.announcementsSection).first);
    await pumpFrames(tester);
  }

  /// The Announcements row of the section, not the channel row of the same
  /// name under System notifications.
  Finder announcementsRow() => find.byWidgetPredicate(
    (widget) =>
        widget is GlitchSettingsRow &&
        widget.label == _labels.settings.announcementsSection &&
        widget.trail == GlitchRowTrail.link,
  );

  bool rowEnabled(WidgetTester tester, String label) =>
      tester
          .widget<GlitchSettingsRow>(
            find.widgetWithText(GlitchSettingsRow, label),
          )
          .enabled;

  Future<bool?> storedSwitch(
    WidgetTester tester,
    bool Function(AppPreferences) pick,
  ) async =>
      await tester.runAsync(() async => pick(await settings.watch().first));

  for (final mode in [ShellMode.mobile, ShellMode.desktopSimple]) {
    group(mode.name, () {
      screenTest('the Announcements row counts the providers that are on', (
        tester,
      ) async {
        final ids = await addProviders(tester, 3);
        await tester.runAsync(
          () => subscriptions.setAnnounceEnabled(ids.last, enabled: false),
        );
        await pumpSettings(tester, mode);
        await reveal(tester, _labels.settings.announcementsSection);

        expect(find.text('2 of 3 on'), findsOneWidget);
      });

      screenTest('no subscription, no Announcements row', (tester) async {
        await pumpSettings(tester, mode);

        expect(announcementsRow(), findsNothing);
        expect(find.text(_labels.notification.channelUpdates), findsWidgets);
      });

      screenTest('App updates is a stored switch', (tester) async {
        await pumpSettings(tester, mode);
        await reveal(tester, _labels.notification.channelUpdates);
        await tester.tap(find.text(_labels.notification.channelUpdates).first);
        await pumpFrames(tester);

        expect(await storedSwitch(tester, (p) => p.appUpdateChecks), isFalse);
      });

      for (final (version, initial) in [
        ('1.0.0', false),
        ('1.0.0-rc.4', true),
      ]) {
        screenTest('Test versions starts as $version has it, and is stored', (
          tester,
        ) async {
          final label = _labels.settings.notifications.testVersions;
          await pumpSettings(tester, mode, appVersion: version);
          await reveal(tester, label);
          expect(
            tester
                .widget<GlitchRowToggle>(
                  find.descendant(
                    of: find.widgetWithText(GlitchSettingsRow, label),
                    matching: find.byType(GlitchRowToggle),
                  ),
                )
                .value,
            initial,
          );

          await tester.tap(find.text(label));
          await pumpFrames(tester);

          final stored = await tester.runAsync(settings.read);
          expect(stored!.testVersions, !initial);
        });
      }

      screenTest(
        'All providers off greys the providers and keeps their picks; on '
        'restores them',
        (tester) async {
          final ids = await addProviders(tester, 3);
          await tester.runAsync(
            () => subscriptions.setAnnounceEnabled(ids.last, enabled: false),
          );
          await pumpSettings(tester, mode);
          await openAnnouncements(tester);

          final all = _labels.serverSelection.auto.allProviders;
          expect(find.text(all), findsOneWidget);
          expect(rowEnabled(tester, 'panel0.example.com'), isTrue);

          await tester.tap(find.text(all));
          await pumpFrames(tester);

          expect(rowEnabled(tester, 'panel0.example.com'), isFalse);
          expect(
            await storedSwitch(tester, (p) => p.announcementsEnabled),
            isFalse,
          );
          final kept = await tester.runAsync(
            () => subscriptions.watchAll().first,
          );
          expect(
            [for (final subscription in kept!) subscription.announceEnabled],
            [true, true, false],
          );

          await tester.tap(find.text(all));
          await pumpFrames(tester);

          expect(rowEnabled(tester, 'panel0.example.com'), isTrue);
          final restored = await tester.runAsync(
            () => subscriptions.watchAll().first,
          );
          expect(
            [
              for (final subscription in restored!)
                subscription.announceEnabled,
            ],
            [true, true, false],
          );
        },
      );

      screenTest('with All providers off the row reads Off', (tester) async {
        await addProviders(tester, 2);
        await tester.runAsync(() => settings.setAnnouncementsEnabled(false));
        await pumpSettings(tester, mode);
        await reveal(tester, _labels.settings.announcementsSection);

        expect(
          tester.widget<GlitchSettingsRow>(announcementsRow()).value,
          _labels.settings.notifications.off,
        );
      });

      screenTest('a tap on a provider switches it off', (tester) async {
        final ids = await addProviders(tester, 1);
        await pumpSettings(tester, mode);
        await openAnnouncements(tester);

        await tester.tap(find.text('panel0.example.com'));
        await pumpFrames(tester);

        final stored = await tester.runAsync(
          () => subscriptions.watchAll().first,
        );
        expect(stored!.single.providerId, ids.single);
        expect(stored.single.announceEnabled, isFalse);
      });
    });
  }

  group('System notifications', () {
    screenTest('a row per channel reads the system and opens its page', (
      tester,
    ) async {
      await pumpSettings(tester, ShellMode.mobile);
      await reveal(
        tester,
        _labels.settings.notifications.systemSection.toUpperCase(),
      );

      expect(find.text(_labels.settings.notifications.silent), findsOneWidget);
      expect(find.text(_labels.settings.notifications.sound), findsOneWidget);
      expect(find.text(_labels.settings.notifications.off), findsWidgets);

      await tester.tap(
        find.text(_labels.notification.channelAnnouncements).last,
      );
      await pumpFrames(tester);

      expect(consents.channelsOpened, [NoticeChannel.announcements]);
    });

    screenTest(
      'the phone offers VPN status once and shows a denied permission',
      (tester) async {
        consents.allowed = false;
        await pumpSettings(tester, ShellMode.mobile);
        final status = find.widgetWithText(
          GlitchSettingsRow,
          _labels.notification.channel,
        );
        expect(status, findsOneWidget);
        expect(
          find.descendant(
            of: status,
            matching: find.text(_labels.settings.notifications.off),
          ),
          findsOneWidget,
        );
        expect(
          find.text(_labels.settings.autostart.batteryUsage.title),
          findsNothing,
        );
        await tester.tap(status);
        await pumpFrames(tester);
        expect(consents.channelsOpened, [NoticeChannel.vpnStatus]);
      },
    );

    screenTest('read again when the app returns from the system', (
      tester,
    ) async {
      await pumpSettings(tester, ShellMode.mobile);
      await reveal(
        tester,
        _labels.settings.notifications.systemSection.toUpperCase(),
      );
      expect(find.text(_labels.settings.notifications.sound), findsOneWidget);

      consents.channels = {
        for (final channel in NoticeChannel.values)
          channel: ChannelSound.silent,
      };
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await pumpFrames(tester);

      expect(find.text(_labels.settings.notifications.sound), findsNothing);
      expect(
        find.text(_labels.settings.notifications.silent),
        findsNWidgets(3),
      );
    });

    screenTest('are not offered where the system has no channels', (
      tester,
    ) async {
      consents.offersStatusNotification = false;
      await pumpSettings(tester, ShellMode.mobile);

      expect(
        find.text(_labels.settings.notifications.systemSection.toUpperCase()),
        findsNothing,
      );
    });
  });
}
