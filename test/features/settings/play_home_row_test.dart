// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/ui/glitch_toggle.dart';
import 'package:glitch_vpn/data/data_providers.dart' hide preferences;
import 'package:glitch_vpn/data/db/app_database.dart';
import 'package:glitch_vpn/data/repositories/settings_repository.dart'
    show AppPreferences;
import 'package:glitch_vpn/features/settings/presentation/play_home_row.dart';
import 'package:glitch_vpn/i18n/translations.g.dart';

import '../../support/fixtures.dart';
import '../../support/pump_screen.dart';
import '../../support/stored_toggle_settings.dart';

final _labels = AppLocale.en.buildSync();

void main() {
  setUpAll(loadAppFonts);

  testWidgets('a tap writes the opposite of what is in force', (tester) async {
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
      const Material(child: PlayHomeRow()),
      overrides: [
        settingsRepositoryProvider.overrideWithValue(settings),
        preferencesProvider.overrideWith((ref) => stream.stream),
      ],
      // The preferences stream rebuilds on a ticker; frames are pumped by hand.
      settle: false,
      tickersEnabled: true,
    );
    await pumpFrames(tester);
    expect(find.text(_labels.settings.playHome.title), findsOneWidget);
    expect(
      tester.widget<GlitchRowToggle>(find.byType(GlitchRowToggle)).value,
      isFalse,
    );

    await tester.tap(find.text(_labels.settings.playHome.title));
    await pumpFrames(tester);
    expect(settings.writes, [true]);
    expect(
      tester.widget<GlitchRowToggle>(find.byType(GlitchRowToggle)).value,
      isTrue,
    );

    await tester.tap(find.text(_labels.settings.playHome.title));
    await pumpFrames(tester);
    expect(settings.writes, [true, false]);
  });
}
