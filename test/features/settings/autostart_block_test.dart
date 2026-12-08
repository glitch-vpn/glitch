// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/result.dart';
import 'package:glitch_vpn/core/theme/glitch_tokens.dart';
import 'package:glitch_vpn/core/ui/glitch_settings_group.dart';
import 'package:glitch_vpn/data/data_providers.dart' hide preferences;
import 'package:glitch_vpn/data/db/app_database.dart';
import 'package:glitch_vpn/data/repositories/repository_failure.dart';
import 'package:glitch_vpn/data/repositories/settings_repository.dart';
import 'package:glitch_vpn/data/vpn/autostart_permissions.dart';
import 'package:glitch_vpn/features/settings/application/autostart_row_found.dart';
import 'package:glitch_vpn/features/settings/presentation/autostart_block.dart';
import 'package:glitch_vpn/i18n/translations.g.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart' show VpnBatteryState;

import '../../support/fake_system_consents.dart';
import '../../support/fixtures.dart';
import '../../support/pump_screen.dart';

final _labels = AppLocale.en.buildSync();

class _ToggleStore extends SettingsRepository {
  _ToggleStore(super.db, this._out);

  final StreamController<AppPreferences> _out;
  var startWithSystem = false;
  var connectOnLaunch = false;

  @override
  Future<Result<void, RepositoryFailure>> setStartWithSystem(
    bool enabled,
  ) async {
    startWithSystem = enabled;
    _out.add(
      preferences(startWithSystem: enabled, connectOnLaunch: connectOnLaunch),
    );
    return const Ok(null);
  }

  @override
  Future<Result<void, RepositoryFailure>> setConnectOnLaunch(
    bool enabled,
  ) async {
    connectOnLaunch = enabled;
    _out.add(
      preferences(startWithSystem: startWithSystem, connectOnLaunch: enabled),
    );
    return const Ok(null);
  }
}

/// The found fill held, so a golden and a test can read it without the fade.
class HeldAutostartFound extends AutostartRowFound {
  @override
  AutostartRowHighlight build() =>
      const AutostartRowHighlight(visible: true, animated: false);
}

void main() {
  setUpAll(loadAppFonts);

  Future<_ToggleStore> pumpBlock(
    WidgetTester tester, {
    bool start = false,
    bool launch = false,
    bool? vpn = true,
    VpnBatteryState? battery = VpnBatteryState.unrestricted,
    bool? notifications = true,
    XiaomiAutostart? xiaomi,
    bool holdFound = false,
    FakeSystemConsents? consents,
    Future<bool> Function()? requestBattery,
    Future<void> Function()? openXiaomi,
  }) async {
    final db = AppDatabase.inMemory();
    final stream = StreamController<AppPreferences>();
    final store =
        _ToggleStore(db, stream)
          ..startWithSystem = start
          ..connectOnLaunch = launch;
    addTearDown(() async {
      await stream.close();
      await db.close();
    });
    stream.add(preferences(startWithSystem: start, connectOnLaunch: launch));
    final grants = consents ?? FakeSystemConsents();

    await pumpScreen(
      tester,
      const Material(child: AutostartBlock()),
      settle: false,
      tickersEnabled: true,
      overrides: [
        settingsRepositoryProvider.overrideWithValue(store),
        preferencesProvider.overrideWith((ref) => stream.stream),
        systemConsentsProvider.overrideWithValue(grants),
        vpnConsentProvider.overrideWith((ref) async => vpn),
        batteryStateProvider.overrideWith((ref) async => battery),
        notificationPermissionProvider.overrideWith(
          (ref) async => notifications,
        ),
        xiaomiAutostartProvider.overrideWith((ref) async => xiaomi),
        if (requestBattery != null)
          requestBatteryUnrestrictedProvider.overrideWith(
            (ref) => requestBattery,
          ),
        if (openXiaomi != null)
          openXiaomiAutostartProvider.overrideWith((ref) => openXiaomi),
        if (holdFound)
          autostartRowFoundProvider.overrideWith(HeldAutostartFound.new),
      ],
    );
    await pumpFrames(tester);
    return store;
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

  testWidgets('both switches off draws no permission', (tester) async {
    await pumpBlock(tester);

    expect(find.text(_labels.settings.connectOnLaunch), findsOneWidget);
    expect(find.text(_labels.settings.autostart.title), findsOneWidget);
    expect(find.text(_labels.settings.autostart.description), findsOneWidget);
    expect(row(tester, _labels.settings.connectOnLaunch).description, isNull);
    expect(find.text(_labels.settings.autostart.vpnAccess.title), findsNothing);
    expect(find.text(_labels.settings.autostart.xiaomiAutostart), findsNothing);
  });

  testWidgets('a tap stores the opposite of each switch', (tester) async {
    final store = await pumpBlock(tester);

    await tester.tap(find.text(_labels.settings.connectOnLaunch));
    await pumpFrames(tester);
    expect(store.connectOnLaunch, isTrue);

    await tester.tap(find.text(_labels.settings.autostart.title));
    await pumpFrames(tester);
    expect(store.startWithSystem, isTrue);
    expect(
      find.text(_labels.settings.autostart.vpnAccess.allowed),
      findsOneWidget,
    );
  });

  testWidgets('granted reads are facts and not targets', (tester) async {
    await pumpBlock(tester, start: true, xiaomi: XiaomiAutostart.on);
    final words = _labels.settings.autostart;

    for (final label in [
      words.vpnAccess.allowed,
      words.batteryUsage.unrestricted,
      words.on,
    ]) {
      final drawn = tester.widgetList<GlitchSettingsRow>(
        find.ancestor(
          of: find.text(label),
          matching: find.byType(GlitchSettingsRow),
        ),
      );
      expect(drawn, isNotEmpty);
      for (final granted in drawn) {
        expect(granted.onTap, isNull);
        expect(granted.trail, isNull);
        expect(granted.descriptionColor, isNull);
      }
    }
  });

  testWidgets('a missing or unreadable row opens its grant', (tester) async {
    final consents = FakeSystemConsents();
    var batteryRequests = 0;
    var xiaomiOpens = 0;
    await pumpBlock(
      tester,
      start: true,
      vpn: false,
      battery: VpnBatteryState.optimized,
      notifications: false,
      xiaomi: XiaomiAutostart.unknown,
      consents: consents,
      requestBattery: () async {
        batteryRequests++;
        return true;
      },
      openXiaomi: () async => xiaomiOpens++,
    );
    final words = _labels.settings.autostart;
    final warning =
        tester.element(find.byType(AutostartBlock)).tokens.colors.warningFg;

    for (final label in [
      words.vpnAccess.notAllowed,
      words.batteryUsage.optimized,
      words.off,
      words.unreadable,
    ]) {
      final drawn = row(tester, label);
      expect(drawn.descriptionColor, warning);
      expect(drawn.trail, GlitchRowTrail.external);
      await tester.tap(find.text(label));
      await pumpFrames(tester);
    }

    expect(consents.vpnConsentsRequested, 1);
    expect(batteryRequests, 1);
    expect(consents.settingsOpened, 1);
    expect(xiaomiOpens, 1);
  });

  testWidgets('a stock Android draws no Autostart row', (tester) async {
    await pumpBlock(tester, start: true);

    expect(find.text(_labels.settings.autostart.xiaomiAutostart), findsNothing);
    expect(
      find.text(_labels.settings.autostart.vpnAccess.title),
      findsOneWidget,
    );
  });

  testWidgets('an unreadable permission still opens the grant', (tester) async {
    final consents = FakeSystemConsents();
    await pumpBlock(tester, start: true, vpn: null, consents: consents);

    expect(find.text(_labels.settings.autostart.unreadable), findsOneWidget);
    await tester.tap(find.text(_labels.settings.autostart.unreadable));
    await pumpFrames(tester);
    expect(consents.vpnConsentsRequested, 1);
  });

  testWidgets('the found fill is the accent and a tap clears it', (
    tester,
  ) async {
    final store = await pumpBlock(tester, holdFound: true);
    final colors = tester.element(find.byType(AutostartBlock)).tokens.colors;

    expect(
      row(tester, _labels.settings.autostart.title).fill,
      colors.accentBgBlue,
    );

    await tester.tap(find.text(_labels.settings.autostart.title));
    await pumpFrames(tester);

    expect(store.startWithSystem, isTrue);
    expect(
      ProviderScope.containerOf(
        tester.element(find.byType(AutostartBlock)),
      ).read(autostartRowFoundProvider).visible,
      isFalse,
    );
  });
}
