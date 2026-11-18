// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/app/shell/hotspot_destination.dart';
import 'package:glitch_vpn/core/layout/shell_mode.dart';
import 'package:glitch_vpn/core/ui/glitch_toggle.dart';
import 'package:glitch_vpn/data/data_providers.dart' hide preferences;
import 'package:glitch_vpn/data/repositories/hotspot_repository.dart';
import 'package:glitch_vpn/data/vpn/hotspot_service.dart';
import 'package:glitch_vpn/features/settings/presentation/settings_screen.dart';
import 'package:glitch_vpn/i18n/translations.g.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../support/fake_hotspot_service.dart';
import '../../support/fake_system_kill_switch.dart';
import '../../support/fixtures.dart';
import '../../support/hotspot_host.dart';
import '../../support/pump_screen.dart';

final _labels = AppLocale.en.buildSync();

/// K15's Wi-Fi hotspot switch in Settings › Connection, and the rail item that
/// follows it.
void main() {
  setUpAll(loadAppFonts);

  Future<FakeHotspotService> pumpConnection(
    WidgetTester tester, {
    required ShellMode mode,
    HotspotSnapshot? snapshot,
    HotspotSettings? settings,
    bool supported = true,
  }) async {
    final service = FakeHotspotService(
      isSupportedPlatform: supported,
      snapshot: snapshot ?? hotspotSnapshot(status: HotspotStatus.off),
    );
    final List<Override> overrides = [
      ...hotspotOverrides(
        settings: settings ?? storedHotspotSettings(enabled: false),
      ),
      systemKillSwitchProvider.overrideWithValue(FakeSystemKillSwitch(false)),
      subscriptionsProvider.overrideWith((ref) => Stream.value(const {})),
      preferencesProvider.overrideWith(
        (ref) => Stream.value(
          preferences(desktopAdvanced: mode == ShellMode.desktopAdvanced),
        ),
      ),
    ];
    await pumpScreen(
      tester,
      framed(const SettingsScreen()),
      mode: mode,
      hotspot: service,
      overrides: overrides,
      settle: false,
      tickersEnabled: true,
    );
    await pumpFrames(tester);
    if (supported) {
      await tester.tap(find.text(_labels.settings.tab.connection));
      await pumpFrames(tester);
    }
    return service;
  }

  for (final mode in [ShellMode.desktopSimple, ShellMode.desktopAdvanced]) {
    testWidgets('the switch turns the hotspot on ($mode)', (tester) async {
      final service = await pumpConnection(tester, mode: mode);

      await tester.tap(find.text(_labels.hotspot.title));
      await pumpFrames(tester);

      expect(service.calls, ['setEnabled true']);
    });

    testWidgets(
      'an unavailable hotspot is locked off with its reason ($mode)',
      (tester) async {
        final service = await pumpConnection(
          tester,
          mode: mode,
          snapshot: hotspotSnapshot(
            status: HotspotStatus.off,
            availability: const HotspotAvailability(
              unavailableReason: HotspotUnavailableReason.noAdapter,
            ),
          ),
        );

        await tester.tap(find.text(_labels.hotspot.title));
        await pumpFrames(tester);

        expect(
          find.text(_labels.hotspot.unavailable.noAdapter),
          findsOneWidget,
        );
        expect(service.calls, isEmpty);
        final toggle = tester.widget<GlitchToggle>(
          find.byType(GlitchToggle).first,
        );
        expect(toggle.enabled, isFalse);
        expect(toggle.value, isFalse);
      },
    );
  }

  testWidgets('simple has a Connection tab only where there is a hotspot', (
    tester,
  ) async {
    await pumpConnection(
      tester,
      mode: ShellMode.desktopSimple,
      supported: false,
    );

    expect(find.text(_labels.settings.tab.connection), findsNothing);
  });

  group('the rail item', () {
    Future<bool> shown({
      required bool supported,
      required bool enabled,
      HotspotAvailability? availability,
    }) async {
      final service = FakeHotspotService(
        isSupportedPlatform: supported,
        snapshot: hotspotSnapshot(availability: availability),
      );
      final container = ProviderContainer(
        overrides: [
          hotspotServiceProvider.overrideWith((ref) => service),
          hotspotSettingsProvider.overrideWith(
            (ref) => Stream.value(storedHotspotSettings(enabled: enabled)),
          ),
        ],
      );
      addTearDown(container.dispose);
      container
        ..listen(hotspotSettingsProvider, (_, _) {})
        ..listen(hotspotShownProvider, (_, _) {});
      await container.read(hotspotSettingsProvider.future);
      return container.read(hotspotShownProvider);
    }

    test('stands while the switch is on', () async {
      expect(await shown(supported: true, enabled: true), isTrue);
    });

    test('is not there while it is off', () async {
      expect(await shown(supported: true, enabled: false), isFalse);
    });

    test('is not there off Windows', () async {
      expect(await shown(supported: false, enabled: true), isFalse);
    });

    test('is not there where the system cannot host a hotspot', () async {
      expect(
        await shown(
          supported: true,
          enabled: true,
          availability: const HotspotAvailability(
            unavailableReason: HotspotUnavailableReason.hardware,
          ),
        ),
        isFalse,
      );
    });
  });
}
