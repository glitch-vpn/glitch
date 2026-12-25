// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/data/data_providers.dart' hide preferences;
import 'package:glitch/data/db/app_database.dart';
import 'package:glitch/data/db/tables.dart';
import 'package:glitch/data/geo/geo_defaults.dart';
import 'package:glitch/data/sources/rule_content.dart';
import 'package:glitch/data/vpn/installed_apps_source.dart';
import 'package:glitch/data/vpn/routing_plan.dart';
import 'package:glitch/data/vpn/routing_rules_service.dart';
import 'package:glitch/features/settings/application/held_routing_change.dart';
import 'package:glitch/features/settings/application/standard_routing.dart';
import 'package:glitch_vpn_core/vpn_status_channel.dart';

import '../../../support/fake_vpn_service.dart';
import '../../../support/geo_downloads.dart';
import '../../../support/held_routing.dart';
import '../../../support/held_rule_reads.dart';
import '../../../support/results.dart';
import '../../../support/seed_servers.dart';

const _ads = 'category-ads-all';

void main() {
  late HeldRuleReads reads;
  late AppDatabase db;
  late HeldGeoDownloads files;
  late ProviderContainer container;
  late FakeVpnService vpn;
  late SaidNotices notices;
  late int groupId;
  late InstalledAppsSource apps;

  /// The app over [db], with the core reporting a tunnel.
  Future<void> launch() async {
    vpn = FakeVpnService()..emit(VpnStatus.connected);
    container = ProviderContainer(
      overrides: [
        ...files.overrides,
        vpnServiceProvider.overrideWithValue(vpn),
        installedAppsSourceProvider.overrideWithValue(apps),
      ],
    );
    notices = SaidNotices();
    container.read(heldRoutingChangeProvider.notifier).attach(notices);
    await pumpEventQueue();
  }

  setUp(() async {
    reads = HeldRuleReads();
    apps = DeviceWithApps({'com.held'});
    db = reads.database;
    files = HeldGeoDownloads(db);
    groupId = await files.rules.defaultGroupId();
    await typeGeoAddresses(files.rules);
    final watching = files.fetcher.watchRules();
    await launch();
    addTearDown(() async {
      await watching.cancel();
      container.dispose();
      await db.close();
    });
  });

  /// The app is started again over the session it left running.
  Future<void> relaunch() async {
    await container.read(activeConnectionProvider).recorded;
    container.dispose();
    await launch();
    expect(container.read(activeConnectionProvider).routing, isNotNull);
  }

  Future<void> press() async {
    await container.read(heldRoutingChangeProvider.notifier).changed();
    await pumpEventQueue();
  }

  Future<void> write(
    RuleKind kind,
    String value, {
    RuleOutcome outcome = RuleOutcome.reject,
  }) async => valueOf(
    await files.rules.addRule(
      groupId: groupId,
      kind: kind,
      value: value,
      outcome: outcome,
    ),
  );

  Future<void> add(
    RuleKind kind,
    String value, {
    RuleOutcome outcome = RuleOutcome.reject,
  }) async {
    await write(kind, value, outcome: outcome);
    await press();
  }

  Future<void> blockSite() => add(RuleKind.domain, 'example.org');

  Future<void> blockAds() => add(RuleKind.geosite, _ads);

  Future<void> bypassRussia() =>
      add(RuleKind.geoip, 'ru', outcome: RuleOutcome.direct);

  Future<RoutingRule> ruleOf(String value) async =>
      (await files.rules.loadGroups())
          .expand((entry) => entry.rules)
          .singleWhere((rule) => rule.value == value);

  /// Answers with the press of the Undo.
  Future<Future<void> Function()> remove(String value) async {
    final removed = valueOf(
      await files.rules.deleteRule((await ruleOf(value)).id),
    );
    await press();
    return () async {
      valueOf(await files.rules.restoreRules([removed]));
      await press();
    };
  }

  Future<void> switchGroup(int id, {required bool on}) async {
    valueOf(await files.rules.setGroupEnabled(id, on));
    await press();
  }

  Future<void> chooseDns(StandardDns choice) async {
    valueOf(
      await container.read(settingsRepositoryProvider).setStandardDns(choice),
    );
    await press();
  }

  Future<void> land(String url) async {
    files.land(url);
    await pumpEventQueue();
  }

  Future<void> fail(String url) async {
    files.fail(url);
    await pumpEventQueue();
  }

  Future<void> hold(String url, GeoTagKind kind, List<String> tags) async {
    await holdGeoFile(db, url, kind, tags);
    await pumpEventQueue();
  }

  Future<void> start({ServerScope scope = const ProviderServers(1)}) async {
    await startSession(container, scope: scope);
    await pumpEventQueue();
    expect(notices.said, isEmpty, reason: 'a session has just been told');
  }

  /// A provider with one server, and its group with a rule on a category
  /// nothing holds, at an address of its own.
  Future<({int providerId, int groupId, String url})> addProvider(
    String name, {
    RuleOutcome outcome = RuleOutcome.direct,
  }) async {
    final providerId = await db
        .into(db.providers)
        .insert(
          ProvidersCompanion.insert(
            name: name,
            kind: ProviderKind.subscription,
          ),
        );
    final url = 'https://$name.example/dlc.dat';
    valueOf(
      await files.rules.replaceProviderGroup(
        providerId,
        RuleGroupContent(
          geositeUrl: url,
          rules: [
            RuleSpec(kind: RuleKind.geosite, value: 'ru', outcome: outcome),
          ],
        ),
      ),
    );
    await seedServers(db, providerId, [(name, null)]);
    await pumpEventQueue();
    final group = (await files.rules.loadGroups()).singleWhere(
      (entry) => entry.group.providerId == providerId,
    );
    return (providerId: providerId, groupId: group.group.id, url: url);
  }

  test(
    'a newer release of the app\'s own file that lands is not told, whatever '
    'the session reads from it',
    () async {
      valueOf(
        await files.rules.setUserGeoUrls(geoipUrl: null, geositeUrl: null),
      );
      await write(RuleKind.geosite, _ads);
      await hold(builtInGeosite.url, GeoTagKind.site, [_ads]);
      await start();

      await holdGeoFile(db, builtInGeosite.url, GeoTagKind.site, [
        _ads,
      ], sha256: 'newer');
      await press();

      expect(notices.said, isEmpty);
    },
  );

  for (final relaunched in [false, true]) {
    group(relaunched ? 'after a relaunch over the session,' : 'in one run,', () {
      Future<void> begin() async {
        await start();
        if (relaunched) await relaunch();
        expect(notices.said, isEmpty);
      }

      test('a live rule edited and then deleted is told both times', () async {
        await write(RuleKind.domain, 'live.example.org');
        await begin();

        valueOf(
          await files.rules.updateRule(
            (await ruleOf('live.example.org')).id,
            outcome: RuleOutcome.direct,
          ),
        );
        await press();
        await remove('live.example.org');

        expect(notices.said, [applies, applies]);
      });

      test('a rule added and deleted takes the notice away, and Undo brings it '
          'back', () async {
        await begin();

        await blockSite();
        final undo = await remove('example.org');
        await undo();

        expect(notices.said, [applies, dismissed, applies]);
      });

      test('what the session never reads is not told', () async {
        final elsewhere = await addProvider('elsewhere');
        await fail(elsewhere.url);
        valueOf(await files.rules.setGroupEnabled(groupId, false));
        await write(RuleKind.domain, 'off.example.org');
        await begin();

        await switchGroup(elsewhere.groupId, on: false);
        await remove('off.example.org');

        expect(notices.said, isEmpty);
      });

      test('Ads and trackers is told once its file is there', () async {
        await begin();
        await blockAds();
        expect(notices.said, isEmpty);

        await land(typedGeositeUrl);

        expect(notices.said, [appliesLate]);
      });

      test(
        'Ads and trackers whose file fails is left to its row, and the file a '
        'Refresh brings is told',
        () async {
          await begin();
          await blockAds();
          await fail(typedGeositeUrl);
          expect(notices.said, isEmpty);

          final refreshed = files.fetcher.refreshAwaited({typedGeositeUrl});
          await pumpEventQueue();
          await land(typedGeositeUrl);
          await refreshed;

          expect(notices.said, [appliesLate]);
        },
      );

      test('Ads and trackers switched off while its file is coming is never '
          'told', () async {
        await begin();
        await blockAds();

        await remove(_ads);
        await land(typedGeositeUrl);

        expect(notices.said, isEmpty);
      });
    });
  }

  group('the notice goes when the session runs what is set again:', () {
    test('a live group off, on and off', () async {
      await write(RuleKind.domain, 'live.example.org');
      await start();

      await switchGroup(groupId, on: false);
      await switchGroup(groupId, on: true);
      await switchGroup(groupId, on: false);

      expect(notices.said, [applies, dismissed, applies]);
    });

    test('live Ads and trackers off, on and off, with a download ending '
        'between', () async {
      final other = await addProvider('remote');
      await hold(typedGeositeUrl, GeoTagKind.site, [_ads]);
      await write(RuleKind.geosite, _ads);
      await pumpEventQueue();
      await start();

      await remove(_ads);
      await blockAds();
      await fail(other.url);
      await remove(_ads);

      expect(notices.said, [applies, dismissed, applies]);
    });

    test('live Ads and trackers off, on while its file is fetched anew, and '
        'off', () async {
      await hold(typedGeositeUrl, GeoTagKind.site, [_ads]);
      await write(RuleKind.geosite, _ads);
      await pumpEventQueue();
      await start();

      await remove(_ads);
      // The category is cut out of the file once no rule reads it.
      await db.delete(db.geoTags).go();
      await blockAds();
      expect(files.asked, [typedGeositeUrl]);
      expect(notices.said, [applies]);
      await land(typedGeositeUrl);
      expect(notices.said, [applies, dismissed]);
      await remove(_ads);

      expect(notices.said, [applies, dismissed, applies]);
    });

    test('DNS set back by hand', () async {
      await start();

      await chooseDns(StandardDns.quad9);
      await chooseDns(StandardDns.automatic);

      expect(notices.said, [applies, dismissed]);
    });

    test('a rule deleted and typed again', () async {
      await write(RuleKind.domain, 'live.example.org');
      await write(RuleKind.domain, 'other.example.org');
      await start();

      await remove('live.example.org');
      await add(RuleKind.domain, 'Live.example.org');

      expect(notices.said, [applies, dismissed]);
    });
  });

  group('a press', () {
    test('is told while the change before it still waits', () async {
      await write(RuleKind.domain, 'live.example.org');
      await start();

      await chooseDns(StandardDns.quad9);
      final undo = await remove('live.example.org');
      await undo();

      expect(notices.said, [applies, applies, applies]);
    });

    test('that only changes the list a site stands in is told', () async {
      await write(RuleKind.domain, 'Example.org', outcome: RuleOutcome.direct);
      await start();

      valueOf(
        await StandardRoutingEditor(files.rules, appKind: RuleKind.app).add(
          kind: StandardEntryKind.site,
          value: 'example.org',
          outcome: RuleOutcome.reject,
        ),
      );
      await press();

      expect((await ruleOf('Example.org')).outcome, RuleOutcome.reject);
      expect(notices.said, [applies]);
    });

    test('that turns Advanced on is told where a provider brings its own '
        'DNS', () async {
      final here = await addProvider('here');
      await fail(here.url);
      valueOf(
        await files.rules.replaceProviderGroup(
          here.providerId,
          const RuleGroupContent(rules: [], dnsServers: '["9.9.9.9"]'),
        ),
      );
      await start(scope: ProviderServers(here.providerId));
      final settings = container.read(settingsRepositoryProvider);

      valueOf(await settings.setDesktopAdvanced(true));
      await press();
      valueOf(await settings.setDesktopAdvanced(false));
      await press();

      expect(notices.said, [applies, dismissed]);
    });

    test('on the address another group reads its file from is told', () async {
      final link = valueOf(
        await files.rules.createEmptyGroup('Work', defaultGroupTitle: 'Mine'),
      );
      await hold(typedGeositeUrl, GeoTagKind.site, ['ru']);
      await hold('https://mine.example/dlc.dat', GeoTagKind.site, ['ru']);
      valueOf(
        await files.rules.addRule(
          groupId: link,
          kind: RuleKind.geosite,
          value: 'ru',
          outcome: RuleOutcome.direct,
        ),
      );
      await pumpEventQueue();
      await start();

      valueOf(
        await files.rules.setUserGeoUrls(
          geoipUrl: null,
          geositeUrl: 'https://mine.example/dlc.dat',
        ),
      );
      await press();

      expect(notices.said, [applies]);
    });

    test('is told though a file of another provider\'s servers is '
        'coming', () async {
      final elsewhere = await addProvider('elsewhere');
      expect(files.asked, [elsewhere.url]);
      await start(scope: ProviderServers(elsewhere.providerId + 1));

      await blockSite();

      expect(notices.said, [applies]);
    });

    test('overtaken by a second before the first was read is answered once, '
        'for the last state', () async {
      await write(RuleKind.geoip, 'ru', outcome: RuleOutcome.direct);
      await pumpEventQueue();
      await start();

      reads.hold();
      await write(RuleKind.domain, 'one.example.org');
      final first = press();
      await pumpEventQueue();
      expect(reads.held, 1);
      final written =
          await (db.select(
            db.rules,
          )..where((rule) => rule.value.equals('one.example.org'))).getSingle();
      valueOf(await files.rules.deleteRule(written.id));
      final second = press();
      files.fail(typedGeoipUrl);
      await pumpEventQueue();
      reads.release();
      await Future.wait([first, second]);
      await pumpEventQueue();

      expect(notices.said, isEmpty);
    });
  });

  group('beside a file that is coming', () {
    test('a change waits, and one notice speaks for both', () async {
      await start();
      await blockAds();
      await chooseDns(StandardDns.quad9);
      expect(notices.said, isEmpty);

      await land(typedGeositeUrl);

      expect(notices.said, [appliesLate]);
    });

    test('a change told before it is not told again when a blocking rule\'s '
        'file fails', () async {
      await start();
      await chooseDns(StandardDns.quad9);
      await blockAds();
      expect(notices.said, [applies]);

      await fail(typedGeositeUrl);

      expect(notices.said, [applies]);
    });

    for (final (list, outcome) in [
      ('bypass', RuleOutcome.direct),
      ('block', RuleOutcome.reject),
      ('VPN', RuleOutcome.proxy),
    ]) {
      test('a change is told once the file of a rule of the $list list '
          'fails', () async {
        await start();
        await add(RuleKind.geoip, 'ru', outcome: outcome);
        await chooseDns(StandardDns.quad9);
        expect(notices.said, isEmpty);

        await fail(typedGeoipUrl);

        expect(notices.said, [appliesLate]);
      });
    }

    test('a change is told at once when the rule that waits is '
        'off', () async {
      await start();
      await blockAds();
      await blockSite();

      await remove(_ads);

      expect(notices.said, [applies]);
    });

    test('a country waits for both of its files', () async {
      await start();
      await write(RuleKind.geoip, 'ru', outcome: RuleOutcome.direct);
      await add(RuleKind.geosite, 'ru', outcome: RuleOutcome.direct);

      await land(typedGeoipUrl);
      expect(notices.said, isEmpty);
      await land(typedGeositeUrl);

      expect(notices.said, [appliesLate]);
    });

    test('one that failed for the bypass list does not hold back the one that '
        'came for the block list', () async {
      await start();
      await bypassRussia();
      await blockAds();

      await fail(typedGeoipUrl);
      expect(notices.said, isEmpty);
      await land(typedGeositeUrl);

      expect(notices.said, [appliesLate]);
    });

    test('a list without the category leaves the row to explain', () async {
      await start();
      await blockAds();

      await holdGeoFile(db, typedGeositeUrl, GeoTagKind.site, ['other']);
      await fail(typedGeositeUrl);

      expect(notices.said, isEmpty);
    });

    test('a waiting rule deleted and brought back is told once', () async {
      await start();
      await blockAds();
      final undo = await remove(_ads);
      await undo();

      await land(typedGeositeUrl);
      if (files.asked.length > 1) await land(typedGeositeUrl);

      expect(notices.said, [appliesLate]);
    });
  });

  for (final (list, outcome) in [
    ('bypass', RuleOutcome.direct),
    ('block', RuleOutcome.reject),
  ]) {
    test('a live site of the $list list made a category whose file fails is '
        'told', () async {
      await write(RuleKind.domain, 'live.example.org', outcome: outcome);
      await start();

      valueOf(
        await files.rules.updateRule(
          (await ruleOf('live.example.org')).id,
          kind: RuleKind.geosite,
          value: 'ru',
        ),
      );
      await press();
      expect(notices.said, isEmpty);
      await fail(typedGeositeUrl);

      expect(notices.said, [appliesLate]);
    });
  }

  group('an app rule', () {
    Future<void> bypass(String app) =>
        add(RuleKind.app, app, outcome: RuleOutcome.direct);

    test('is told only for an app the device has', () async {
      await startSession(container);

      await bypass('com.missing');
      expect(notices.said, isEmpty);

      await bypass('com.held');
      expect(notices.said, [applies]);
    });

    test('is not told where the platform takes none', () async {
      container.dispose();
      apps = InstalledAppsSource(platform: RoutingPlatform.desktop);
      await launch();
      await startSession(container);

      await bypass('com.held');
      expect(notices.said, isEmpty);
    });
  });

  test('a file that fails does not repeat a notice closed before, and the next '
      'change is told', () async {
    await start();

    await chooseDns(StandardDns.quad9);
    await bypassRussia();
    await fail(typedGeoipUrl);
    expect(notices.said, [applies]);
    await blockSite();

    expect(notices.said, [applies, applies]);
  });

  test('a rule lacking its file when the session began is told once the file '
      'lands after a press', () async {
    await write(RuleKind.geoip, 'ru', outcome: RuleOutcome.direct);
    await pumpEventQueue();
    await start();

    await press();
    expect(notices.said, isEmpty);
    await land(typedGeoipUrl);

    expect(notices.said, [appliesLate]);
  });

  test(
    'a provider\'s rule lacking its file when the session began is told once '
    'the file lands, with no press',
    () async {
      final here = await addProvider('here');
      await start(scope: ProviderServers(here.providerId));

      await land(here.url);

      expect(notices.said, [appliesLate]);
    },
  );

  test('a bypass rule the session began without is removed unsaid', () async {
    await write(RuleKind.geoip, 'ru', outcome: RuleOutcome.direct);
    await pumpEventQueue();
    await start();

    await remove('ru');
    await land(typedGeoipUrl);

    expect(notices.said, isEmpty);
  });

  group('the session', () {
    test('that ends takes the notice with it, also with nothing of its routing '
        'on record', () async {
      await chooseDns(StandardDns.quad9);
      expect(notices.said, [applies]);

      vpn.emit(VpnStatus.disconnected);
      container.read(activeConnectionProvider).stoppedByUser();
      await pumpEventQueue();

      expect(notices.said, [applies, dismissed]);
    });

    test('with nothing of its routing on record says nothing by '
        'itself', () async {
      await write(RuleKind.geoip, 'ru', outcome: RuleOutcome.direct);
      await pumpEventQueue();

      await land(typedGeoipUrl);

      expect(notices.said, isEmpty);
    });

    for (final switchEnds in ['rolled back', 'unconfirmed']) {
      test('with nothing of its routing on record keeps a change it was told '
          'of through a switch $switchEnds', () async {
        await chooseDns(StandardDns.quad9);
        expect(notices.said, [applies]);
        final active = container.read(activeConnectionProvider);

        await active.started(
          [2],
          routing: await routingNow(container),
          replacing: true,
        );
        await pumpEventQueue();
        expect(notices.said, [applies, dismissed]);
        switchEnds == 'rolled back'
            ? active.replaceRefused()
            : active.switchUnconfirmed('1');
        await pumpEventQueue();

        expect(notices.said, [applies, dismissed, appliesLate]);
      });
    }

    test('that has taken a change is not told of it once a later switch is '
        'left unconfirmed', () async {
      await chooseDns(StandardDns.quad9);
      await startSession(container);
      await pumpEventQueue();
      notices.said.clear();
      final active = container.read(activeConnectionProvider);

      await active.started(
        [2],
        routing: await routingNow(container),
        replacing: true,
      );
      active.switchUnconfirmed('1');
      await pumpEventQueue();

      expect(notices.said, isEmpty);
    });

    test('is told of a press made while the core reconnects, also of a change '
        'it was told before', () async {
      await write(RuleKind.domain, 'live.example.org');
      await start();
      await chooseDns(StandardDns.quad9);
      expect(notices.said, [applies]);

      vpn.emit(VpnStatus.connecting);
      await press();
      expect(notices.said, [applies]);
      vpn.emit(VpnStatus.connected);
      await pumpEventQueue();

      expect(notices.said, [applies, appliesLate]);
    });

    test('takes the notice away for a change set back while the core '
        'reconnects', () async {
      await start();
      await chooseDns(StandardDns.quad9);

      vpn.emit(VpnStatus.connecting);
      await chooseDns(StandardDns.automatic);
      vpn.emit(VpnStatus.connected);
      await pumpEventQueue();

      expect(notices.said, [applies, dismissed]);
    });

    test('goes on when the core rolls a switch back, and is told '
        'again', () async {
      await start();
      await chooseDns(StandardDns.quad9);
      final active = container.read(activeConnectionProvider);

      await active.started(
        [2],
        routing: await routingNow(container),
        replacing: true,
      );
      await pumpEventQueue();
      expect(notices.said, [applies, dismissed]);
      active.replaceRefused();
      await pumpEventQueue();

      expect(notices.said, [applies, dismissed, appliesLate]);
    });

    test('started again takes the change, and the Undo after it is '
        'told', () async {
      await write(RuleKind.domain, 'live.example.org');
      await start();
      final undo = await remove('live.example.org');
      expect(notices.said, [applies]);

      await startSession(container);
      await pumpEventQueue();
      expect(notices.said, [applies, dismissed]);
      await undo();

      expect(notices.said, [applies, dismissed, applies]);
    });

    test('is told only once the core has it up', () async {
      final before = await routingNow(container);
      await blockSite();
      notices.said.clear();
      vpn.emit(VpnStatus.disconnected);
      await pumpEventQueue();
      final active = container.read(activeConnectionProvider);

      await active.started([1], routing: before);
      vpn.emit(VpnStatus.connecting);
      await pumpEventQueue();
      active.settled();
      await pumpEventQueue();
      await chooseDns(StandardDns.quad9);
      notices.said.remove(dismissed);
      expect(notices.said, isEmpty);
      vpn.emit(VpnStatus.connected);
      await pumpEventQueue();

      expect(notices.said, [appliesLate]);
    });
  });
}
