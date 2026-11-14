// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/layout/shell_mode.dart';
import 'package:glitch_vpn/core/ui/glitch_button.dart';
import 'package:glitch_vpn/data/data_providers.dart' hide preferences;
import 'package:glitch_vpn/data/db/app_database.dart';
import 'package:glitch_vpn/data/net/check_addresses.dart';
import 'package:glitch_vpn/data/repositories/settings_repository.dart';
import 'package:glitch_vpn/features/settings/presentation/settings_screen.dart';
import 'package:glitch_vpn/features/settings/presentation/standard_routing_rows.dart';
import 'package:glitch_vpn/i18n/translations.g.dart';

import '../../support/fixtures.dart';
import '../../support/pump_screen.dart';

final _labels = AppLocale.en.buildSync();
final _ping = _labels.settings.pingAddress;

const _own = 'https://a.example.com/204';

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
    if (probeAddress != null) {
      await db
          .update(db.appSettings)
          .write(AppSettingsCompanion(probeAddress: Value(probeAddress)));
    }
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
      // The screen shows its loader until the preferences stream emits, and the
      // panel's route animates, so the pump is by frames.
      settle: false,
      tickersEnabled: true,
    );
    await pumpFrames(tester);
    if (mode == ShellMode.desktopAdvanced) {
      await tester.tap(find.text(_labels.settings.tab.connection));
      await pumpFrames(tester);
    } else if (advanced) {
      await tester.ensureVisible(find.text(_ping.title));
      await pumpFrames(tester);
    }
  }

  Future<String?> stored() async =>
      (await db.select(db.appSettings).getSingle()).probeAddress;

  Future<void> openPanel(WidgetTester tester) async {
    await tester.tap(find.text(_ping.title));
    await pumpFrames(tester);
  }

  Future<void> closePanel(WidgetTester tester) async {
    Navigator.of(tester.element(find.byType(StandardChoiceRow).first)).pop();
    await pumpFrames(tester);
  }

  Finder choice(String label) => find.descendant(
    of: find.byType(StandardChoiceRow),
    matching: find.text(label),
  );

  Finder save() => find.widgetWithText(GlitchButton, _labels.common.save);

  bool canSave(WidgetTester tester) =>
      tester.widget<GlitchButton>(save()).onPressed != null;

  Future<void> typeAddress(WidgetTester tester, String text) async {
    await tester.enterText(find.byType(EditableText), text);
    await pumpFrames(tester);
  }

  Future<void> leaveField(WidgetTester tester) async {
    FocusManager.instance.primaryFocus?.unfocus();
    await pumpFrames(tester);
  }

  for (final shell in const [ShellMode.desktopAdvanced, ShellMode.mobile]) {
    group('on $shell', () {
      testWidgets('the row shows the default address, with its description', (
        tester,
      ) async {
        await pumpSettings(tester, shell);

        expect(find.text(_ping.title), findsOneWidget);
        expect(find.text(defaultProbeAddress), findsOneWidget);
        expect(find.text(_ping.description), findsOneWidget);
      });

      testWidgets('the row shows an address of the user’s own', (tester) async {
        await pumpSettings(tester, shell, probeAddress: _own);

        expect(find.text(_own), findsOneWidget);
        expect(find.text(defaultProbeAddress), findsNothing);
      });

      testWidgets('the panel offers Default and Custom, Default picked', (
        tester,
      ) async {
        await pumpSettings(tester, shell);
        await openPanel(tester);

        expect(find.byType(StandardChoiceRow), findsNWidgets(2));
        expect(choice(_ping.kDefault), findsOneWidget);
        expect(choice(_ping.custom), findsOneWidget);
        // The default address stands at the end of its row, beside the row's own.
        expect(find.text(defaultProbeAddress), findsNWidgets(2));
        expect(find.byType(EditableText), findsNothing);
        expect(canSave(tester), isTrue);
      });

      testWidgets('the panel opens on Custom with the user’s own address', (
        tester,
      ) async {
        await pumpSettings(tester, shell, probeAddress: _own);
        await openPanel(tester);

        expect(find.byType(EditableText), findsOneWidget);
        expect(
          tester
              .widget<EditableText>(find.byType(EditableText))
              .controller
              .text,
          _own,
        );
      });

      testWidgets('Custom holds Save until the address reads', (tester) async {
        await pumpSettings(tester, shell);
        await openPanel(tester);
        await tester.tap(choice(_ping.custom));
        await pumpFrames(tester);

        expect(find.byType(EditableText), findsOneWidget);
        expect(canSave(tester), isFalse);

        await typeAddress(tester, 'htps://b.example.com/204');
        await leaveField(tester);

        expect(find.text(_labels.url.schemeUnsupported), findsOneWidget);
        expect(canSave(tester), isFalse);

        await typeAddress(tester, 'https://b.example.com/204');

        expect(find.text(_labels.url.schemeUnsupported), findsNothing);
        expect(canSave(tester), isTrue);
      });

      testWidgets('a pick applies only on Save', (tester) async {
        await pumpSettings(tester, shell);
        await openPanel(tester);
        await tester.tap(choice(_ping.custom));
        await pumpFrames(tester);
        await typeAddress(tester, ' https://b.example.com/204 ');

        expect(await stored(), isNull);

        await tester.tap(save());
        await pumpFrames(tester);

        expect(await stored(), 'https://b.example.com/204');
        expect(find.byType(StandardChoiceRow), findsNothing);
      });

      testWidgets('Default on Save returns to the default', (tester) async {
        await pumpSettings(tester, shell, probeAddress: _own);
        await openPanel(tester);
        await tester.tap(choice(_ping.kDefault));
        await pumpFrames(tester);

        expect(await stored(), _own);

        await tester.tap(save());
        await pumpFrames(tester);

        expect(await stored(), isNull);
      });

      testWidgets('closing without Save keeps the stored address', (
        tester,
      ) async {
        await pumpSettings(tester, shell, probeAddress: _own);
        await openPanel(tester);
        await tester.tap(choice(_ping.kDefault));
        await pumpFrames(tester);
        await closePanel(tester);

        expect(find.byType(StandardChoiceRow), findsNothing);
        expect(await stored(), _own);
      });
    });
  }

  testWidgets('the simple desktop draws no row', (tester) async {
    await pumpSettings(tester, ShellMode.desktopSimple, advanced: false);

    expect(find.text(_ping.title), findsNothing);
  });

  testWidgets('the phone in Standard draws no row', (tester) async {
    await pumpSettings(tester, ShellMode.mobile, advanced: false);

    expect(find.text(_ping.title), findsNothing);
  });
}
