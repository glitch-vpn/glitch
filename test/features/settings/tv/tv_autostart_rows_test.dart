// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/result.dart';
import 'package:glitch/core/ui/permission_screen.dart';
import 'package:glitch/data/data_providers.dart' hide preferences;
import 'package:glitch/data/repositories/repository_failure.dart';
import 'package:glitch/data/repositories/settings_repository.dart';
import 'package:glitch/data/vpn/autostart_permissions.dart';
import 'package:glitch/data/vpn/system_consents.dart';
import 'package:glitch/i18n/translations.g.dart';

import '../../../support/fake_system_consents.dart';
import '../../../support/fixtures.dart';
import '../../../support/home_harness.dart';
import '../../../support/pump_screen.dart';
import '../../../support/tv_harness.dart';
import '../../../support/tv_settings_harness.dart';

final _labels = AppLocale.en.buildSync();

const _down = LogicalKeyboardKey.arrowDown;
const _up = LogicalKeyboardKey.arrowUp;
const _right = LogicalKeyboardKey.arrowRight;
const _select = LogicalKeyboardKey.select;

Future<AppPreferences> _stored(WidgetTester tester) async {
  final container = ProviderScope.containerOf(
    tester.element(find.byType(Navigator).first),
  );
  return (await tester.runAsync(() async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    return container.read(settingsRepositoryProvider).read();
  }))!;
}

void main() {
  setUpAll(loadAppFonts);

  testWidgets('both off, the D-pad stands on Start automatically', (
    tester,
  ) async {
    await pumpTvSettings(tester);
    await pressKeys(tester, [_down, _right, _down]);

    expect(focusedSpot(), _labels.settings.autostart.title);
    expect(find.text(_labels.settings.connectOnLaunch), findsOneWidget);
    expect(find.text(_labels.settings.autostart.vpnAccess.title), findsNothing);
  });

  testWidgets('OK on each switch stores the opposite', (tester) async {
    await pumpTvSettings(tester);
    await pressKeys(tester, [_down, _right, _select]);
    expect((await _stored(tester)).connectOnLaunch, isTrue);

    await pressKeys(tester, [_down, _select]);
    expect((await _stored(tester)).startWithSystem, isTrue);
  });

  testWidgets('a missing VPN row is a stop and OK asks for consent', (
    tester,
  ) async {
    final consents = FakeSystemConsents();
    await pumpTvSettings(
      tester,
      startWithSystem: true,
      connectOnLaunch: true,
      extraOverrides: [
        vpnConsentProvider.overrideWith(
          (ref) async => consents.vpnPermissionGranted,
        ),
        systemConsentsProvider.overrideWithValue(consents),
      ],
    );
    await pumpFrames(tester);
    await pressKeys(tester, [_down, _right, _down, _down]);

    expect(focusedSpot(), _labels.settings.autostart.vpnAccess.title);
    final paddings = tester.widgetList<Padding>(
      find.ancestor(
        of: find.text(_labels.settings.autostart.vpnAccess.title),
        matching: find.byType(Padding),
      ),
    );
    expect(
      paddings.map((padding) => padding.padding),
      contains(const EdgeInsets.only(left: 35)),
    );

    await pressKeys(tester, [_select]);
    await pumpFrames(tester);
    expect(find.byType(PermissionScreen), findsOneWidget);
    expect(find.text(_labels.navigation.settings), findsOneWidget);
    expect(find.text(_labels.navigation.home), findsNothing);
    expect(consents.vpnConsentsRequested, 0);

    // Continue has the focus.
    await pressKeys(tester, [_select]);
    await pumpFrames(tester);
    expect(consents.vpnConsentsRequested, 1);
    expect(
      find.text(_labels.settings.autostart.vpnAccess.allowed),
      findsOneWidget,
    );
    expect(focusedSpot(), _labels.settings.autostart.title);
    await pressKeys(tester, [_down]);
    expect(focusedSpot(), _labels.settings.tlsFingerprint.title);
  });

  for (final (name, answer, key, requested) in [
    ('refused', VpnConsentAnswer.refused, <LogicalKeyboardKey>[], 1),
    ('Not now', VpnConsentAnswer.granted, [_right], 0),
    (
      'closed at once',
      VpnConsentAnswer.closedAtOnce,
      <LogicalKeyboardKey>[],
      1,
    ),
  ]) {
    testWidgets('a consent $name leaves the row as it was', (tester) async {
      final consents = FakeSystemConsents(vpnConsentAnswer: answer);
      await pumpTvSettings(
        tester,
        startWithSystem: true,
        extraOverrides: [
          vpnConsentProvider.overrideWith((ref) async => false),
          systemConsentsProvider.overrideWithValue(consents),
        ],
      );
      await pumpFrames(tester);
      await pressKeys(tester, [_down, _right, _down, _down, _select]);
      await pumpFrames(tester);
      await pressKeys(tester, [...key, _select]);
      await pumpFrames(tester);

      expect(find.byType(PermissionScreen), findsNothing);
      expect(consents.vpnConsentsRequested, requested);
      // The television shows no toast, having no VPN settings to open.
      expect(find.text(_labels.vpnConsent.alwaysOnElsewhere), findsNothing);
      expect(
        find.text(_labels.settings.autostart.vpnAccess.notAllowed),
        findsOneWidget,
      );
    });
  }

  testWidgets('a granted VPN row is drawn and skipped', (tester) async {
    await pumpTvSettings(
      tester,
      startWithSystem: true,
      extraOverrides: [vpnConsentProvider.overrideWith((ref) async => true)],
    );
    await pumpFrames(tester);
    await pressKeys(tester, [_down, _right, _down, _down]);

    expect(
      find.text(_labels.settings.autostart.vpnAccess.allowed),
      findsOneWidget,
    );
    expect(focusedSpot(), _labels.settings.tlsFingerprint.title);
  });

  testWidgets('a VPN row mounted by the switch is the next stop down', (
    tester,
  ) async {
    final updates = StreamController<AppPreferences>();
    addTearDown(updates.close);
    final db = inMemoryStore();
    final store = _LivePreferences(db, updates);
    updates.add(preferences());
    await pumpTvSettings(
      tester,
      db: db,
      preferencesStream: updates.stream,
      extraOverrides: [
        settingsRepositoryProvider.overrideWithValue(store),
        vpnConsentProvider.overrideWith((ref) async => false),
      ],
    );
    await pumpFrames(tester);
    await pressKeys(tester, [_down, _right, _down, _select]);
    expect(store.startWithSystem, isTrue);
    await pumpFrames(tester);

    expect(focusedSpot(), _labels.settings.autostart.title);
    expect(
      find.text(_labels.settings.autostart.vpnAccess.title),
      findsOneWidget,
    );
    await pressKeys(tester, [_down]);
    expect(focusedSpot(), _labels.settings.autostart.vpnAccess.title);
    await pressKeys(tester, [_down]);
    expect(focusedSpot(), _labels.settings.tlsFingerprint.title);
    await pressKeys(tester, [_up]);
    expect(focusedSpot(), _labels.settings.autostart.vpnAccess.title);
  });

  testWidgets('granting VPN access moves the D-pad to Start automatically', (
    tester,
  ) async {
    final consent = NotifierProvider<_VpnGrant, int>(_VpnGrant.new);
    await pumpTvSettings(
      tester,
      startWithSystem: true,
      extraOverrides: [
        vpnConsentProvider.overrideWith(
          (ref) async => ref.watch(consent) == 0 ? false : true,
        ),
      ],
    );
    await pumpFrames(tester);
    await pressKeys(tester, [_down, _right, _down, _down]);
    expect(focusedSpot(), _labels.settings.autostart.vpnAccess.title);

    final container = ProviderScope.containerOf(
      tester.element(find.byType(Navigator).first),
    );
    container.read(consent.notifier).grant();
    await pumpFrames(tester);

    expect(focusedSpot(), _labels.settings.autostart.title);
    expect(
      find.text(_labels.settings.autostart.vpnAccess.allowed),
      findsOneWidget,
    );
  });

  testWidgets('a failed VPN read stays a stop', (tester) async {
    await pumpTvSettings(
      tester,
      startWithSystem: true,
      extraOverrides: [
        vpnConsentProvider.overrideWith(
          (ref) => Future<bool?>.error(StateError('unread')),
        ),
      ],
    );
    await pumpFrames(tester);
    await pressKeys(tester, [_down, _right, _down, _down]);

    expect(focusedSpot(), _labels.settings.autostart.vpnAccess.title);
    expect(find.text(_labels.settings.autostart.unreadable), findsOneWidget);
    await pressKeys(tester, [_select]);
    await pumpFrames(tester);
    expect(find.byType(PermissionScreen), findsOneWidget);
  });
}

class _LivePreferences extends SettingsRepository {
  _LivePreferences(super.db, this._out);

  final StreamController<AppPreferences> _out;
  var startWithSystem = false;

  @override
  Future<Result<void, RepositoryFailure>> setStartWithSystem(
    bool enabled,
  ) async {
    startWithSystem = enabled;
    _out.add(preferences(startWithSystem: enabled));
    return const Ok(null);
  }
}

class _VpnGrant extends Notifier<int> {
  @override
  int build() => 0;

  void grant() => state = 1;
}
