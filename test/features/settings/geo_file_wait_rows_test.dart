// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/ui/glitch_toggle.dart';
import 'package:glitch/data/data_providers.dart' hide preferences;
import 'package:glitch/data/db/app_database.dart';
import 'package:glitch/data/db/tables.dart';
import 'package:glitch/data/sources/routing_link_import.dart';
import 'package:glitch/data/sources/rule_content.dart';
import 'package:glitch/data/vpn/routing_plan.dart' show ProviderServers;
import 'package:glitch/features/settings/application/routing_notifier.dart';
import 'package:glitch/features/settings/application/standard_routing.dart'
    show adsGeositeTag;
import 'package:glitch/features/settings/presentation/geo_file_wait_line.dart';
import 'package:glitch/features/settings/presentation/routing_changes.dart';
import 'package:glitch/features/settings/presentation/routing_import_panel.dart';
import 'package:glitch/features/settings/presentation/standard_routing_body.dart';
import 'package:glitch/features/settings/presentation/standard_routing_rows.dart';
import 'package:glitch/i18n/translations.g.dart';
import 'package:glitch_vpn_core/vpn_status_channel.dart';

import '../../support/fake_vpn_service.dart';
import '../../support/fixtures.dart';
import '../../support/geo_downloads.dart';
import '../../support/held_routing.dart';
import '../../support/home_harness.dart' show inMemoryStore;
import '../../support/os_link_app.dart' show pumpPastLinkHold;
import '../../support/pump_screen.dart';

/// Standard Routing over a store and downloads the test lands or fails: what a
/// rule says of the file it waits for, and when its change is announced.
void main() {
  setUpAll(loadAppFonts);

  final t = AppLocale.en.buildSync();
  final labels = t.settings.routing;
  final reason = find.text(t.geo.refresh.unreachable);
  final unreachable = find.descendant(
    of: find.byType(StandardRoutingBody),
    matching: reason,
  );
  final downloading = find.text(labels.geo.downloading);
  final refresh = find.byType(GeoFileRefresh);

  late AppDatabase db;
  late HeldGeoDownloads files;
  late FakeVpnService vpn;
  late ReconnectsAsked asks;

  setUp(() {
    db = inMemoryStore();
    files = HeldGeoDownloads(db);
    vpn = FakeVpnService()..emit(VpnStatus.connected);
    asks = ReconnectsAsked();
  });

  /// Standard Routing over a running session that took what the store holds.
  Future<void> pumpBody(
    WidgetTester tester, {
    int providerId = 1,
    UpdateRouteChoice updateRoute = UpdateRouteChoice.directly,
  }) async {
    await typeGeoAddresses(files.rules);
    final watching = files.fetcher.watchRules();
    addTearDown(watching.cancel);
    await pumpScreen(
      tester,
      HeldRoutingListener(
        child: Scaffold(
          body: SingleChildScrollView(
            child: Consumer(
              builder:
                  (context, ref, _) => Column(
                    children: [
                      StandardRoutingBody(onOpenMode: () {}),
                      TextButton(
                        onPressed: () async {
                          final groupId = await files.rules.defaultGroupId();
                          for (final kind in [
                            RuleKind.geosite,
                            RuleKind.geoip,
                          ]) {
                            await files.rules.addRule(
                              groupId: groupId,
                              kind: kind,
                              value: 'ru',
                              outcome: RuleOutcome.direct,
                            );
                          }
                        },
                        child: const Text('add Russia'),
                      ),
                    ],
                  ),
            ),
          ),
        ),
      ),
      overrides: [
        ...files.overrides,
        ...asks.overrides,
        vpnServiceProvider.overrideWithValue(vpn),
        preferencesProvider.overrideWith(
          (ref) => Stream.value(preferences(updateRoute: updateRoute)),
        ),
        offerableKindsProvider.overrideWithValue(const [RuleKind.app]),
      ],
      settle: false,
      tickersEnabled: true,
    );
    await pumpFrames(tester);
    await startSession(
      ProviderScope.containerOf(
        tester.element(find.byType(StandardRoutingBody)),
        listen: false,
      ),
      scope: ProviderServers(providerId),
    );
    await pumpFrames(tester);
    asks.count = 0;
  }

  Future<void> pressAds(WidgetTester tester) async {
    await tester.tap(find.text(labels.adsPreset));
    await pumpFrames(tester);
  }

  testWidgets('Ads and trackers says its file is coming, and takes hold once '
      'it is there', (tester) async {
    await pumpBody(tester);

    await pressAds(tester);
    expect(downloading, findsOneWidget);
    expect(refresh, findsNothing);
    expect(asks.count, 0);

    files.land(typedGeositeUrl);
    await pumpFrames(tester);

    expect(downloading, findsNothing);
    expect(asks.count, 1);
  });

  testWidgets(
    'a file that did not come leaves its reason and Refresh on the row',
    (tester) async {
      await pumpBody(tester);
      await pressAds(tester);

      files.fail(typedGeositeUrl);
      await pumpFrames(tester);
      expect(unreachable, findsOneWidget);
      expect(reason, findsOneWidget);
      expect(asks.count, 0);

      await tester.tap(refresh);
      await pumpFrames(tester);
      expect(files.asked, [typedGeositeUrl, typedGeositeUrl]);
      expect(unreachable, findsNothing);
      expect(downloading, findsOneWidget);

      files.land(typedGeositeUrl);
      await pumpFrames(tester);
      expect(asks.count, 1);
    },
  );

  testWidgets('a file that did not come over the route the person chose names '
      'it', (tester) async {
    await pumpBody(tester, updateRoute: UpdateRouteChoice.proxy);
    await pressAds(tester);

    files.fail(typedGeositeUrl, chosenRoute: UpdateRouteChoice.server);
    await pumpFrames(tester);

    expect(
      find.text('${t.geo.refresh.unreachable} · ${t.settings.updates.server}'),
      findsOneWidget,
    );
  });

  testWidgets('two rules that wait for one file say the same, and one Refresh '
      'fetches it for both', (tester) async {
    await holdGeoFile(db, typedGeoipUrl, GeoTagKind.ip, ['ru']);
    await pumpBody(tester);
    await pressAds(tester);
    await tester.tap(find.text('add Russia'));
    await pumpFrames(tester);
    expect(downloading, findsNWidgets(2));

    files.fail(typedGeositeUrl);
    await pumpFrames(tester);
    if (files.asked.length > 1) files.fail(typedGeositeUrl);
    await pumpFrames(tester);
    expect(unreachable, findsNWidgets(2));
    final asked = files.asked.length;

    await tester.tap(refresh.first);
    await pumpFrames(tester);
    expect(files.asked, hasLength(asked + 1));

    files.land(typedGeositeUrl);
    await pumpFrames(tester);
    // Russia's addresses at the failure, and both lists with the file.
    expect(asks.count, 2);
  });

  testWidgets('a country with no addresses in its file shows the download of '
      'the file for its name, and Refresh when that does not come', (
    tester,
  ) async {
    await holdGeoFile(db, typedGeoipUrl, GeoTagKind.ip, ['other']);
    await pumpBody(tester);
    await tester.tap(find.text('add Russia'));
    await pumpFrames(tester);
    final missing = find.text(labels.entryLeftOut.geoMissing);

    expect(downloading, findsOneWidget);
    expect(missing, findsNothing);

    files.fail(typedGeositeUrl);
    await pumpFrames(tester);
    if (files.asked.length > 1) files.fail(typedGeositeUrl);
    await pumpFrames(tester);
    expect(unreachable, findsOneWidget);
    expect(refresh, findsOneWidget);
    expect(missing, findsNothing);
  });

  testWidgets('a rule turned off while its file is coming loses its line, and '
      'costs no reconnect', (tester) async {
    await pumpBody(tester);
    await pressAds(tester);

    await pressAds(tester);
    expect(downloading, findsNothing);
    files.land(typedGeositeUrl);
    await pumpFrames(tester);

    expect(asks.count, 0);
  });

  testWidgets('Ads and trackers says that the file has no such list, and stays '
      'on', (tester) async {
    await holdGeoFile(db, typedGeositeUrl, GeoTagKind.site, ['google']);
    await files.rules.addRule(
      groupId: await files.rules.defaultGroupId(),
      kind: RuleKind.geosite,
      value: adsGeositeTag,
      outcome: RuleOutcome.reject,
    );
    await pumpBody(tester);

    expect(find.text(labels.invalid.geosite), findsOneWidget);
    expect(refresh, findsNothing);

    await pressAds(tester);
    expect(find.text(labels.invalid.geosite), findsNothing);
  });

  testWidgets('a country that its files do not hold says so', (tester) async {
    await holdGeoFile(db, typedGeoipUrl, GeoTagKind.ip, ['other']);
    await holdGeoFile(db, typedGeositeUrl, GeoTagKind.site, ['other']);
    await pumpBody(tester);
    await tester.tap(find.text('add Russia'));
    await pumpFrames(tester);

    expect(find.text(labels.invalid.geoip), findsOneWidget);
  });

  testWidgets('a provider country missing from its file says so when opened', (
    tester,
  ) async {
    await holdGeoFile(db, typedGeoipUrl, GeoTagKind.ip, ['other']);
    final provider = await db
        .into(db.providers)
        .insert(
          ProvidersCompanion.insert(
            name: 'Example VPN',
            kind: ProviderKind.subscription,
          ),
        );
    await files.rules.replaceProviderGroup(
      provider,
      const RuleGroupContent(
        geoipUrl: typedGeoipUrl,
        rules: [
          RuleSpec(
            kind: RuleKind.geoip,
            value: 'ru',
            outcome: RuleOutcome.reject,
          ),
        ],
      ),
    );
    await pumpBody(tester, providerId: provider);
    final header = find.text('Example VPN');
    await tester.ensureVisible(header);
    await tester.tap(header);
    await pumpFrames(tester);

    expect(find.text('Russia'), findsOneWidget);
    expect(find.text(labels.invalid.geoip), findsOneWidget);
    expect(refresh, findsNothing);
  });

  group('a press on what the session runs, taken back within the rest, costs '
      'nothing:', () {
    setUp(() => asks = ReconnectsAsked(rest: const Duration(seconds: 30)));

    Future<void> tap(WidgetTester tester, Finder target) async {
      await tester.ensureVisible(target);
      await pumpFrames(tester);
      await tester.tap(target);
      await pumpFrames(tester);
    }

    testWidgets('Ads and trackers', (tester) async {
      await holdGeoFile(db, typedGeositeUrl, GeoTagKind.site, [adsGeositeTag]);
      await files.rules.addRule(
        groupId: await files.rules.defaultGroupId(),
        kind: RuleKind.geosite,
        value: adsGeositeTag,
        outcome: RuleOutcome.reject,
      );
      await pumpBody(tester);

      await pressAds(tester);
      await pressAds(tester);
      await tester.pump(asks.rest);
      await pumpFrames(tester);
      expect(asks.count, 0);
    });

    testWidgets('a site removed, with its Undo', (tester) async {
      await files.rules.addRule(
        groupId: await files.rules.defaultGroupId(),
        kind: RuleKind.domain,
        value: 'example.org',
        outcome: RuleOutcome.direct,
      );
      await pumpBody(tester);

      await tap(tester, find.byType(RemoveSlot));
      await tap(tester, find.text(t.common.undo));
      expect(find.text('example.org'), findsOneWidget);
      await tester.pump(asks.rest);
      await pumpFrames(tester);
      expect(asks.count, 0);
    });

    testWidgets('a provider\'s group', (tester) async {
      final provider = await db
          .into(db.providers)
          .insert(
            ProvidersCompanion.insert(
              name: 'Example VPN',
              kind: ProviderKind.subscription,
            ),
          );
      await files.rules.replaceProviderGroup(
        provider,
        const RuleGroupContent(
          rules: [
            RuleSpec(
              kind: RuleKind.domain,
              value: 'its.example',
              outcome: RuleOutcome.direct,
            ),
          ],
        ),
      );
      await pumpBody(tester, providerId: provider);
      final toggle = find.byType(GlitchRowToggle).last;

      await tap(tester, toggle);
      await tap(tester, toggle);
      await tester.pump(asks.rest);
      await pumpFrames(tester);
      expect(asks.count, 0);
    });

    testWidgets('the DNS server', (tester) async {
      await pumpBody(tester);

      await tap(tester, find.text('Quad9'));
      await tap(tester, find.text(labels.dnsServer.automatic));
      await tester.pump(asks.rest);
      await pumpFrames(tester);
      expect(asks.count, 0);
    });
  });

  testWidgets('an imported profile takes hold', (tester) async {
    await pumpBody(tester);
    final body = tester.element(find.byType(StandardRoutingBody));

    unawaited(
      showRoutingImport(
        body,
        body as WidgetRef,
        const RoutingLinkImport(
          profileName: 'Office',
          rules: [
            RuleSpec(
              kind: RuleKind.domain,
              value: 'office.example',
              outcome: RuleOutcome.direct,
            ),
          ],
        ),
      ),
    );
    await pumpFrames(tester, frames: 12);
    await pumpPastLinkHold(tester);
    await tester.tap(find.text(t.addConfig.submit));
    await pumpFrames(tester, frames: 12);

    expect((await files.rules.loadGroups()).last.group.name, 'Office');
    expect(asks.count, 1);
  });

  testWidgets('a file that comes with no session up brings no '
      'notice', (tester) async {
    await pumpBody(tester);
    await pressAds(tester);
    vpn.emit(VpnStatus.disconnected);

    files.land(typedGeositeUrl);
    await pumpFrames(tester);

    expect(asks.count, 0);
  });
}
