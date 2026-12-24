// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/ui/glitch_button.dart';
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
  final notice = find.text(labels.appliesOnNextConnection);

  late AppDatabase db;
  late HeldGeoDownloads files;
  late FakeVpnService vpn;

  setUp(() {
    db = inMemoryStore();
    files = HeldGeoDownloads(db);
    vpn = FakeVpnService()..emit(VpnStatus.connected);
  });

  /// Standard Routing over a running session that took what the store holds.
  Future<void> pumpBody(WidgetTester tester, {int providerId = 1}) async {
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
                          final report = RoutingWriteReporter(context, ref);
                          final groupId = await files.rules.defaultGroupId();
                          report.all([
                            for (final kind in [
                              RuleKind.geosite,
                              RuleKind.geoip,
                            ])
                              await files.rules.addRule(
                                groupId: groupId,
                                kind: kind,
                                value: 'ru',
                                outcome: RuleOutcome.direct,
                              ),
                          ]);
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
        vpnServiceProvider.overrideWithValue(vpn),
        preferencesProvider.overrideWith((ref) => Stream.value(preferences())),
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
    expect(notice, findsNothing);
  }

  Future<void> pressAds(WidgetTester tester) async {
    await tester.tap(find.text(labels.adsPreset));
    await pumpFrames(tester);
  }

  testWidgets('Ads and trackers says its file is coming, and the notice stands '
      'once it is there', (tester) async {
    await pumpBody(tester);

    await pressAds(tester);
    expect(downloading, findsOneWidget);
    expect(refresh, findsNothing);
    expect(notice, findsNothing);

    files.land(typedGeositeUrl);
    await pumpFrames(tester);

    expect(downloading, findsNothing);
    expect(notice, findsOneWidget);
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
      expect(find.text(labels.reconnect), findsNothing);
      expect(notice, findsNothing);

      await tester.tap(refresh);
      await pumpFrames(tester);
      expect(files.asked, [typedGeositeUrl, typedGeositeUrl]);
      expect(unreachable, findsNothing);
      expect(downloading, findsOneWidget);

      files.land(typedGeositeUrl);
      await pumpFrames(tester);
      expect(notice, findsOneWidget);
    },
  );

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
    expect(notice, findsOneWidget);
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
      'no notice follows', (tester) async {
    await pumpBody(tester);
    await pressAds(tester);

    await pressAds(tester);
    expect(downloading, findsNothing);
    files.land(typedGeositeUrl);
    await pumpFrames(tester);

    expect(notice, findsNothing);
  });

  testWidgets('the notice comes over another screen', (tester) async {
    await pumpBody(tester);
    await pressAds(tester);
    unawaited(
      Navigator.of(tester.element(find.byType(StandardRoutingBody))).push(
        PageRouteBuilder<void>(
          pageBuilder: (_, _, _) => const Material(child: Text('elsewhere')),
        ),
      ),
    );
    await pumpFrames(tester, frames: 30);

    files.land(typedGeositeUrl);
    await pumpFrames(tester);

    expect(find.text('elsewhere'), findsOneWidget);
    expect(notice, findsOneWidget);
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

    expect(find.text(labels.entryLeftOut.geoMissing), findsOneWidget);
    expect(refresh, findsNothing);

    await pressAds(tester);
    expect(find.text(labels.entryLeftOut.geoMissing), findsNothing);
  });

  group(
    'a press on what the session runs is told, and taking it back takes the '
    'notice away:',
    () {
      Future<void> tap(WidgetTester tester, Finder target) async {
        await tester.ensureVisible(target);
        await pumpFrames(tester);
        await tester.tap(target);
        await pumpFrames(tester);
      }

      testWidgets('Ads and trackers', (tester) async {
        await holdGeoFile(db, typedGeositeUrl, GeoTagKind.site, [
          adsGeositeTag,
        ]);
        await files.rules.addRule(
          groupId: await files.rules.defaultGroupId(),
          kind: RuleKind.geosite,
          value: adsGeositeTag,
          outcome: RuleOutcome.reject,
        );
        await pumpBody(tester);

        await pressAds(tester);
        expect(notice, findsOneWidget);
        await pressAds(tester);
        expect(notice, findsNothing);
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
        expect(notice, findsOneWidget);
        // The removal's own toast stands behind the notice.
        await tester.tap(
          find
              .byWidgetPredicate(
                (widget) => widget is GlitchButton && widget.dismisses,
              )
              .last,
        );
        await pumpFrames(tester);
        await tap(tester, find.text(t.common.undo));
        expect(find.text('example.org'), findsOneWidget);
        expect(notice, findsNothing);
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
        expect(notice, findsOneWidget);
        await tap(tester, toggle);
        expect(notice, findsNothing);
      });

      testWidgets('the DNS server', (tester) async {
        await pumpBody(tester);

        await tap(tester, find.text('Quad9'));
        expect(notice, findsOneWidget);
        await tap(tester, find.text(labels.dnsServer.automatic));
        expect(notice, findsNothing);
      });
    },
  );

  testWidgets('an imported profile is told', (tester) async {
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
    await tester.tap(find.text(t.addConfig.submit));
    await pumpFrames(tester, frames: 12);

    expect((await files.rules.loadGroups()).last.group.name, 'Office');
    expect(notice, findsOneWidget);
  });

  testWidgets('a file that comes with no session up brings no '
      'notice', (tester) async {
    await pumpBody(tester);
    await pressAds(tester);
    vpn.emit(VpnStatus.disconnected);

    files.land(typedGeositeUrl);
    await pumpFrames(tester);

    expect(notice, findsNothing);
  });
}
