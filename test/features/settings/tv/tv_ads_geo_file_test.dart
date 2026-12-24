// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:glitch/data/data_providers.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/data/db/app_database.dart' show AppDatabase;
import 'package:glitch/data/db/tables.dart';
import 'package:glitch/data/geo/geo_defaults.dart';
import 'package:glitch/features/settings/application/standard_routing.dart';
import 'package:glitch/features/settings/presentation/routing_changes.dart';
import 'package:glitch/i18n/translations.g.dart';

import '../../../support/geo_downloads.dart';
import '../../../support/held_routing.dart';
import '../../../support/held_writes.dart';
import '../../../support/home_harness.dart' show inMemoryStore;
import '../../../support/pump_screen.dart';
import '../../../support/tv_harness.dart';
import '../../../support/tv_settings_harness.dart';

const _down = LogicalKeyboardKey.arrowDown;
const _right = LogicalKeyboardKey.arrowRight;
const _select = LogicalKeyboardKey.select;

/// K35's Ads and trackers while its geo file comes, over a store and a download
/// the test lands or fails: the D-pad stays on the row until the notice.
void main() {
  setUpAll(loadAppFonts);

  final t = AppLocale.en.buildSync();
  final labels = t.settings.routing;
  final downloading = find.text(labels.geo.downloading);
  final notice = find.text(labels.appliesOnNextConnection);

  /// The D-pad on Ads and trackers, over a running session that took what the
  /// store holds: with [adsHeld] the rule, and a file that lists [heldCategory].
  Future<HeldGeoDownloads> openRouting(
    WidgetTester tester, {
    bool adsHeld = false,
    String heldCategory = adsGeositeTag,
    AppDatabase? db,
  }) async {
    final files = HeldGeoDownloads(db ?? inMemoryStore());
    if (adsHeld) {
      await holdGeoFile(files.db, defaultGeositeUrl, GeoTagKind.site, [
        heldCategory,
      ]);
      await files.rules.addRule(
        groupId: await files.rules.defaultGroupId(),
        kind: RuleKind.geosite,
        value: adsGeositeTag,
        outcome: RuleOutcome.reject,
      );
    }
    final watching = files.fetcher.watchRules();
    addTearDown(watching.cancel);
    await pumpTvSettings(
      tester,
      sessionUp: true,
      db: files.db,
      routingProjection:
          () => files.rules.watchGroups().map(
            (groups) => StandardProjection.read(
              groups: groups,
              mode: CatchAll.proxyAll,
              appKind: RuleKind.app,
            ),
          ),
      geoFileWaits: files.waits,
      extraOverrides: files.dataOverrides,
    );
    await startSession(
      ProviderScope.containerOf(
        tester.element(find.byType(HeldRoutingListener)),
        listen: false,
      ),
    );
    await downTo(tester, 'tv section SettingsSection.routing');
    await pressKeys(tester, [_right, _down]);
    expect(focusedSpot(), labels.adsPreset);
    expect(notice, findsNothing);
    return files;
  }

  Future<HeldGeoDownloads> turnAdsOn(WidgetTester tester) async {
    final files = await openRouting(tester);
    await pressKeys(tester, [_select]);
    await pumpFrames(tester);
    return files;
  }

  testWidgets('live Ads and trackers off is told, and on again is '
      'not', (tester) async {
    await openRouting(tester, adsHeld: true);

    await pressKeys(tester, [_select]);
    await pumpFrames(tester);
    expect(notice, findsOneWidget);
    expect(focusedSpot(), 'toast action');

    await pressBack(tester);
    await pressKeys(tester, [_select]);
    await pumpFrames(tester);
    expect(notice, findsNothing);
    expect(focusedSpot(), labels.adsPreset);
  });

  testWidgets('a file with no such list is said on the row', (tester) async {
    await openRouting(tester, adsHeld: true, heldCategory: 'google');

    expect(find.text(labels.entryLeftOut.geoMissing), findsOneWidget);
  });

  testWidgets('a DNS server is told, and the one the session runs is '
      'not', (tester) async {
    await openRouting(tester);

    await pressKeys(tester, [_down, _down, _select, _down, _down, _select]);
    await pumpFrames(tester, frames: 8);
    expect(notice, findsOneWidget);

    await pressBack(tester);
    await pressKeys(tester, [_select]);
    await downTo(tester, labels.dnsServer.automatic);
    await pressKeys(tester, [_select]);
    await pumpFrames(tester, frames: 8);
    expect(notice, findsNothing);
  });

  testWidgets('a DNS server is told also when its level closes before the '
      'store answers', (tester) async {
    final writes = HeldWrites();
    addTearDown(writes.database.close);
    await openRouting(tester, db: writes.database);

    writes.hold();
    await pressKeys(tester, [_down, _down, _select, _down, _down, _select]);
    await pressKeys(tester, [LogicalKeyboardKey.arrowLeft]);
    await pumpFrames(tester);
    expect(notice, findsNothing);
    writes.release();
    await pumpFrames(tester, frames: 8);

    expect(notice, findsOneWidget);
  });

  testWidgets('the D-pad stays on the row while the file comes, and goes to '
      'Reconnect a second after it is there', (tester) async {
    final files = await turnAdsOn(tester);
    expect(downloading, findsOneWidget);
    expect(focusedSpot(), labels.adsPreset);

    files.land(defaultGeositeUrl);
    await pumpFrames(tester);
    expect(downloading, findsNothing);
    expect(notice, findsNothing);
    expect(focusedSpot(), labels.adsPreset);

    await pumpFrames(tester, frames: 20);
    expect(notice, findsOneWidget);
    expect(focusedSpot(), 'toast action');

    await pressKeys(tester, [_select]);
    expect(focusedSpot(), labels.adsPreset);
  });

  testWidgets('a replacement while the remote rests cancels the notice', (
    tester,
  ) async {
    final files = await turnAdsOn(tester);
    final container = ProviderScope.containerOf(
      tester.element(downloading),
      listen: false,
    );
    files.land(defaultGeositeUrl);
    await pumpFrames(tester);
    expect(downloading, findsNothing);
    await container.read(activeConnectionProvider).started([1]);
    await pumpFrames(tester, frames: 30);
    expect(notice, findsNothing);
    expect(focusedSpot(), labels.adsPreset);
  });

  testWidgets('a new session also ends a visible Reconnect offer', (
    tester,
  ) async {
    final files = await turnAdsOn(tester);
    final container = ProviderScope.containerOf(
      tester.element(downloading),
      listen: false,
    );
    files.land(defaultGeositeUrl);
    await pumpFrames(tester, frames: 30);
    expect(notice, findsOneWidget);
    await container.read(activeConnectionProvider).started([1]);
    await pumpFrames(tester);
    expect(notice, findsNothing);
    expect(focusedSpot(), labels.adsPreset);
  });

  testWidgets(
    'a failed file leaves the D-pad on the row and off and on retries it',
    (tester) async {
      final files = await turnAdsOn(tester);

      files.fail(defaultGeositeUrl);
      await pumpFrames(tester);
      expect(find.text(t.geo.refresh.unreachable), findsOneWidget);
      expect(focusedSpot(), labels.adsPreset);
      await pumpFrames(tester, frames: 30);
      expect(find.text(t.geo.refresh.unreachable), findsOneWidget);
      expect(notice, findsNothing);
      expect(focusedSpot(), labels.adsPreset);

      await pressKeys(tester, [_select]);
      await pumpFrames(tester);
      expect(find.text(t.geo.refresh.unreachable), findsNothing);
      await pressKeys(tester, [_select]);
      await pumpFrames(tester);

      expect(files.asked, [defaultGeositeUrl, defaultGeositeUrl]);
      expect(downloading, findsOneWidget);
      expect(focusedSpot(), labels.adsPreset);
    },
  );

  testWidgets('the notice waits for a choice open in place to '
      'close', (tester) async {
    final files = await turnAdsOn(tester);
    await pressKeys(tester, [LogicalKeyboardKey.arrowUp, _select]);
    await pumpFrames(tester);

    files.land(defaultGeositeUrl);
    await pumpFrames(tester, frames: 40);
    expect(notice, findsNothing);

    await pressBack(tester);
    await pumpFrames(tester, frames: 30);
    expect(notice, findsOneWidget);
  });
}
