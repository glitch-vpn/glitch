// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/app/reduce_motion.dart';
import 'package:glitch_vpn/data/data_providers.dart' hide preferences;
import 'package:glitch_vpn/data/db/app_database.dart';
import 'package:glitch_vpn/data/repositories/settings_repository.dart'
    show AppPreferences;
import 'package:glitch_vpn/features/settings/presentation/reduce_motion_row.dart';
import 'package:glitch_vpn/i18n/translations.g.dart';

import '../../support/fixtures.dart';
import '../../support/pump_screen.dart';
import '../../support/stored_toggle_settings.dart';

final _labels = AppLocale.en.buildSync();

void main() {
  setUpAll(loadAppFonts);

  /// Pumps the row over an unset choice; the device's verdict is [weakDevice].
  Future<(StoredToggleSettings, ProviderContainer)> pumpRow(
    WidgetTester tester, {
    required bool weakDevice,
  }) async {
    final db = AppDatabase.inMemory();
    final stream = StreamController<AppPreferences>();
    addTearDown(() async {
      await stream.close();
      await db.close();
    });
    final settings = StoredToggleSettings(db, stream);
    stream.add(preferences());

    await pumpScreen(
      tester,
      const Material(child: ReduceMotionRow()),
      overrides: [
        settingsRepositoryProvider.overrideWithValue(settings),
        preferencesProvider.overrideWith((ref) => stream.stream),
        isWeakDeviceProvider.overrideWith((ref) async => weakDevice),
      ],
      // The look follows the preferences stream the test drives.
      reduceMotion: null,
      // The preferences stream rebuilds on a ticker; frames are pumped by hand.
      settle: false,
      tickersEnabled: true,
    );
    await pumpFrames(tester);
    return (
      settings,
      ProviderScope.containerOf(tester.element(find.byType(ReduceMotionRow))),
    );
  }

  Future<void> tapRow(WidgetTester tester) async {
    await tester.tap(find.text(_labels.settings.reduceMotion.title));
    await pumpFrames(tester);
  }

  testWidgets('each tap stores the opposite of the look in force', (
    tester,
  ) async {
    final (settings, container) = await pumpRow(tester, weakDevice: false);
    expect(container.read(reduceMotionProvider), isFalse);

    await tapRow(tester);
    expect(settings.writes, [true]);
    expect(container.read(reduceMotionProvider), isTrue);

    await tapRow(tester);
    expect(settings.writes, [true, false]);
    expect(container.read(reduceMotionProvider), isFalse);
  });

  testWidgets('on a weak device the first tap turns the look off', (
    tester,
  ) async {
    final (settings, container) = await pumpRow(tester, weakDevice: true);
    expect(container.read(reduceMotionProvider), isTrue);

    await tapRow(tester);

    expect(settings.writes, [false]);
    expect(container.read(reduceMotionProvider), isFalse);
  });
}
