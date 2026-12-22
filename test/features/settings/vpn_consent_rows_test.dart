// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/ui/glitch_button.dart';
import 'package:glitch/core/ui/permission_screen.dart';
import 'package:glitch/data/data_providers.dart' hide preferences;
import 'package:glitch/data/vpn/autostart_permissions.dart';
import 'package:glitch/data/vpn/system_consents.dart';
import 'package:glitch/features/settings/presentation/kill_switch_row.dart';
import 'package:glitch/i18n/translations.g.dart';

import '../../support/fake_system_consents.dart';
import '../../support/fake_system_kill_switch.dart';
import '../../support/pump_screen.dart';

final _labels = AppLocale.en.buildSync();

enum _Read { held, missing, unreadable }

/// The row under test with its consent, and what the press on it opened.
class _Row {
  _Row(this.tester, this.consents);

  final WidgetTester tester;
  final FakeSystemConsents consents;
  final killSwitch = FakeSystemKillSwitch(false);

  /// Where set, the next reads of the consent wait for it.
  Completer<void>? readGate;

  Future<void> pump(
    Widget row, {
    required ShellMode mode,
    required _Read read,
  }) async {
    consents.vpnPermissionGranted = read == _Read.held;
    await pumpScreen(
      tester,
      Material(child: row),
      mode: mode,
      settle: false,
      tickersEnabled: true,
      overrides: [
        systemConsentsProvider.overrideWithValue(consents),
        systemKillSwitchProvider.overrideWithValue(killSwitch),
        vpnConsentProvider.overrideWith((ref) async {
          await readGate?.future;
          return read == _Read.unreadable && !consents.vpnPermissionGranted
              ? null
              : consents.vpnPermissionGranted;
        }),
      ],
    );
    await pumpFrames(tester);
  }

  Future<void> press(String label) async {
    await tester.tap(find.text(label));
    await pumpFrames(tester);
  }

  Future<void> answer(String label) async {
    await tester.tap(
      find.descendant(
        of: find.byType(GlitchButton),
        matching: find.text(label),
      ),
    );
    await pumpFrames(tester);
  }
}

void main() {
  setUpAll(loadAppFonts);

  final words = _labels.onboarding.vpnDisclosure;
  final toast = _labels.vpnConsent.alwaysOnElsewhere;

  for (final mode in [ShellMode.mobile, ShellMode.tablet]) {
    group('Kill switch row, ${mode.name},', () {
      final label = _labels.settings.killSwitch.title;

      Future<_Row> pumpRow(
        WidgetTester tester,
        _Read read, {
        VpnConsentAnswer answer = VpnConsentAnswer.granted,
      }) async {
        final row = _Row(tester, FakeSystemConsents(vpnConsentAnswer: answer));
        await row.pump(const KillSwitchRow(), mode: mode, read: read);
        return row;
      }

      testWidgets('consent held opens the system page at once', (tester) async {
        final row = await pumpRow(tester, _Read.held);

        await row.press(label);

        expect(find.byType(PermissionScreen), findsNothing);
        expect(row.consents.vpnConsentsRequested, 0);
        expect(row.killSwitch.settingsOpened, 1);
      });

      testWidgets('consent missing asks first, in the row\'s words', (
        tester,
      ) async {
        final row = await pumpRow(tester, _Read.missing);

        await row.press(label);
        expect(find.text(words.killSwitchLine), findsOneWidget);
        expect(find.text(words.killSwitchNext), findsOneWidget);
        expect(row.consents.vpnConsentsRequested, 0);
        expect(row.killSwitch.settingsOpened, 0);

        await row.answer(_labels.common.kContinue);
        expect(row.consents.vpnConsentsRequested, 1);
        expect(row.killSwitch.settingsOpened, 1);
      });

      testWidgets('a read still out when the row is pressed is waited for', (
        tester,
      ) async {
        final row = await pumpRow(tester, _Read.held);
        final gate = row.readGate = Completer<void>();

        await row.press(label);
        expect(find.byType(PermissionScreen), findsNothing);
        expect(row.killSwitch.settingsOpened, 0);

        gate.complete();
        await pumpFrames(tester);
        expect(find.byType(PermissionScreen), findsNothing);
        expect(row.consents.vpnConsentsRequested, 0);
        expect(row.killSwitch.settingsOpened, 1);
      });

      testWidgets('a grant that arrives while the screen stands opens the page '
          'with nothing asked of Android', (tester) async {
        final row = await pumpRow(tester, _Read.missing);

        await row.press(label);
        row.consents.vpnPermissionGranted = true;
        await row.answer(_labels.common.kContinue);

        expect(row.consents.vpnConsentsRequested, 0);
        expect(row.killSwitch.settingsOpened, 1);
      });

      testWidgets('a refusal opens nothing, and the next press asks', (
        tester,
      ) async {
        final row = await pumpRow(
          tester,
          _Read.missing,
          answer: VpnConsentAnswer.refused,
        );

        await row.press(label);
        await row.answer(_labels.common.kContinue);

        expect(row.consents.vpnConsentsRequested, 1);
        expect(row.killSwitch.settingsOpened, 0);
        expect(find.text(toast), findsNothing);
        await row.press(label);
        expect(find.byType(PermissionScreen), findsOneWidget);
      });

      testWidgets('Not now asks Android nothing', (tester) async {
        final row = await pumpRow(tester, _Read.missing);

        await row.press(label);
        await row.answer(_labels.common.notNow);

        expect(find.byType(PermissionScreen), findsNothing);
        expect(row.consents.vpnConsentsRequested, 0);
        expect(row.killSwitch.settingsOpened, 0);
      });

      testWidgets('closed at once shows the toast and opens no page', (
        tester,
      ) async {
        final row = await pumpRow(
          tester,
          _Read.missing,
          answer: VpnConsentAnswer.closedAtOnce,
        );

        await row.press(label);
        await row.answer(_labels.common.kContinue);

        expect(find.text(toast), findsOneWidget);
        expect(row.killSwitch.settingsOpened, 0);
        await row.press(_labels.vpnConsent.vpnSettings);
        expect(row.killSwitch.settingsOpened, 1);
      });

      testWidgets('an unreadable consent asks', (tester) async {
        final row = await pumpRow(tester, _Read.unreadable);

        await row.press(label);

        expect(find.byType(PermissionScreen), findsOneWidget);
        expect(row.killSwitch.settingsOpened, 0);
      });
    });
  }
}
