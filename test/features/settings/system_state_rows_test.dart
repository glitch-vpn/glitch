// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/theme/glitch_tokens.dart';
import 'package:glitch/core/ui/glitch_settings_group.dart';
import 'package:glitch/data/data_providers.dart' hide preferences;
import 'package:glitch/data/vpn/autostart_permissions.dart';
import 'package:glitch/data/vpn/system_consents.dart';
import 'package:glitch/features/settings/presentation/system_state_rows.dart';
import 'package:glitch/i18n/translations.g.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart';

import '../../support/fake_system_consents.dart';
import '../../support/fixtures.dart';
import '../../support/pump_screen.dart';

final _labels = AppLocale.en.buildSync();

void main() {
  setUpAll(loadAppFonts);

  final opens = <int>[0];

  Future<FakeSystemConsents> pumpRows(
    WidgetTester tester, {
    bool start = false,
    bool? notifications = true,
    VpnBatteryState? battery = VpnBatteryState.unrestricted,
    XiaomiAutostart? xiaomi,
    Map<NoticeChannel, ChannelSound> channels = const {
      NoticeChannel.vpnStatus: ChannelSound.sound,
    },
    bool batteryRequestSucceeds = true,
    bool batteryExemptionAvailable = true,
  }) async {
    opens[0] = 0;
    final consents =
        FakeSystemConsents(channels: channels)
          ..batteryUnrestricted = batteryRequestSucceeds
          ..batteryExemptionAvailable = batteryExemptionAvailable;
    await pumpScreen(
      tester,
      const Material(child: SystemStateRows()),
      settle: false,
      // The preference stream and the permission reads notify on a ticker.
      tickersEnabled: true,
      overrides: [
        preferencesProvider.overrideWith(
          (ref) => Stream.value(preferences(startWithSystem: start)),
        ),
        systemConsentsProvider.overrideWithValue(consents),
        notificationPermissionProvider.overrideWith(
          (ref) async => notifications,
        ),
        batteryStateProvider.overrideWith((ref) async => battery),
        xiaomiAutostartProvider.overrideWith((ref) async => xiaomi),
        openXiaomiAutostartProvider.overrideWith(
          (ref) => () async {
            opens[0]++;
          },
        ),
      ],
    );
    await pumpFrames(tester);
    return consents;
  }

  GlitchSettingsRow row(WidgetTester tester, String label) {
    return tester.widget<GlitchSettingsRow>(
      find
          .ancestor(
            of: find.text(label),
            matching: find.byType(GlitchSettingsRow),
          )
          .first,
    );
  }

  testWidgets('stock Android shows the channel and the battery limit', (
    tester,
  ) async {
    final consents = await pumpRows(tester);
    final words = _labels.settings;

    expect(find.text(_labels.notification.channel), findsOneWidget);
    expect(find.text(words.autostart.on), findsOneWidget);
    expect(
      find.text(words.autostart.batteryUsage.unrestricted),
      findsOneWidget,
    );
    expect(find.text(words.autostart.xiaomiAutostart), findsNothing);

    await tester.tap(find.text(_labels.notification.channel));
    await pumpFrames(tester);
    expect(consents.channelsOpened, [NoticeChannel.vpnStatus]);

    await tester.tap(find.text(words.autostart.batteryUsage.title));
    await pumpFrames(tester);
    expect(consents.batteryRequests, 0);
    expect(consents.batteryPagesOpened, 1);
  });

  testWidgets('a resume reads the channel through the permission refresh', (
    tester,
  ) async {
    final consents = await pumpRows(tester);
    expect(
      tester.state(find.byType(SystemStateRows)),
      isNot(isA<WidgetsBindingObserver>()),
    );

    consents.channels = const {NoticeChannel.vpnStatus: ChannelSound.off};
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await pumpFrames(tester);

    expect(find.text(_labels.settings.autostart.off), findsOneWidget);
    expect(find.text(_labels.settings.autostart.on), findsNothing);
  });

  testWidgets('VPN status is On before the channel exists', (tester) async {
    await pumpRows(tester, channels: const {});

    expect(find.text(_labels.settings.autostart.on), findsOneWidget);
    expect(find.text(_labels.settings.autostart.unreadable), findsNothing);
  });

  testWidgets('VPN status is Off while notifications are off', (tester) async {
    await pumpRows(
      tester,
      notifications: false,
      channels: const {NoticeChannel.vpnStatus: ChannelSound.sound},
    );

    expect(find.text(_labels.settings.autostart.off), findsOneWidget);
    expect(find.text(_labels.settings.autostart.on), findsNothing);
  });

  testWidgets('VPN status is Off while the channel is blocked', (tester) async {
    await pumpRows(
      tester,
      channels: const {NoticeChannel.vpnStatus: ChannelSound.off},
    );

    expect(find.text(_labels.settings.autostart.off), findsOneWidget);
    expect(find.text(_labels.settings.autostart.on), findsNothing);
  });

  testWidgets('an exemption the system will not show opens the battery page', (
    tester,
  ) async {
    final consents = await pumpRows(
      tester,
      battery: VpnBatteryState.optimized,
      batteryExemptionAvailable: false,
    );

    await tester.tap(find.text(_labels.settings.autostart.batteryUsage.title));
    await pumpFrames(tester);
    expect(consents.batteryRequests, 0);
    expect(consents.batteryPagesOpened, 1);
  });

  testWidgets('optimized asks, and a failed ask opens the battery page', (
    tester,
  ) async {
    final consents = await pumpRows(
      tester,
      battery: VpnBatteryState.optimized,
      batteryRequestSucceeds: false,
    );

    await tester.tap(find.text(_labels.settings.autostart.batteryUsage.title));
    await pumpFrames(tester);
    expect(consents.batteryRequests, 1);
    expect(consents.batteryPagesOpened, 1);
  });

  testWidgets('Start automatically turns a needed row warning', (tester) async {
    await pumpRows(
      tester,
      start: true,
      notifications: false,
      battery: VpnBatteryState.optimized,
      channels: const {NoticeChannel.vpnStatus: ChannelSound.off},
      xiaomi: XiaomiAutostart.off,
    );
    final warning =
        tester.element(find.byType(SystemStateRows)).tokens.colors.warningFg;

    for (final label in [
      _labels.notification.channel,
      _labels.settings.autostart.batteryUsage.title,
      _labels.settings.autostart.xiaomiAutostart,
    ]) {
      expect(row(tester, label).descriptionColor, warning);
      expect(row(tester, label).trail, GlitchRowTrail.external);
    }
  });

  testWidgets('a granted row stays muted and still opens its page', (
    tester,
  ) async {
    await pumpRows(tester, start: true, xiaomi: XiaomiAutostart.on);
    final battery = row(tester, _labels.settings.autostart.batteryUsage.title);
    final autostart = row(tester, _labels.settings.autostart.xiaomiAutostart);

    expect(battery.descriptionColor, isNull);
    expect(autostart.descriptionColor, isNull);
    expect(autostart.trail, GlitchRowTrail.external);

    await tester.tap(find.text(_labels.settings.autostart.xiaomiAutostart));
    await pumpFrames(tester);
    expect(opens[0], 1);
  });
}
