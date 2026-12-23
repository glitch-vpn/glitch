// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:drift/drift.dart' show Value;
import 'package:flutter/widgets.dart' show EditableText, Scrollable;
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/data/data_providers.dart' hide preferences;
import 'package:glitch/data/db/app_database.dart';
import 'package:glitch/data/db/tables.dart';
import 'package:glitch/data/repositories/settings_repository.dart';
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
    UpdateRouteChoice updateRoute = UpdateRouteChoice.directly,
  }) async {
    final List<Override> overrides = [
      // A drift stream outlives the tree; the section it feeds is not under test.
      subscriptionsProvider.overrideWith((ref) => Stream.value(const {})),
      preferencesProvider.overrideWith(
        (ref) => Stream.value(
          preferences(desktopAdvanced: advanced, updateRoute: updateRoute),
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

  Future<Settings> stored() => db.select(db.appSettings).getSingle();

  Future<void> openDrawer(WidgetTester tester) async {
    await tester.tap(find.text(_labels.settings.tab.connection));
    await pumpFrames(tester);
    await tester.tap(find.text(_labels.settings.updates.title));
    await pumpFrames(tester);
  }

  testWidgets('the simple desktop and the Standard phone draw no row', (
    tester,
  ) async {
    await pumpSettings(tester, ShellMode.desktopSimple, advanced: false);
    expect(find.text(_labels.settings.updates.title), findsNothing);

    await pumpSettings(tester, ShellMode.mobile, advanced: false);
    expect(find.text(_labels.settings.updates.title), findsNothing);
  });

  testWidgets('the drawer stores a proxy address that reads', (tester) async {
    await pumpSettings(tester, ShellMode.desktopAdvanced);
    await openDrawer(tester);
    await tester.tap(find.text(_labels.settings.updates.proxy));
    await pumpFrames(tester);

    await tester.enterText(
      find.byType(EditableText).last,
      'socks5://me:pw@10.0.0.2:1080',
    );
    await pumpFrames(tester);

    final row = await stored();
    expect(row.updateRoute, UpdateRouteChoice.proxy);
    expect(row.updateProxy, 'socks5://me:pw@10.0.0.2:1080');
  });

  testWidgets('emptying the field clears the stored address', (tester) async {
    await pumpSettings(tester, ShellMode.desktopAdvanced);
    await openDrawer(tester);
    await tester.tap(find.text(_labels.settings.updates.proxy));
    await pumpFrames(tester);
    await tester.enterText(
      find.byType(EditableText).last,
      'socks5://me:pw@10.0.0.2:1080',
    );
    await pumpFrames(tester);
    expect((await stored()).updateProxy, isNotNull);

    await tester.enterText(find.byType(EditableText).last, '');
    await pumpFrames(tester);

    final row = await stored();
    expect(row.updateProxy, isNull);
    expect(row.updateRoute, UpdateRouteChoice.proxy);
  });

  testWidgets('an address that does not read is not stored and is named', (
    tester,
  ) async {
    await pumpSettings(tester, ShellMode.desktopAdvanced);
    await openDrawer(tester);
    await tester.tap(find.text(_labels.settings.updates.proxy));
    await pumpFrames(tester);

    await tester.enterText(
      find.byType(EditableText).last,
      'socks4://10.0.0.2:1080',
    );
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await pumpFrames(tester);

    expect((await stored()).updateRoute, UpdateRouteChoice.directly);
    expect(find.text(_labels.settings.updates.proxyInvalid), findsOneWidget);
  });

  testWidgets('choosing Directly stores it and keeps the address', (
    tester,
  ) async {
    await db
        .update(db.appSettings)
        .write(
          const AppSettingsCompanion(
            updateRoute: Value(UpdateRouteChoice.proxy),
            updateProxy: Value('http://10.0.0.2:8080'),
          ),
        );
    await pumpSettings(
      tester,
      ShellMode.desktopAdvanced,
      updateRoute: UpdateRouteChoice.proxy,
    );
    await openDrawer(tester);

    await tester.tap(find.text(_labels.settings.updates.direct));
    await pumpFrames(tester);

    final row = await stored();
    expect(row.updateRoute, UpdateRouteChoice.directly);
    expect(row.updateProxy, 'http://10.0.0.2:8080');
  });

  for (final advanced in [false, true]) {
    testWidgets(
      'the phone stores the Wi-Fi switch in ${advanced ? 'Advanced' : 'Standard'}',
      (tester) async {
        await pumpSettings(tester, ShellMode.mobile, advanced: advanced);

        await tester.scrollUntilVisible(
          find.text(_labels.settings.backgroundWifiOnly),
          200,
          scrollable: find.byType(Scrollable).first,
        );
        await pumpFrames(tester);
        await tester.tap(find.text(_labels.settings.backgroundWifiOnly));
        await pumpFrames(tester);

        expect((await stored()).backgroundWifiOnly, isTrue);
      },
    );
  }

  testWidgets('the desktop has no Wi-Fi switch', (tester) async {
    await pumpSettings(tester, ShellMode.desktopAdvanced);
    await tester.tap(find.text(_labels.settings.tab.connection));
    await pumpFrames(tester);

    expect(find.text(_labels.settings.backgroundWifiOnly), findsNothing);
  });
}
