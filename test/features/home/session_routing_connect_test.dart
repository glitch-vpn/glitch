// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/result.dart';
import 'package:glitch/data/data_providers.dart' hide preferences;
import 'package:glitch/data/db/app_database.dart';
import 'package:glitch/data/db/tables.dart';
import 'package:glitch/data/geo/geo_blob_store.dart';
import 'package:glitch/data/geo/geo_fetch_result.dart';
import 'package:glitch/data/geo/geo_fetcher.dart';
import 'package:glitch/data/geo/geo_pipeline.dart';
import 'package:glitch/data/net/update_routes.dart';
import 'package:glitch/data/repositories/geo_repository.dart';
import 'package:glitch/data/repositories/rule_repository.dart';
import 'package:glitch/data/repositories/server_group.dart';
import 'package:glitch/data/repositories/server_selection.dart';
import 'package:glitch/data/sources/rule_content.dart';
import 'package:glitch/data/vpn/routing_plan.dart';
import 'package:glitch/data/vpn/vpn_service.dart' show TunnelSetupFailed;
import 'package:glitch/features/home/application/home_notifier.dart';
import 'package:glitch/features/settings/application/held_routing_change.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart' show VpnEngine;

import '../../support/fake_vpn_service.dart';
import '../../support/geo_dat_fixtures.dart';
import '../../support/held_routing.dart';
import '../../support/provider_container.dart';
import '../../support/results.dart';
import '../../support/seed_servers.dart';

const _mine = 'https://mine.example/geosite.dat';
const _theirs = 'https://first.example/geosite.dat';

class _NoFetches implements GeoFetcher {
  @override
  Future<GeoFetchResult> fetch(
    GeoSource source, {
    required UpdateOwner owner,
    required GeoTagKind kind,
    required Set<String> wanted,
    void Function(int received, int total)? onProgress,
  }) => throw UnimplementedError();
}

/// Lets a download land right before a build reads one file.
class _LandingGeoRepository extends GeoRepository {
  _LandingGeoRepository(super.db);

  /// The address whose next read of its held file [beforeRead] precedes.
  String? landingUrl;
  Future<void> Function()? beforeRead;

  @override
  Future<({GeoSource source, Set<String> held, Set<String> waiting})?>
  heldVersion(
    String url,
    Set<String> wanted, {
    required GeoTagKind kind,
  }) async {
    if (url == landingUrl) {
      final land = beforeRead;
      beforeRead = null;
      await land?.call();
    }
    return super.heldVersion(url, wanted, kind: kind);
  }
}

/// What a connect through Home records of the routing, against what the notice
/// reads of the store.
void main() {
  late AppDatabase db;
  late FakeVpnService vpn;
  late ProviderContainer container;
  late RuleRepository rules;
  late SaidNotices notices;
  late int groupId;
  late List<SavedServer> servers;
  late int first;
  late _LandingGeoRepository geo;

  /// Records a download of [url] holding the codes [held], whose source lists
  /// [listedOnly] too.
  late Future<void> Function(
    String url,
    List<String> held, {
    List<String> listedOnly,
  })
  download;

  setUp(() async {
    db = AppDatabase.inMemory();
    vpn = FakeVpnService()..reportsSteps = true;
    final cache = await Directory.systemTemp.createTemp('glitch-routing-');
    rules = RuleRepository(db);
    geo = _LandingGeoRepository(db);
    final blobs = GeoBlobStore(() async => cache);
    container = makeContainer(
      db,
      overrides: [
        vpnServiceProvider.overrideWithValue(vpn),
        ruleRepositoryProvider.overrideWithValue(rules),
        installedAppsSourceProvider.overrideWithValue(
          DeviceWithApps({'org.example.mail'}),
        ),
        geoPipelineProvider.overrideWithValue(
          GeoPipeline(
            fetcher: _NoFetches(),
            blobStore: blobs,
            repository: geo,
            rules: rules,
            cacheDirectory: () async => cache,
            supportDirectory: () async => cache,
          ),
        ),
      ],
    );
    addTearDown(() async {
      await container.read(activeConnectionProvider).recorded;
      await pumpEventQueue();
      await db.close();
      await cache.delete(recursive: true);
    });

    groupId = await rules.defaultGroupId();
    servers = [];
    for (final name in ['first', 'second']) {
      final provider = await db
          .into(db.providers)
          .insert(
            ProvidersCompanion.insert(
              name: name,
              kind: ProviderKind.subscription,
            ),
          );
      servers.addAll(
        await seedServers(db, provider, [('$name-a', null), ('$name-b', null)]),
      );
      valueOf(
        await rules.replaceProviderGroup(
          provider,
          RuleGroupContent(
            geositeUrl: 'https://$name.example/geosite.dat',
            dnsServers: '["9.9.9.9"]',
            rules: [
              RuleSpec(
                kind: RuleKind.domain,
                value: '$name.example',
                outcome: RuleOutcome.proxy,
              ),
              const RuleSpec(
                kind: RuleKind.geosite,
                value: 'RU',
                outcome: RuleOutcome.direct,
              ),
              const RuleSpec(
                kind: RuleKind.geosite,
                value: 'nowhere',
                outcome: RuleOutcome.direct,
              ),
            ],
          ),
        ),
      );
    }
    first = servers.first.providerId;
    await (db.update(db.servers)..where(
      (server) => server.id.isIn([servers[0].id, servers[2].id]),
    )).write(const ServersCompanion(favourite: Value(true)));

    valueOf(
      await rules.setUserGeoUrls(
        geoipUrl: 'https://mine.example/geoip.dat',
        geositeUrl: _mine,
      ),
    );
    for (final (kind, value, outcome) in [
      (RuleKind.domain, 'Example.org', RuleOutcome.direct),
      (RuleKind.app, 'org.example.mail', RuleOutcome.direct),
      (RuleKind.app, 'org.example.missing', RuleOutcome.direct),
      (RuleKind.geosite, 'category-ads-all', RuleOutcome.reject),
      // Its file was never fetched, so the session goes without it.
      (RuleKind.geoip, 'ru', RuleOutcome.direct),
    ]) {
      valueOf(
        await rules.addRule(
          groupId: groupId,
          kind: kind,
          value: value,
          outcome: outcome,
        ),
      );
    }
    valueOf(await rules.setGroupDnsHosts(groupId, '{"b.example":["1.1.1.1"]}'));

    download = (url, held, {listedOnly = const []}) async {
      final bytes = datOf([for (final tag in held) record(tag, entries: 1)]);
      final digest = sha256.convert(bytes).toString();
      final file = await blobs.fileFor(digest);
      await file.create(recursive: true);
      await file.writeAsBytes(bytes);
      final source = valueOf(await geo.ensureSource(url));
      valueOf(
        await geo.recordFetch(
          source.id,
          sha256: digest,
          bytes: bytes.length,
          at: DateTime.utc(2026, 12, 23),
          tags: [
            for (final (tags, isHeld) in [(held, true), (listedOnly, false)])
              for (final tag in tags)
                GeoTagSpec(
                  kind: GeoTagKind.site,
                  tag: tag,
                  entries: 1,
                  bytes: bytes.length,
                  held: isHeld,
                ),
          ],
        ),
      );
    };
    await download(_mine, ['CATEGORY-ADS-ALL']);
    await download(_theirs, ['RU']);

    notices = SaidNotices();
    container.read(heldRoutingChangeProvider.notifier).attach(notices);
  });

  HomeController home() => container.read(homeControllerProvider.notifier);

  Future<void> choose(ServerSelection selection) async => valueOf(
    await container.read(settingsRepositoryProvider).setSelection(selection),
  );

  for (final advanced in [false, true]) {
    for (final (name, selection) in [
      ('a server', () => SelectedServer(servers.first.id)),
      ('a provider\'s Auto', () => SelectedBalancer.ofProvider(first)),
      ('Favourites', () => const SelectedBalancer(GroupKey.favourites)),
      ('All providers', () => const SelectedAllProviders()),
    ]) {
      test('a session on $name in ${advanced ? 'Advanced' : 'Standard'} has '
          'nothing to be told of', () async {
        valueOf(
          await container
              .read(settingsRepositoryProvider)
              .setDesktopAdvanced(advanced),
        );
        valueOf(
          await container
              .read(settingsRepositoryProvider)
              .setStandardDns(StandardDns.provider),
        );
        await choose(selection());

        expect(
          await home().connectWithoutDisclosure(),
          isA<Ok<void, Object>>(),
        );
        await pumpEventQueue();

        final active = container.read(activeConnectionProvider);
        expect(active.confirmed, isTrue);
        expect(vpn.geoAssetsDir, isNotEmpty);
        final routing = active.routing!;
        expect(
          (await routingNow(container, scope: routing.scope)).digest,
          routing.digest,
        );
        expect(notices.said, isEmpty);

        await container.read(heldRoutingChangeProvider.notifier).changed();
        expect(notices.said, isEmpty);
      });
    }
  }

  test('a DNS server of one\'s own is the session\'s with My rules off, and a '
      'change of it is told', () async {
    final settings = container.read(settingsRepositoryProvider);
    valueOf(await settings.setStandardDns(StandardDns.custom));
    valueOf(await rules.setGroupDnsServers(groupId, '["1.0.0.1"]'));
    valueOf(await rules.setGroupEnabled(groupId, false));
    await choose(SelectedServer(servers.first.id));

    valueOf(await home().connectWithoutDisclosure());
    await pumpEventQueue();

    final plan = planRouting(
      groups: vpn.groups,
      scope: vpn.scope!,
      depth: RoutingDepth.standard,
      preferences: vpn.preferences!,
      engine: VpnEngine.xray,
    );
    expect(plan.dns.servers, ['1.0.0.1']);
    expect([for (final group in plan.groups) group.group.providerId], [first]);
    expect(notices.said, isEmpty);

    valueOf(await rules.setGroupDnsServers(groupId, '["1.0.0.2"]'));
    await container.read(heldRoutingChangeProvider.notifier).changed();
    await pumpEventQueue();
    expect(notices.said, [applies]);
  });

  test('a rule written while the core is still starting is told once the core '
      'has the session up', () async {
    await choose(SelectedServer(servers.first.id));
    final gate = vpn.connectGate = Completer<void>();

    final connecting = home().connectWithoutDisclosure();
    while (container.read(activeConnectionProvider).routing == null) {
      await pumpEventQueue();
    }
    valueOf(
      await rules.addRule(
        groupId: groupId,
        kind: RuleKind.domain,
        value: 'late.example.org',
        outcome: RuleOutcome.reject,
      ),
    );
    await container.read(heldRoutingChangeProvider.notifier).changed();
    await pumpEventQueue();
    expect(notices.said, isEmpty);

    gate.complete();
    expect(await connecting, isA<Ok<void, Object>>());
    await pumpEventQueue();

    expect(notices.said, [appliesLate]);
  });

  test('a start the core refuses is told of nothing', () async {
    await choose(SelectedServer(servers.first.id));
    final gate = vpn.connectGate = Completer<void>();
    vpn.failure = const TunnelSetupFailed();

    final connecting = home().connectWithoutDisclosure();
    while (container.read(activeConnectionProvider).routing == null) {
      await pumpEventQueue();
    }
    valueOf(
      await container
          .read(settingsRepositoryProvider)
          .setStandardDns(StandardDns.quad9),
    );
    await container.read(heldRoutingChangeProvider.notifier).changed();
    gate.complete();
    expect(await connecting, isA<Err<void, Object>>());
    await pumpEventQueue();

    expect(notices.said, isEmpty);
  });

  group('a provider\'s rule to a named server without its category', () {
    const theirs = 'https://second.example/geosite.dat';

    setUp(() async {
      valueOf(
        await rules.replaceProviderGroup(
          servers.last.providerId,
          const RuleGroupContent(
            geositeUrl: theirs,
            rules: [
              RuleSpec(
                kind: RuleKind.geosite,
                value: 'netflix',
                outcome: RuleOutcome.route,
                routeNames: ['second-b'],
              ),
            ],
          ),
        ),
      );
      await choose(SelectedServer(servers[2].id));
    });

    List<String> sentValues() => [
      for (final group in vpn.groups)
        if (group.group.providerId == servers.last.providerId)
          for (final rule in group.rules) rule.value,
    ];

    Future<void> connectWithoutTheRule() async {
      expect(await home().connectWithoutDisclosure(), isA<Ok<void, Object>>());
      await pumpEventQueue();
      expect(sentValues(), isEmpty);
    }

    Future<void> routingChanged() async {
      await container.read(heldRoutingChangeProvider.notifier).changed();
      await pumpEventQueue();
    }

    Future<void> reconnectWithTheRule() async {
      expect(await home().reconnect(), isA<Ok<void, Object>>());
      await pumpEventQueue();
      final group = vpn.groups.singleWhere(
        (group) => group.group.providerId == servers.last.providerId,
      );
      expect(group.rules.single.value, endsWith('netflix'));
      expect(group.targets[group.rules.single.id]?.name, 'second-b');
    }

    test('is told once the file lands, and a Reconnect takes it up', () async {
      await connectWithoutTheRule();
      await routingChanged();
      expect(notices.said, isEmpty);

      final downloads = container.read(geoPipelineProvider).downloads;
      downloads.expect([theirs]);
      await download(theirs, ['NETFLIX']);
      downloads.release(theirs);
      await pumpEventQueue();

      expect(notices.said, [appliesLate]);
      await reconnectWithTheRule();
    });

    test('is told of nothing when the file lands without it', () async {
      await connectWithoutTheRule();

      await download(theirs, ['OTHER']);
      await routingChanged();

      expect(notices.said, isEmpty);
      expect(await home().reconnect(), isA<Ok<void, Object>>());
      await pumpEventQueue();
      expect(sentValues(), isEmpty);
    });

    test('never drops the user\'s own rule of the same file in silence when a '
        'download lands between the reads of it', () async {
      valueOf(
        await rules.replaceProviderGroup(
          servers.last.providerId,
          const RuleGroupContent(
            geositeUrl: _mine,
            rules: [
              RuleSpec(
                kind: RuleKind.geosite,
                value: 'netflix',
                outcome: RuleOutcome.route,
                routeNames: ['second-b'],
              ),
            ],
          ),
        ),
      );
      await download(
        _mine,
        ['OTHER'],
        listedOnly: ['CATEGORY-ADS-ALL', 'NETFLIX'],
      );
      geo.landingUrl = _mine;
      geo.beforeRead =
          () => download(_mine, ['OTHER', 'CATEGORY-ADS-ALL', 'NETFLIX']);

      final connected = await home().connectWithoutDisclosure();
      await pumpEventQueue();

      expect(geo.beforeRead, isNull);
      expect(connected, isA<Ok<void, Object>>());
      expect(
        [
          for (final group in vpn.groups)
            for (final rule in group.rules)
              if (rule.outcome == RuleOutcome.reject) rule.value,
        ],
        [endsWith('category-ads-all')],
      );
      expect(sentValues().single, endsWith('netflix'));
    });
  });
}
