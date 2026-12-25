// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/result.dart';
import 'package:glitch/data/data_providers.dart' hide preferences;
import 'package:glitch/data/db/app_database.dart';
import 'package:glitch/data/db/tables.dart';
import 'package:glitch/data/geo/geo_defaults.dart';
import 'package:glitch/data/sources/rule_content.dart';
import 'package:glitch/data/vpn/installed_apps_source.dart';
import 'package:glitch/data/vpn/routing_plan.dart';
import 'package:glitch/data/vpn/routing_rules_service.dart';
import 'package:glitch/data/vpn/vpn_service.dart'
    show ConnectFailure, SwitchFailed;
import 'package:glitch/features/settings/application/held_routing_change.dart';
import 'package:glitch/features/settings/application/standard_routing.dart';
import 'package:glitch_vpn_core/vpn_status_channel.dart';

import '../../../support/fake_device_network.dart';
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
  late ReconnectsAsked asks;
  late FakeDeviceNetwork network;
  late int groupId;
  late InstalledAppsSource apps;

  /// The servers the session on record was started for.
  late ServerScope scope;

  /// The app over [db], with the core reporting a tunnel.
  Future<void> launch() async {
    vpn = FakeVpnService()..emit(VpnStatus.connected);
    network = FakeDeviceNetwork();
    asks =
        ReconnectsAsked()
          ..answer = () async {
            await startSession(container, scope: scope);
            return const Ok(null);
          };
    container = ProviderContainer(
      overrides: [
        ...files.overrides,
        vpnServiceProvider.overrideWithValue(vpn),
        installedAppsSourceProvider.overrideWithValue(apps),
        deviceNetworkProvider.overrideWithValue(network),
        ...asks.overrides,
      ],
    );
    container.read(heldRoutingChangeProvider.notifier).attach(asks);
    await pumpEventQueue();
  }

  setUp(() async {
    scope = const ProviderServers(1);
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

  Future<void> start({ServerScope on = const ProviderServers(1)}) async {
    scope = on;
    await pumpEventQueue();
    asks.count = 0;
    await startSession(container, scope: on);
    await pumpEventQueue();
    expect(asks.count, 0, reason: 'a session has taken all there is');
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

  test('a newer release of the app\'s own file that lands reconnects nothing, '
      'whatever the session reads from it', () async {
    valueOf(await files.rules.setUserGeoUrls(geoipUrl: null, geositeUrl: null));
    await write(RuleKind.geosite, _ads);
    await hold(builtInGeosite.url, GeoTagKind.site, [_ads]);
    await start();

    await holdGeoFile(db, builtInGeosite.url, GeoTagKind.site, [
      _ads,
    ], sha256: 'newer');
    await press();

    expect(asks.count, 0);
  });

  for (final relaunched in [false, true]) {
    group(relaunched ? 'after a relaunch over the session,' : 'in one run,', () {
      Future<void> begin() async {
        await start();
        if (relaunched) await relaunch();
        expect(asks.count, 0);
      }

      test(
        'a live rule edited and then deleted is taken up both times',
        () async {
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

          expect(asks.count, 2);
        },
      );

      test('a rule added and deleted is taken up both times, and so is '
          'Undo', () async {
        await begin();

        await blockSite();
        final undo = await remove('example.org');
        await undo();

        expect(asks.count, 3);
      });

      test('what the session never reads costs nothing', () async {
        final elsewhere = await addProvider('elsewhere');
        await fail(elsewhere.url);
        valueOf(await files.rules.setGroupEnabled(groupId, false));
        await write(RuleKind.domain, 'off.example.org');
        await begin();

        await switchGroup(elsewhere.groupId, on: false);
        await remove('off.example.org');

        expect(asks.count, 0);
      });

      test('Ads and trackers is taken up once its file is there', () async {
        await begin();
        await blockAds();
        expect(asks.count, 0);

        await land(typedGeositeUrl);

        expect(asks.count, 1);
      });

      test(
        'Ads and trackers whose file fails is left to its row, and the file a '
        'Refresh brings is taken up',
        () async {
          await begin();
          await blockAds();
          await fail(typedGeositeUrl);
          expect(asks.count, 0);

          final refreshed = files.fetcher.refreshAwaited({typedGeositeUrl});
          await pumpEventQueue();
          await land(typedGeositeUrl);
          await refreshed;

          expect(asks.count, 1);
        },
      );

      test('Ads and trackers switched off while its file is coming is never '
          'asked for', () async {
        await begin();
        await blockAds();

        await remove(_ads);
        await land(typedGeositeUrl);

        expect(asks.count, 0);
      });
    });
  }

  group('each change that has taken hold is taken back by another:', () {
    test('a live group off, on and off', () async {
      await write(RuleKind.domain, 'live.example.org');
      await start();

      await switchGroup(groupId, on: false);
      await switchGroup(groupId, on: true);
      await switchGroup(groupId, on: false);

      expect(asks.count, 3);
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

      expect(asks.count, 3);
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
      expect(asks.count, 1);
      await land(typedGeositeUrl);
      expect(asks.count, 2);
      await remove(_ads);

      expect(asks.count, 3);
    });

    test('DNS set back by hand', () async {
      await start();

      await chooseDns(StandardDns.quad9);
      await chooseDns(StandardDns.automatic);

      expect(asks.count, 2);
    });

    test('a rule deleted and typed again', () async {
      await write(RuleKind.domain, 'live.example.org');
      await write(RuleKind.domain, 'other.example.org');
      await start();

      await remove('live.example.org');
      await add(RuleKind.domain, 'Live.example.org');

      expect(asks.count, 2);
    });
  });

  group('a press', () {
    test('is taken up after the change before it', () async {
      await write(RuleKind.domain, 'live.example.org');
      await start();

      await chooseDns(StandardDns.quad9);
      final undo = await remove('live.example.org');
      await undo();

      expect(asks.count, 3);
    });

    test('that only changes the list a site stands in is taken up', () async {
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
      expect(asks.count, 1);
    });

    test('that turns Advanced on is taken up where a provider brings its own '
        'DNS', () async {
      final here = await addProvider('here');
      await fail(here.url);
      valueOf(
        await files.rules.replaceProviderGroup(
          here.providerId,
          const RuleGroupContent(rules: [], dnsServers: '["9.9.9.9"]'),
        ),
      );
      await start(on: ProviderServers(here.providerId));
      final settings = container.read(settingsRepositoryProvider);

      valueOf(await settings.setDesktopAdvanced(true));
      await press();
      valueOf(await settings.setDesktopAdvanced(false));
      await press();

      expect(asks.count, 2);
    });

    test(
      'on the address another group reads its file from is taken up',
      () async {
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

        expect(asks.count, 1);
      },
    );

    test('is taken up though a file of another provider\'s servers is '
        'coming', () async {
      final elsewhere = await addProvider('elsewhere');
      expect(files.asked, [elsewhere.url]);
      await start(on: ProviderServers(elsewhere.providerId + 1));

      await blockSite();

      expect(asks.count, 1);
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

      expect(asks.count, 0);
    });
  });

  group('beside a file that is coming', () {
    test('a change waits, and one reconnect takes both', () async {
      await start();
      await blockAds();
      await chooseDns(StandardDns.quad9);
      expect(asks.count, 0);

      await land(typedGeositeUrl);

      expect(asks.count, 1);
    });

    test(
      'a change taken up before it is not asked for again when a blocking rule\'s '
      'file fails',
      () async {
        await start();
        await chooseDns(StandardDns.quad9);
        await blockAds();
        expect(asks.count, 1);

        await fail(typedGeositeUrl);

        expect(asks.count, 1);
      },
    );

    for (final (list, outcome) in [
      ('bypass', RuleOutcome.direct),
      ('block', RuleOutcome.reject),
      ('VPN', RuleOutcome.proxy),
    ]) {
      test('a change is taken up once the file of a rule of the $list list '
          'fails', () async {
        await start();
        await add(RuleKind.geoip, 'ru', outcome: outcome);
        await chooseDns(StandardDns.quad9);
        expect(asks.count, 0);

        await fail(typedGeoipUrl);

        expect(asks.count, 1);
      });
    }

    test('a change is taken up at once when the rule that waits is '
        'off', () async {
      await start();
      await blockAds();
      await blockSite();

      await remove(_ads);

      expect(asks.count, 1);
    });

    test('a country waits for both of its files', () async {
      await start();
      await write(RuleKind.geoip, 'ru', outcome: RuleOutcome.direct);
      await add(RuleKind.geosite, 'ru', outcome: RuleOutcome.direct);

      await land(typedGeoipUrl);
      expect(asks.count, 0);
      await land(typedGeositeUrl);

      expect(asks.count, 1);
    });

    test('one that failed for the bypass list does not hold back the one that '
        'came for the block list', () async {
      await start();
      await bypassRussia();
      await blockAds();

      await fail(typedGeoipUrl);
      expect(asks.count, 0);
      await land(typedGeositeUrl);

      expect(asks.count, 1);
    });

    test('a list without the category leaves the row to explain', () async {
      await start();
      await blockAds();

      await holdGeoFile(db, typedGeositeUrl, GeoTagKind.site, ['other']);
      await fail(typedGeositeUrl);

      expect(asks.count, 0);
    });

    test('a waiting rule deleted and brought back is asked for once', () async {
      await start();
      await blockAds();
      final undo = await remove(_ads);
      await undo();

      await land(typedGeositeUrl);
      if (files.asked.length > 1) await land(typedGeositeUrl);

      expect(asks.count, 1);
    });
  });

  for (final (list, outcome) in [
    ('bypass', RuleOutcome.direct),
    ('block', RuleOutcome.reject),
  ]) {
    test('a live site of the $list list made a category whose file fails is '
        'taken up', () async {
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
      expect(asks.count, 0);
      await fail(typedGeositeUrl);

      expect(asks.count, 1);
    });
  }

  group('an app rule', () {
    Future<void> bypass(String app) =>
        add(RuleKind.app, app, outcome: RuleOutcome.direct);

    test('is taken up only for an app the device has', () async {
      await startSession(container);

      await bypass('com.missing');
      expect(asks.count, 0);

      await bypass('com.held');
      expect(asks.count, 1);
    });

    test(
      'of a provider\'s list is taken up only for an app the device has',
      () async {
        final here = await addProvider('here');
        await fail(here.url);
        Future<void> listed(List<String> packages) async {
          valueOf(
            await files.rules.replaceProviderGroup(
              here.providerId,
              RuleGroupContent(
                rules: [
                  for (final package in packages)
                    RuleSpec(
                      kind: RuleKind.app,
                      value: package,
                      outcome: RuleOutcome.direct,
                    ),
                ],
              ),
            ),
          );
          await press();
        }

        await listed([]);
        await start(on: ProviderServers(here.providerId));
        await listed(['com.missing']);
        expect(asks.count, 0);

        await listed(['com.missing', 'com.held']);
        expect(asks.count, 1);
      },
    );

    test('is not taken up where the platform takes none', () async {
      container.dispose();
      apps = InstalledAppsSource(platform: RoutingPlatform.desktop);
      await launch();
      await startSession(container);

      await bypass('com.held');
      expect(asks.count, 0);
    });
  });

  test('a file that fails asks for nothing, and the next '
      'change is taken up', () async {
    await start();

    await chooseDns(StandardDns.quad9);
    await bypassRussia();
    await fail(typedGeoipUrl);
    expect(asks.count, 1);
    await blockSite();

    expect(asks.count, 2);
  });

  test(
    'a rule lacking its file when the session began is taken up once the file '
    'lands after a press',
    () async {
      await write(RuleKind.geoip, 'ru', outcome: RuleOutcome.direct);
      await pumpEventQueue();
      await start();

      await press();
      expect(asks.count, 0);
      await land(typedGeoipUrl);

      expect(asks.count, 1);
    },
  );

  test(
    'a provider\'s rule lacking its file when the session began is taken up once '
    'the file lands, with no press',
    () async {
      final here = await addProvider('here');
      await start(on: ProviderServers(here.providerId));

      await land(here.url);

      expect(asks.count, 1);
    },
  );

  test(
    'a bypass rule the session began without is removed at no cost',
    () async {
      await write(RuleKind.geoip, 'ru', outcome: RuleOutcome.direct);
      await pumpEventQueue();
      await start();

      await remove('ru');
      await land(typedGeoipUrl);

      expect(asks.count, 0);
    },
  );

  group('the session', () {
    test('that ends asks for nothing more, also with nothing of its routing '
        'on record', () async {
      await chooseDns(StandardDns.quad9);
      expect(asks.count, 1);

      vpn.emit(VpnStatus.disconnected);
      container.read(activeConnectionProvider).stoppedByUser();
      await pumpEventQueue();

      expect(asks.count, 1);
    });

    test('with nothing of its routing on record takes up a file that '
        'lands', () async {
      await write(RuleKind.geoip, 'ru', outcome: RuleOutcome.direct);
      await pumpEventQueue();

      await land(typedGeoipUrl);

      expect(asks.count, 1);
    });

    test('that has taken a change is not asked for it once a later switch is '
        'left unconfirmed', () async {
      await chooseDns(StandardDns.quad9);
      await startSession(container);
      await pumpEventQueue();
      asks.count = 0;
      final active = container.read(activeConnectionProvider);

      await active.started(
        [2],
        routing: await routingNow(container),
        replacing: true,
      );
      active.switchUnconfirmed('1');
      await pumpEventQueue();

      expect(asks.count, 0);
    });

    test('takes up a change made while the core '
        'reconnects', () async {
      await write(RuleKind.domain, 'live.example.org');
      await start();
      await chooseDns(StandardDns.quad9);
      expect(asks.count, 1);

      vpn.emit(VpnStatus.connecting);
      await remove('live.example.org');
      expect(asks.count, 1);
      vpn.emit(VpnStatus.connected);
      await pumpEventQueue();

      expect(asks.count, 2);
    });

    test('takes up a change set back while the core '
        'reconnects', () async {
      await start();
      await chooseDns(StandardDns.quad9);

      vpn.emit(VpnStatus.connecting);
      await chooseDns(StandardDns.automatic);
      vpn.emit(VpnStatus.connected);
      await pumpEventQueue();

      expect(asks.count, 2);
    });

    test('that the core goes back to asks for '
        'nothing', () async {
      await start();
      await chooseDns(StandardDns.quad9);
      final active = container.read(activeConnectionProvider);

      await active.started(
        [2],
        routing: await routingNow(container),
        replacing: true,
      );
      await pumpEventQueue();
      expect(asks.count, 1);
      active.replaceRefused();
      await pumpEventQueue();

      expect(asks.count, 1);
    });

    test('started again takes the change, and then the '
        'Undo', () async {
      await write(RuleKind.domain, 'live.example.org');
      await start();
      final undo = await remove('live.example.org');
      expect(asks.count, 1);

      await startSession(container);
      await pumpEventQueue();
      expect(asks.count, 1);
      await undo();

      expect(asks.count, 2);
    });

    test('is changed only once the core has it up', () async {
      final before = await routingNow(container);
      await blockSite();
      asks.count = 0;
      vpn.emit(VpnStatus.disconnected);
      await pumpEventQueue();
      final active = container.read(activeConnectionProvider);

      await active.started([1], routing: before);
      vpn.emit(VpnStatus.connecting);
      await pumpEventQueue();
      active.settled();
      await pumpEventQueue();
      await chooseDns(StandardDns.quad9);
      expect(asks.count, 0);
      vpn.emit(VpnStatus.connected);
      await pumpEventQueue();

      expect(asks.count, 1);
    });

    test('takes a change whose try after the network came back something else '
        'put off', () async {
      final takes = asks.answer;
      final answers = [
        () async {
          network.leave();
          return const Err<void, ConnectFailure>(SwitchFailed());
        },
        () async => const Ok<void, ConnectFailure>(null),
        takes,
      ];
      asks.answer = () => answers.removeAt(0)();
      await blockSite();
      expect(asks.count, 1);

      network.arrive();
      await pumpEventQueue();
      expect(asks.count, 2);

      container.read(heldRoutingChangeProvider.notifier).handLifted();
      await pumpEventQueue();
      expect(asks.count, 3);
      expect(asks.failures, isEmpty);
      expect(container.read(heldRoutingChangeProvider), ChangeStanding.inForce);
    });
  });
}
