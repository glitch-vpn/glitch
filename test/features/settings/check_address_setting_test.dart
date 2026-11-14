// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/layout/shell_mode.dart';
import 'package:glitch_vpn/data/data_providers.dart' hide preferences;
import 'package:glitch_vpn/data/db/app_database.dart';
import 'package:drift/drift.dart' show Value;
import 'package:glitch_vpn/data/net/check_addresses.dart';
import 'package:glitch_vpn/data/repositories/settings_repository.dart';
import 'package:glitch_vpn/features/settings/presentation/settings_screen.dart';
import 'package:glitch_vpn/i18n/translations.g.dart';

import '../../support/fixtures.dart';
import '../../support/pump_screen.dart';

final _labels = AppLocale.en.buildSync();

void main() {
  setUpAll(loadAppFonts);

  late AppDatabase db;

  setUp(() => db = AppDatabase.inMemory());
  tearDown(() => db.close());

  Future<void> pumpSettings(
    WidgetTester tester,
    ShellMode mode, {
    bool advanced = true,
    String? probeAddress,
  }) async {
    final List<Override> overrides = [
      subscriptionsProvider.overrideWith((ref) => Stream.value(const {})),
      preferencesProvider.overrideWith(
        (ref) => Stream.value(
          preferences(desktopAdvanced: advanced, probeAddress: probeAddress),
        ),
      ),
      settingsRepositoryProvider.overrideWithValue(SettingsRepository(db)),
    ];
    await pumpScreen(
      tester,
      const SettingsScreen(),
      mode: mode,
      overrides: overrides,
      settle: false,
      tickersEnabled: true,
    );
    await pumpFrames(tester);
    if (mode == ShellMode.desktopAdvanced) {
      await tester.tap(find.text(_labels.settings.tab.connection));
      await pumpFrames(tester);
    } else if (advanced) {
      await tester.ensureVisible(
        find.text(_labels.settings.checkAddress.title),
      );
      await pumpFrames(tester);
    }
  }

  Future<String?> stored() async =>
      (await db.select(db.appSettings).getSingle()).probeAddress;

  Future<void> typeAndLeave(WidgetTester tester, String text) async {
    await tester.enterText(find.byType(EditableText), text);
    await pumpFrames(tester);
    FocusManager.instance.primaryFocus?.unfocus();
    await pumpFrames(tester);
  }

  Finder dismiss() => find.bySemanticsLabel(_labels.common.delete);

  for (final shell in const [ShellMode.desktopAdvanced, ShellMode.mobile]) {
    group('on $shell', () {
      testWidgets('the default stands as the placeholder, with no ×', (
        tester,
      ) async {
        await pumpSettings(tester, shell);

        expect(find.text(_labels.settings.checkAddress.title), findsOneWidget);
        expect(find.text(defaultProbeAddress), findsOneWidget);
        expect(
          find.text(_labels.settings.checkAddress.description),
          findsOneWidget,
        );
        expect(dismiss(), findsNothing);
      });

      testWidgets('an address of the user’s own has a × that empties it', (
        tester,
      ) async {
        await db
            .update(db.appSettings)
            .write(
              const AppSettingsCompanion(
                probeAddress: Value('https://a.example.com/204'),
              ),
            );
        await pumpSettings(
          tester,
          shell,
          probeAddress: 'https://a.example.com/204',
        );

        expect(find.text('https://a.example.com/204'), findsOneWidget);
        await tester.tap(dismiss());
        await pumpFrames(tester);

        expect(await stored(), isNull);
        expect(find.text(defaultProbeAddress), findsOneWidget);
      });

      testWidgets('a valid address is stored when the field is left', (
        tester,
      ) async {
        await pumpSettings(tester, shell);
        await typeAndLeave(tester, 'https://b.example.com/204');

        expect(await stored(), 'https://b.example.com/204');
      });

      testWidgets('an invalid address shows the message and is not stored', (
        tester,
      ) async {
        await pumpSettings(tester, shell);
        await typeAndLeave(tester, 'htps://b.example.com/204');

        expect(find.text(_labels.url.schemeUnsupported), findsOneWidget);
        expect(
          find.text(_labels.settings.checkAddress.description),
          findsNothing,
        );
        expect(await stored(), isNull);
      });

      testWidgets('clearing the field by hand returns the default', (
        tester,
      ) async {
        await db
            .update(db.appSettings)
            .write(
              const AppSettingsCompanion(
                probeAddress: Value('https://a.example.com/204'),
              ),
            );
        await pumpSettings(
          tester,
          shell,
          probeAddress: 'https://a.example.com/204',
        );
        await typeAndLeave(tester, '');

        expect(await stored(), isNull);
      });
    });
  }

  testWidgets('the simple desktop draws no row', (tester) async {
    await pumpSettings(tester, ShellMode.desktopSimple, advanced: false);

    expect(find.text(_labels.settings.checkAddress.title), findsNothing);
  });
}
