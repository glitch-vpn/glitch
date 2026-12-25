// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/data/db/app_database.dart' show AppDatabase;
import 'package:glitch/data/db/tables.dart';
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
/// the test lands or fails: the D-pad stays on the row throughout.
void main() {
  setUpAll(loadAppFonts);

  final t = AppLocale.en.buildSync();
  final labels = t.settings.routing;
  final downloading = find.text(labels.geo.downloading);

  late ReconnectsAsked asks;

  setUp(() => asks = ReconnectsAsked());

  /// The D-pad on Ads and trackers, over a running session that took what the
  /// store holds: with [adsHeld] the rule, and a file that lists [heldCategory].
  Future<HeldGeoDownloads> openRouting(
    WidgetTester tester, {
    bool adsHeld = false,
    String heldCategory = adsGeositeTag,
    AppDatabase? db,
  }) async {
    final files = HeldGeoDownloads(db ?? inMemoryStore());
    await typeGeoAddresses(files.rules);
    if (adsHeld) {
      await holdGeoFile(files.db, typedGeositeUrl, GeoTagKind.site, [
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
      asks: asks,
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
    asks.count = 0;
    return files;
  }

  Future<HeldGeoDownloads> turnAdsOn(WidgetTester tester) async {
    final files = await openRouting(tester);
    await pressKeys(tester, [_select]);
    await pumpFrames(tester);
    return files;
  }

  testWidgets('live Ads and trackers off takes hold and leaves the D-pad on '
      'the row', (tester) async {
    await openRouting(tester, adsHeld: true);

    await pressKeys(tester, [_select]);
    await pumpFrames(tester);

    expect(asks.count, 1);
    expect(focusedSpot(), labels.adsPreset);
  });

  testWidgets('a file with no such list is said on the row', (tester) async {
    await openRouting(tester, adsHeld: true, heldCategory: 'google');

    expect(find.text(labels.entryLeftOut.geoMissing), findsOneWidget);
  });

  testWidgets('a DNS server takes hold also when its level closes before the '
      'store answers', (tester) async {
    final writes = HeldWrites();
    addTearDown(writes.database.close);
    await openRouting(tester, db: writes.database);

    writes.hold();
    await pressKeys(tester, [_down, _down, _select, _down, _down, _select]);
    await pressKeys(tester, [LogicalKeyboardKey.arrowLeft]);
    await pumpFrames(tester);
    expect(asks.count, 0);
    writes.release();
    await pumpFrames(tester, frames: 8);

    expect(asks.count, 1);
  });

  for (final (name, steps) in [
    ('a choice in place', [LogicalKeyboardKey.arrowUp, _select]),
    ('Split tunneling', [_down, _select]),
  ]) {
    testWidgets('$name that is open holds a change from elsewhere until it '
        'closes', (tester) async {
      final files = await openRouting(tester);
      await pressKeys(tester, steps);
      await files.rules.addRule(
        groupId: await files.rules.defaultGroupId(),
        kind: RuleKind.domain,
        value: 'example.org',
        outcome: RuleOutcome.reject,
      );
      await pumpFrames(tester);
      expect(asks.count, 0);

      await pressBack(tester);
      await pumpFrames(tester);

      expect(asks.count, 1);
    });
  }

  testWidgets('a choice left open holds a change for a while only', (
    tester,
  ) async {
    final files = await openRouting(tester);
    await pressKeys(tester, [LogicalKeyboardKey.arrowUp, _select]);
    await files.rules.addRule(
      groupId: await files.rules.defaultGroupId(),
      kind: RuleKind.domain,
      value: 'example.org',
      outcome: RuleOutcome.reject,
    );
    await tester.pump(const Duration(seconds: 23));
    await pumpFrames(tester);
    expect(asks.count, 0);

    await tester.pump(const Duration(seconds: 3));
    await pumpFrames(tester);
    expect(asks.count, 1);
  });

  testWidgets('the D-pad stays on the row while the file comes and once it is '
      'there', (tester) async {
    final files = await turnAdsOn(tester);
    expect(downloading, findsOneWidget);
    expect(focusedSpot(), labels.adsPreset);
    expect(asks.count, 0);

    files.land(typedGeositeUrl);
    await pumpFrames(tester);

    expect(downloading, findsNothing);
    expect(asks.count, 1);
    expect(focusedSpot(), labels.adsPreset);
  });

  testWidgets(
    'a failed file leaves the D-pad on the row and off and on retries it',
    (tester) async {
      final files = await turnAdsOn(tester);

      files.fail(typedGeositeUrl);
      await pumpFrames(tester);
      expect(find.text(t.geo.refresh.unreachable), findsOneWidget);
      expect(focusedSpot(), labels.adsPreset);
      await pumpFrames(tester, frames: 30);
      expect(find.text(t.geo.refresh.unreachable), findsOneWidget);
      expect(asks.count, 0);
      expect(focusedSpot(), labels.adsPreset);

      await pressKeys(tester, [_select]);
      await pumpFrames(tester);
      expect(find.text(t.geo.refresh.unreachable), findsNothing);
      await pressKeys(tester, [_select]);
      await pumpFrames(tester);

      expect(files.asked, [typedGeositeUrl, typedGeositeUrl]);
      expect(downloading, findsOneWidget);
      expect(focusedSpot(), labels.adsPreset);
    },
  );
}
