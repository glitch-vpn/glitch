// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/widgets.dart' show Scrollable;
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/ui/glitch_select.dart';
import 'package:glitch/data/data_providers.dart' hide preferences;
import 'package:glitch/data/db/app_database.dart';
import 'package:glitch/data/repositories/settings_repository.dart';
import 'package:glitch/data/vpn/engine_support.dart';
import 'package:glitch/features/settings/presentation/settings_screen.dart';
import 'package:glitch/i18n/translations.g.dart';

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
    EngineMode engineMode = EngineMode.auto,
  }) async {
    final List<Override> overrides = [
      // A drift stream outlives the tree; the section it feeds is not under test.
      subscriptionsProvider.overrideWith((ref) => Stream.value(const {})),
      preferencesProvider.overrideWith(
        (ref) => Stream.value(
          preferences(engineMode: engineMode, desktopAdvanced: advanced),
        ),
      ),
      settingsRepositoryProvider.overrideWithValue(SettingsRepository(db)),
    ];
    await pumpScreen(
      tester,
      const SettingsScreen(),
      mode: mode,
      overrides: overrides,
      // The screen shows its loader until the preferences stream emits, and
      // that stream rebuilds on a ticker: frames are pumped by hand instead.
      settle: false,
      tickersEnabled: true,
    );
    await pumpFrames(tester);
    if (mode == ShellMode.mobile) {
      await tester.tap(find.text(_labels.settings.tab.connection));
      await pumpFrames(tester);
    }
  }

  Future<void> openConnectionSelect(WidgetTester tester) async {
    await tester.tap(find.text(_labels.settings.tab.connection));
    await pumpFrames(tester);
    await tester.tap(find.byType(GlitchSelect<String?>));
    await pumpFrames(tester);
  }

  Future<String?> stored() async =>
      (await db.select(db.appSettings).getSingle()).tlsFingerprint;

  testWidgets('the simple desktop draws no fingerprint row', (tester) async {
    await pumpSettings(tester, ShellMode.desktopSimple, advanced: false);

    expect(find.text(_labels.settings.tlsFingerprint.title), findsNothing);
  });

  testWidgets('the advanced desktop stores what its select picks', (
    tester,
  ) async {
    await pumpSettings(tester, ShellMode.desktopAdvanced);
    await openConnectionSelect(tester);
    await tester.tap(find.text('firefox'));
    await pumpFrames(tester);

    expect(await stored(), 'firefox');
  });

  testWidgets('Auto offers no name only one engine lists', (tester) async {
    await pumpSettings(tester, ShellMode.desktopAdvanced);
    await openConnectionSelect(tester);

    expect(find.text('chrome'), findsOneWidget);
    expect(find.text('chrome120'), findsNothing);
    expect(find.text('unsafe'), findsNothing);
  });

  testWidgets('a pinned mihomo offers its own names', (tester) async {
    await pumpSettings(
      tester,
      ShellMode.desktopAdvanced,
      engineMode: EngineMode.mihomo,
    );
    await openConnectionSelect(tester);

    expect(find.text('chrome120'), findsOneWidget);
  });

  testWidgets('the phone stores the sheet’s pick in Advanced', (tester) async {
    await pumpSettings(tester, ShellMode.mobile);

    await tester.scrollUntilVisible(
      find.text(_labels.settings.tlsFingerprint.title),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await pumpFrames(tester);
    await tester.tap(find.text(_labels.settings.tlsFingerprint.title));
    await pumpFrames(tester);
    await tester.tap(find.text('safari'));
    await pumpFrames(tester);

    expect(await stored(), 'safari');
  });

  testWidgets('the phone in Standard draws no fingerprint row', (tester) async {
    await pumpSettings(tester, ShellMode.mobile, advanced: false);

    expect(find.text(_labels.settings.tlsFingerprint.title), findsNothing);
  });
}
