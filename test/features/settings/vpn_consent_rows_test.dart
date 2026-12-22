// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/ui/glitch_button.dart';
import 'package:glitch/core/ui/permission_screen.dart';
import 'package:glitch/data/data_providers.dart' hide preferences;
import 'package:glitch/data/vpn/autostart_permissions.dart';
import 'package:glitch/data/vpn/system_consents.dart';
import 'package:glitch/features/settings/presentation/autostart_block.dart';
import 'package:glitch/features/settings/presentation/kill_switch_row.dart';
import 'package:glitch/i18n/translations.g.dart';

import '../../support/fake_system_consents.dart';
import '../../support/fake_system_kill_switch.dart';
import '../../support/fixtures.dart';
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
    List<Override> extra = const [],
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
        ...extra,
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

    group('VPN access row, ${mode.name},', () {
      final vpnAccess = _labels.settings.autostart.vpnAccess;

      Future<_Row> pumpRow(
        WidgetTester tester,
        _Read read, {
        VpnConsentAnswer answer = VpnConsentAnswer.granted,
      }) async {
        final row = _Row(tester, FakeSystemConsents(vpnConsentAnswer: answer));
        await row.pump(
          const AutostartBlock(),
          mode: mode,
          read: read,
          extra: [
            preferencesProvider.overrideWith(
              (ref) => Stream.value(preferences(startWithSystem: true)),
            ),
          ],
        );
        return row;
      }

      testWidgets('consent held is not a press', (tester) async {
        final row = await pumpRow(tester, _Read.held);

        await row.press(vpnAccess.allowed);

        expect(find.byType(PermissionScreen), findsNothing);
        expect(row.consents.vpnConsentsRequested, 0);
      });

      testWidgets('consent missing asks in Connect\'s words', (tester) async {
        final row = await pumpRow(tester, _Read.missing);

        await row.press(vpnAccess.notAllowed);
        expect(find.text(words.line), findsOneWidget);
        expect(find.text(words.next), findsOneWidget);
        expect(row.consents.vpnConsentsRequested, 0);

        await row.answer(_labels.common.kContinue);
        expect(row.consents.vpnConsentsRequested, 1);
        expect(find.text(vpnAccess.allowed), findsOneWidget);
      });

      testWidgets('a grant the row has not read yet asks nothing', (
        tester,
      ) async {
        final row = await pumpRow(tester, _Read.missing);
        row.consents.vpnPermissionGranted = true;

        await row.press(vpnAccess.notAllowed);

        expect(find.byType(PermissionScreen), findsNothing);
        expect(row.consents.vpnConsentsRequested, 0);
        expect(find.text(vpnAccess.allowed), findsOneWidget);
      });

      testWidgets('a grant that arrives while the screen stands asks Android '
          'nothing', (tester) async {
        final row = await pumpRow(tester, _Read.missing);

        await row.press(vpnAccess.notAllowed);
        row.consents.vpnPermissionGranted = true;
        await row.answer(_labels.common.kContinue);

        expect(row.consents.vpnConsentsRequested, 0);
        expect(find.text(vpnAccess.allowed), findsOneWidget);
      });

      for (final (name, answer, button, requested) in [
        ('a refusal', VpnConsentAnswer.refused, _labels.common.kContinue, 1),
        ('Not now', VpnConsentAnswer.granted, _labels.common.notNow, 0),
      ]) {
        testWidgets('$name leaves the row as it was', (tester) async {
          final row = await pumpRow(tester, _Read.missing, answer: answer);

          await row.press(vpnAccess.notAllowed);
          await row.answer(button);

          expect(row.consents.vpnConsentsRequested, requested);
          expect(find.text(vpnAccess.notAllowed), findsOneWidget);
          expect(find.text(toast), findsNothing);
        });
      }

      testWidgets('closed at once shows the toast', (tester) async {
        final row = await pumpRow(
          tester,
          _Read.missing,
          answer: VpnConsentAnswer.closedAtOnce,
        );

        await row.press(vpnAccess.notAllowed);
        await row.answer(_labels.common.kContinue);

        expect(find.text(toast), findsOneWidget);
        expect(find.text(vpnAccess.notAllowed), findsOneWidget);
      });

      testWidgets('an unreadable consent asks', (tester) async {
        final row = await pumpRow(tester, _Read.unreadable);

        await row.press(_labels.settings.autostart.unreadable);

        expect(find.byType(PermissionScreen), findsOneWidget);
      });
    });
  }
}
