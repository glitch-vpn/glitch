// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/app/background_refresh_host.dart';
import 'package:glitch/app/glitch_app.dart';
import 'package:glitch/app/hotspot_lifecycle.dart';
import 'package:glitch/app/quick_actions.dart';
import 'package:glitch/app/reduce_motion.dart';
import 'package:glitch/app/refresh_lifecycle.dart';
import 'package:glitch/data/data_providers.dart' hide preferences;
import 'package:glitch/data/exit_country_learning.dart';
import 'package:glitch/data/pending_removal_sweeper.dart';
import 'package:glitch/data/repositories/settings_repository.dart';
import 'package:glitch/i18n/translations.g.dart';

import '../support/fake_vpn_service.dart';
import '../support/fixtures.dart';
import '../support/home_harness.dart';
import '../support/pump_screen.dart';

void main() {
  setUpAll(loadAppFonts);

  for (final (moment, readFirst) in [('before', true), ('after', false)]) {
    testWidgets('opens in the chosen language with the settings read $moment '
        'there is a tree', (tester) async {
      final stored = StreamController<AppPreferences>();
      addTearDown(() => unawaited(stored.close()));
      final container = ProviderContainer(
        overrides: [
          appVersionProvider.overrideWithValue('0.0.0-test'),
          reduceMotionProvider.overrideWithValue(true),
          ...homeOverrides(
            vpn: FakeVpnService(),
            preferencesStream: stored.stream,
          ),
          refreshLifecycleProvider.overrideWith((_) {}),
          refreshAndPushHostProvider.overrideWith((_) {}),
          pendingRemovalSweeperProvider.overrideWith((_) {}),
          vpnStoredRecordsProvider.overrideWith((_) {}),
          geoSourceSweeperProvider.overrideWith((_) {}),
          exitCountryLearningProvider.overrideWith((_) {}),
          hotspotLifecycleProvider.overrideWith((_) {}),
          quickActionsProvider.overrideWith((_) {}),
        ],
      );
      addTearDown(container.dispose);
      Future<void> read() async {
        container.listen(preferencesProvider, (_, _) {});
        stored.add(preferences(localeCode: 'en', firstRunDone: true));
        await tester.pump();
        expect(container.read(preferencesProvider).hasValue, isTrue);
      }

      // The device's language, as the app starts in it.
      await tester.runAsync(() => LocaleSettings.setLocale(AppLocale.ru));
      addTearDown(() => LocaleSettings.setLocale(AppLocale.en));

      if (readFirst) await read();
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: TranslationProvider(child: const GlitchApp()),
        ),
      );
      if (!readFirst) await read();
      await tester.pump();

      final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
      expect(app.locale, const Locale('en'));
    });
  }
}
