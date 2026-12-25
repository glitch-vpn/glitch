// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/app/app_container.dart';
import 'package:glitch/app/system_start.dart';
import 'package:glitch/core/result.dart';
import 'package:glitch/data/connect_cause.dart';
import 'package:glitch/data/data_providers.dart';
import 'package:glitch/data/db/app_database.dart';
import 'package:glitch/data/db/tables.dart';
import 'package:glitch/data/geo/geo_pipeline.dart';
import 'package:glitch/data/live_session.dart';
import 'package:glitch/data/net/update_routes.dart';
import 'package:glitch/data/repositories/active_connection.dart';
import 'package:glitch/data/repositories/server_group.dart';
import 'package:glitch/data/repositories/server_selection.dart';
import 'package:glitch/data/sources/rule_content.dart';
import 'package:glitch/data/vpn/autostart_permissions.dart';
import 'package:glitch/data/vpn/route_targets.dart';
import 'package:glitch/data/vpn/session_geo.dart' show GeoWarning;
import 'package:glitch/data/vpn/service_resume.dart';
import 'package:glitch/data/vpn/vpn_service.dart';
import 'package:glitch/features/home/application/home_notifier.dart';
import 'package:glitch/features/settings/application/held_routing_change.dart';
import 'package:glitch/features/settings/application/routing_reconnect.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart';
import 'package:glitch_vpn_core/vpn_session_change_channel.dart';
import 'package:glitch_vpn_core/vpn_stats_channel.dart';
import 'package:glitch_vpn_core/vpn_status_channel.dart';

import '../../support/fake_vpn_service.dart';
import '../../support/geo_downloads.dart';
import '../../support/held_routing.dart';
import '../../support/held_rule_reads.dart';
import '../../support/provider_container.dart';
import '../../support/results.dart';
import '../../support/seed_servers.dart';

const _ads = 'category-ads-all';
const _theirs = 'https://first.example/geosite.dat';

// The files a session's rules lacked have come, and the app reconnects by
// itself: from the press to the rules in force, and everything that can cut it
// short.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late HeldRuleReads reads;
  late AppDatabase db;
  late FakeVpnService vpn;
  late SessionGeoFiles files;
  late ProviderContainer container;
  late HomeController home;
  late ReconnectsAsked asks;
  late List<GeoWarning> warnings;
  late List<SavedServer> servers;
  late int provider;

  Future<void> launch() async {
    asks = ReconnectsAsked();
    container = makeContainer(
      db,
      overrides: [
        ...files.dataOverrides,
        vpnServiceProvider.overrideWithValue(vpn),
        geoFilesReconnectProvider.overrideWith(reconnectHomeForGeoFiles),
        ...asks.overrides,
        unattendedConnectProvider.overrideWith(connectHomeUnattended),
      ],
    );
    home = container.read(homeControllerProvider.notifier);
    warnings = [];
    container.listen(sessionGeoWarningProvider, (_, raised) {
      if (raised != null) warnings.add(raised.warning);
    });
    await home.selectionRestored;
    container.read(heldRoutingChangeProvider.notifier).attach(asks);
    await pumpEventQueue();
  }

  Future<void> theirRules(
    List<RuleSpec> rules, {
    String geositeUrl = _theirs,
  }) async => valueOf(
    await files.rules.replaceProviderGroup(
      provider,
      RuleGroupContent(geositeUrl: geositeUrl, rules: rules),
    ),
  );

  RuleSpec site(String value, [RuleOutcome outcome = RuleOutcome.direct]) =>
      RuleSpec(kind: RuleKind.geosite, value: value, outcome: outcome);

  setUp(() async {
    reads = HeldRuleReads();
    db = reads.database;
    addTearDown(db.close);
    vpn =
        FakeVpnService(engines: const {VpnEngine.xray, VpnEngine.mihomo})
          ..reportsSteps = true
          ..marksSessions = true;
    files = SessionGeoFiles(db);
    provider = await db
        .into(db.providers)
        .insert(
          ProvidersCompanion.insert(
            name: 'first',
            kind: ProviderKind.subscription,
          ),
        );
    servers = await seedServers(db, provider, [('a', null), ('b', null)]);
    await typeGeoAddresses(files.rules);
    await theirRules([site('ru')]);
    await launch();
    valueOf(
      await container
          .read(settingsRepositoryProvider)
          .setSelection(SelectedServer(servers.first.id)),
    );
    await home.selectServer(servers.first.id);
    await pumpEventQueue();
  });

  Future<void> star(int serverId) async => valueOf(
    await container
        .read(configRepositoryProvider)
        .toggleServerFavourite(serverId),
  );

  /// Adds a second subscription and answers with its server.
  Future<int> anotherProvider() async {
    final other = await db
        .into(db.providers)
        .insert(
          ProvidersCompanion.insert(
            name: 'second',
            kind: ProviderKind.subscription,
          ),
        );
    return (await seedServers(db, other, [('z', null)])).single.id;
  }

  ActiveConnection active() => container.read(activeConnectionProvider);

  Future<StoredSession> stored() async {
    await active().recorded;
    final session =
        await container.read(settingsRepositoryProvider).readConnectedSession();
    return (
      digest: session?.routing?.digest,
      awaits: session?.routing?.awaited != null,
      mark: session?.mark,
    );
  }

  Iterable<String> sentRules() =>
      vpn.groups.expand((group) => group.rules).map((rule) => rule.value);

  Future<void> connect() async {
    expect(await home.connect(), isA<Ok<void, ConnectFailure>>());
    await pumpEventQueue();
    expect(active().confirmed, isTrue);
    expect(asks.count, 0);
  }

  Future<void> land(String url) async {
    files.land(url);
    await pumpEventQueue();
  }

  /// Another file of the session's comes, the way each of them ends a check.
  Future<void> anotherDownloadEnds() async {
    files.downloads.finish('https://other.example/geosite.dat');
    await pumpEventQueue();
  }

  void expectSwitchedOnce() {
    expect(vpn.inPlace, hasLength(1));
    expect(sentRules(), contains('gaa_ru'));
    expect(vpn.replacements, isEmpty);
    expect(vpn.disconnects, 0);
    expect(vpn.status.status, VpnStatus.connected);
    expect(asks.count, 0);
    expect(active().routing!.awaited, isNull);
  }

  /// The session that was running goes on, the core is not asked for the files in
  /// place again, and the reconnect that is left is asked for once.
  Future<void> expectStays({required int asked, int reconnects = 1}) async {
    expect(vpn.inPlace, hasLength(asked));
    expect(vpn.status.status, VpnStatus.connected);
    expect(vpn.disconnects, 0);
    expect(active().confirmed, isTrue);
    expect(active().handedOver, [servers.first.id]);
    expect(active().switchOutcomeUnconfirmed, isFalse);
    await anotherDownloadEnds();
    vpn.markSession();
    await pumpEventQueue();
    expect(vpn.inPlace, hasLength(asked));
    expect(asks.count, reconnects);
  }

  group('a file that lands', () {
    for (final catchAll in CatchAll.values) {
      test('is taken up by itself under ${catchAll.name}, and nothing is '
          'told', () async {
        valueOf(
          await container
              .read(settingsRepositoryProvider)
              .setCatchAll(catchAll),
        );
        await connect();
        final statuses = <VpnStatus>[];
        final heard = vpn.onStatusChanged.listen(
          (update) => statuses.add(update.status),
        );
        addTearDown(heard.cancel);
        warnings.clear();

        await land(_theirs);

        expectSwitchedOnce();
        expect(statuses, isEmpty);
        expect(warnings, isEmpty);
        expect(vpn.elevationAllowed.last, isFalse);
        expect((await stored()).digest, active().routing!.digest);
        await anotherDownloadEnds();
        expectSwitchedOnce();
      });
    }

    test('under an open form waits for the hand to leave it', () async {
      await connect();
      asks.handAtWork = true;

      await land(_theirs);
      expect(vpn.inPlace, isEmpty);
      expect(asks.count, 0);

      asks.handAtWork = false;
      container.read(heldRoutingChangeProvider.notifier).handLifted();
      await pumpEventQueue();
      expectSwitchedOnce();
    });

    test('before the core names the session waits for that', () async {
      vpn.marksSessions = false;
      await connect();
      await land(_theirs);
      expect(vpn.inPlace, isEmpty);

      vpn.markSession();
      await pumpEventQueue();

      expectSwitchedOnce();
    });

    test('takes the warning of the sites that went direct with it', () async {
      valueOf(
        await container
            .read(settingsRepositoryProvider)
            .setCatchAll(CatchAll.directAll),
      );
      await theirRules([site('ru', RuleOutcome.proxy)]);
      await connect();
      expect(warnings, [GeoWarning.sitesGoDirect]);

      await land(_theirs);

      expect(container.read(sessionGeoWarningProvider), isNull);
    });

    test('is taken up after a refresh gave the rules new ids', () async {
      await connect();
      await theirRules([site('ru')]);
      await pumpEventQueue();

      await land(_theirs);

      expectSwitchedOnce();
    });

    test(
      'is taken up once with a second file, when that one is there too',
      () async {
        valueOf(
          await files.rules.addRule(
            groupId: await files.rules.defaultGroupId(),
            kind: RuleKind.geosite,
            value: _ads,
            outcome: RuleOutcome.reject,
          ),
        );
        await connect();

        await land(typedGeositeUrl);
        expect(vpn.inPlace, isEmpty);
        expect(asks.count, 0);
        await land(_theirs);

        expectSwitchedOnce();
        expect(sentRules(), hasLength(2));
      },
    );

    for (final unlisted in [false, true]) {
      test(
        'beside one that fails asks for a reconnect, and is taken up once that one lands too'
        '${unlisted ? ' without its category' : ''}',
        () async {
          valueOf(
            await files.rules.addRule(
              groupId: await files.rules.defaultGroupId(),
              kind: RuleKind.geosite,
              value: _ads,
              outcome: RuleOutcome.reject,
            ),
          );
          await connect();
          files.fail(typedGeositeUrl);
          await pumpEventQueue();
          await land(_theirs);
          expect(vpn.inPlace, isEmpty);
          expect(asks.count, 1);

          if (unlisted) files.unlisted.add(_ads);
          unawaited(
            files.refreshSource(
              typedGeositeUrl,
              GeoTagKind.site,
              owner: updateOwnerOf(null),
            ),
          );
          await pumpEventQueue();
          await land(typedGeositeUrl);

          expect(vpn.inPlace, hasLength(1));
          expect(asks.count, 1);
          expect(sentRules(), hasLength(unlisted ? 1 : 2));
        },
      );
    }

    test('is taken up though another category is not in it', () async {
      await theirRules([site('ru'), site('mistyped')]);
      files.unlisted.add('mistyped');
      await connect();

      await land(_theirs);

      expectSwitchedOnce();
    });

    test('without its category changes nothing and tells nothing', () async {
      files.unlisted.add('ru');
      await connect();

      await land(_theirs);

      expect(vpn.inPlace, isEmpty);
      expect(asks.count, 0);
    });
  });

  group(
    'what would change more than the rules is left to a whole reconnect:',
    () {
      test('a category the session runs is gone from its file', () async {
        final own = await files.rules.defaultGroupId();
        valueOf(
          await files.rules.addRule(
            groupId: own,
            kind: RuleKind.geosite,
            value: _ads,
            outcome: RuleOutcome.reject,
          ),
        );
        await holdGeoFile(db, typedGeositeUrl, GeoTagKind.site, [_ads]);
        await connect();
        expect(sentRules(), ['gaa_$_ads']);

        files.unlisted.add(_ads);
        await land(_theirs);

        await expectStays(asked: 0);
      });

      for (final (name, change) in <(String, void Function())>[
        ('another engine', () => vpn.assembledEngine = VpnEngine.mihomo),
        (
          'a route that became a block',
          () => vpn.assembledRoutes = ResolvedRoutes.none,
        ),
        (
          'a route that goes elsewhere',
          () => vpn.assembledRoutes = _routesTo('vless://elsewhere'),
        ),
      ]) {
        test(name, () async {
          await theirRules([
            site('ru'),
            const RuleSpec(
              kind: RuleKind.domain,
              value: 'video.example',
              outcome: RuleOutcome.route,
              routeNames: ['b'],
            ),
          ]);
          final route = (await files.rules.loadGroups())
              .expand((group) => group.rules)
              .singleWhere((rule) => rule.outcome == RuleOutcome.route);
          _routedRule = route.id;
          vpn.assembledRoutes = _routesTo('vless://b');
          await connect();

          change();
          await land(_theirs);

          await expectStays(asked: 0);
        });
      }

      for (final (name, change) in <(String, Future<void> Function())>[
        (
          'the link of the server',
          () =>
              (db.update(db.servers)
                ..where((row) => row.id.equals(servers.first.id))).write(
                ServersCompanion(
                  rawLink: Value(servers.last.rawLink.replaceAll('b', 'c')),
                ),
              ),
        ),
        (
          'the probe address',
          () async => valueOf(
            await container
                .read(settingsRepositoryProvider)
                .setProbeAddress('https://probe.example.com/204'),
          ),
        ),
        ('a rule', () => theirRules([site('ru'), site('cn')])),
        (
          'the DNS',
          () async => valueOf(
            await container
                .read(settingsRepositoryProvider)
                .setStandardDns(StandardDns.quad9),
          ),
        ),
      ]) {
        test('$name changed', () async {
          await connect();
          await change();

          await land(_theirs);

          expect(vpn.inPlace, isEmpty);
          expect(asks.count, 1);
        });
      }

      test('the server a rule routes to has another link', () async {
        await theirRules([
          site('ru'),
          const RuleSpec(
            kind: RuleKind.domain,
            value: 'video.example',
            outcome: RuleOutcome.route,
            routeNames: ['b'],
          ),
        ]);
        await connect();
        await (db.update(db.servers)
          ..where((row) => row.id.equals(servers.last.id))).write(
          ServersCompanion(
            rawLink: Value('${servers.last.rawLink.split('#').first}&x=1#b'),
          ),
        );

        await land(_theirs);

        await expectStays(asked: 0);
      });

      test('the pool of an Auto', () async {
        await home.selectGroupAuto(ProviderGroupKey(provider));
        await connect();
        await seedServers(db, provider, [('c', null)]);

        await land(_theirs);

        expect(vpn.inPlace, isEmpty);
        expect(asks.count, 1);
      });

      test('a second file whose bytes are gone', () async {
        valueOf(
          await files.rules.addRule(
            groupId: await files.rules.defaultGroupId(),
            kind: RuleKind.geosite,
            value: _ads,
            outcome: RuleOutcome.reject,
          ),
        );
        files.withoutBytes.add(typedGeositeUrl);
        await connect();
        await land(typedGeositeUrl);

        await land(_theirs);

        await expectStays(asked: 0);
      });

      test('a core that does not name its sessions', () async {
        vpn.marksSessions = false;
        await connect();

        await land(_theirs);

        expect(vpn.inPlace, isEmpty);
        expect(asks.count, 0);
        await Future<void>.delayed(sessionMarkWait * 2.5);
        expect(asks.count, 1);
        vpn.markSession();
        await pumpEventQueue();
        expect(vpn.inPlace, hasLength(1));
        expect(asks.count, 1);
      });

      for (final (name, choose, widen)
          in <(String, Future<void> Function(), Future<void> Function())>[
            (
              'Auto over all, and another subscription',
              () => home.selectAllProviders(),
              () => anotherProvider(),
            ),
            (
              'Auto over Favourites, and another provider\'s server',
              () async {
                await star(servers.first.id);
                await home.selectGroupAuto(const FavouritesGroupKey());
              },
              () async => star(await anotherProvider()),
            ),
          ]) {
        test(name, () async {
          await choose();
          await pumpEventQueue();
          await connect();
          await widen();
          await pumpEventQueue();
          final before = vpn.connectsPrepared;

          await land(_theirs);

          expect(vpn.connectsPrepared - before, 1);
          expect(vpn.inPlace, isEmpty);
          expect(asks.count, 1);
          await anotherDownloadEnds();
          expect(vpn.connectsPrepared - before, 1);
          expect(asks.count, 1);
        });
      }

      test('a proxy', () async {
        valueOf(
          await container
              .read(settingsRepositoryProvider)
              .setConnectionMode(ConnectionMode.proxy),
        );
        await connect();

        await land(_theirs);

        expect(vpn.inPlace, isEmpty);
        expect(asks.count, 1);
      });

      test('a build that failed with every file there', () async {
        await holdGeoFile(db, _theirs, GeoTagKind.site, ['ru']);
        files.buildFailure = const GeoAssetsUnwritable();
        expect(await home.connect(), isA<Ok<void, ConnectFailure>>());
        await pumpEventQueue();
        expect(active().routing!.awaited, isNull);

        files.buildFailure = null;
        await anotherDownloadEnds();

        expect(vpn.inPlace, isEmpty);
      });
    },
  );

  group(
    'refused before the core, the session stands and a reconnect is asked for once:',
    () {
      test('the build throws', () async {
        await connect();
        files.buildError = StateError('no space');
        await land(_theirs);
        files.buildError = null;

        await expectStays(asked: 0);
        expect((await stored()).awaits, isTrue);
      });

      test('the build fails', () async {
        await connect();
        files.buildFailure = const GeoAssetsUnwritable();
        await land(_theirs);
        files.buildFailure = null;

        await expectStays(asked: 0);
      });

      test('the store fails while it is prepared', () async {
        await connect();
        final gate = files.buildGate = Completer();
        await land(_theirs);
        reads.refuses = true;
        gate.complete();
        await pumpEventQueue();
        reads.refuses = false;

        await expectStays(asked: 0);
      });
    },
  );

  test('a record that cannot be kept asks nothing of the core', () async {
    await connect();
    final gate = files.buildGate = Completer();
    await land(_theirs);
    reads.refusesSettingsWrites = true;
    gate.complete();
    await pumpEventQueue();
    reads.refusesSettingsWrites = false;

    await expectStays(asked: 0);
    expect((await stored()).awaits, isTrue);
  });

  group('a store that fails the check asks for nothing,', () {
    test('and the files are taken up once it answers', () async {
      await connect();
      reads.refusesSettings = true;
      await land(_theirs);
      await anotherDownloadEnds();
      expect(asks.count, 0);

      reads.refusesSettings = false;
      await anotherDownloadEnds();

      expect(vpn.inPlace, hasLength(1));
      expect(asks.count, 0);
    });

    test('after the core refused too', () async {
      vpn.inPlaceFailure = const SwitchFailed();
      final gate = vpn.inPlaceGate = Completer();
      await connect();
      await land(_theirs);
      reads.refusesSettings = true;
      gate.complete();
      await pumpEventQueue();
      reads.refusesSettings = false;

      await expectStays(asked: 1, reconnects: 0);
    });
  });

  group('asked of the core and not taken, the session stands and '
      'the files are not tried in place again:', () {
    for (final failure in const [
      ReplaceRefused(),
      SwitchFailed(),
      TunnelSetupFailed(),
      SwitchUnconfirmed(requestId: 'late'),
      SwitchUnconfirmed(),
      SwitchSuperseded(),
    ]) {
      test('$failure', () async {
        vpn.inPlaceFailure = failure;
        await connect();
        final before = active().routing!.digest;

        await land(_theirs);

        final fellBack = failure is SwitchFailed;
        await expectStays(asked: 1, reconnects: fellBack ? 0 : 1);
        expect(asks.failures.whereType<SwitchFailed>(), [
          if (fellBack)
            isA<SwitchFailed>().having((told) => told.server, 'server', 'a'),
        ]);
        final kept = await stored();
        expect(kept.digest, before);
        expect(kept.awaits, isFalse);
        expect(active().routing!.awaited, isNull);
      });
    }

    test('unanswered, and the late answer says it went through', () async {
      vpn.inPlaceFailure = const SwitchUnconfirmed(requestId: 'late');
      await connect();
      final before = active().routing!.digest;
      await land(_theirs);
      expect(asks.count, 1);

      vpn.emitSwitched(id: 'late');
      await pumpEventQueue();

      expect(asks.count, 1);
      expect(active().routing!.digest, isNot(before));
      expect((await stored()).digest, active().routing!.digest);
    });

    test('unanswered, and the late answer takes the warning of the sites that '
        'went direct with it', () async {
      valueOf(
        await container
            .read(settingsRepositoryProvider)
            .setCatchAll(CatchAll.directAll),
      );
      await theirRules([site('ru', RuleOutcome.proxy)]);
      vpn.inPlaceFailure = const SwitchUnconfirmed(requestId: 'late');
      await connect();
      await land(_theirs);
      expect(container.read(sessionGeoWarningProvider), isNotNull);

      vpn.emitSwitched(id: 'late');
      await pumpEventQueue();

      expect(container.read(sessionGeoWarningProvider), isNull);
    });

    test('unanswered, and the late answer says it did not', () async {
      vpn.inPlaceFailure = const SwitchUnconfirmed(requestId: 'late');
      await connect();
      await land(_theirs);

      vpn.emitSwitchFailure(VpnSessionChangeReason.start, id: 'late');
      await pumpEventQueue();

      await expectStays(asked: 1);
    });

    test('the app is started again in the middle', () async {
      final gate = vpn.inPlaceGate = Completer();
      await connect();
      await land(_theirs);
      expect(vpn.inPlace, hasLength(1));
      expect((await stored()).awaits, isFalse);

      container.dispose();
      await launch();

      expect(vpn.inPlace, hasLength(1));
      expect(asks.count, 1);
      gate.complete();
    });
  });

  test(
    'neither engine starts: the session ends, and nothing more is asked for',
    () async {
      vpn.inPlaceFailure = const SwitchSessionEnded();
      await connect();

      await land(_theirs);

      expect(vpn.status.status, VpnStatus.error);
      expect(active().handedOver, isNull);
      expect((await stored()).digest, isNull);
      expect(asks.count, 0);
    },
  );

  // Where the app waits on its way to the core, and in it.
  for (final (name, hold) in <(String, Completer<void> Function())>[
    ('the build', () => files.buildGate = Completer()),
    ('the last look', () => vpn.startStandsGate = Completer()),
    (_recordWrite, () => reads.settingsWriteGate = Completer()),
    ('the core', () => vpn.inPlaceGate = Completer()),
  ]) {
    group('during $name,', () {
      late Completer<void> gate;

      setUp(() async {
        await connect();
        gate = hold();
        await land(_theirs);
        expect(container.read(sessionStartProvider), PendingStart.replacing);
      });

      test('Disconnect leaves it off', () async {
        final stopped = home.disconnect();
        await pumpEventQueue();
        gate.complete();
        await stopped;
        await pumpEventQueue();

        expect(vpn.status.status, VpnStatus.disconnected);
        expect(active().handedOver, isNull);
        expect(active().disconnectedByHand, isTrue);
        expect((await stored()).digest, isNull);
        expect(asks.count, 0);
        await anotherDownloadEnds();
        expect(vpn.status.status, VpnStatus.disconnected);
      });

      for (final (answer, failure) in <(String, ConnectFailure?)>[
        ('takes the change', null),
        ('refuses it', const ReplaceRefused()),
        ('could not start it', const SwitchFailed()),
        ('says the session ended', const SwitchSessionEnded()),
      ]) {
        test('a tunnel Windows takes away is brought back when the core '
            '$answer', () async {
          debugDefaultTargetPlatformOverride = TargetPlatform.windows;
          addTearDown(() => debugDefaultTargetPlatformOverride = null);
          container
            ..invalidate(serviceResumeProvider)
            ..listen(standingConnectFailureProvider, (_, _) {});
          await pumpEventQueue();
          vpn
            ..inPlaceFailure = failure
            ..loseTunnel();
          await pumpEventQueue();
          gate.complete();
          await pumpEventQueue();

          expect(vpn.status.status, VpnStatus.connected);
          expect(active().handedOver, [servers.first.id]);
          expect(active().routing!.awaited, isNull);
          expect(container.read(standingConnectFailureProvider), isNull);
          expect(asks.failures, isEmpty);
        });
      }

      test(
        'a tunnel Windows takes away stays down after a Disconnect',
        () async {
          debugDefaultTargetPlatformOverride = TargetPlatform.windows;
          addTearDown(() => debugDefaultTargetPlatformOverride = null);
          container
            ..invalidate(serviceResumeProvider)
            ..listen(standingConnectFailureProvider, (_, _) {});
          await pumpEventQueue();
          final started = vpn.elevationAllowed.length;
          vpn.loseTunnel();
          await pumpEventQueue();
          final asked = vpn.elevationAllowed.length;
          final stopped = home.disconnect();
          await pumpEventQueue();
          gate.complete();
          await stopped;
          await pumpEventQueue();

          expect(asked, started);
          expect(vpn.elevationAllowed, hasLength(started));
          expect(vpn.status.status, VpnStatus.disconnected);
          expect(active().handedOver, isNull);
          expect(active().disconnectedByHand, isTrue);
          expect(container.read(standingConnectFailureProvider), isNull);
        },
      );

      test('a pick has its own server', () async {
        final picked = home.selectServer(servers.last.id);
        await pumpEventQueue();
        gate.complete();
        expect(await picked, isA<Ok<void, ConnectFailure>>());
        await pumpEventQueue();

        expect(vpn.connected!.single.name, 'b');
        expect(active().handedOver, [servers.last.id]);
        expect(vpn.replacements, hasLength(1));
        expect(asks.count, 0);
        expect(active().routing!.awaited, isNull);
      });

      test('a change to a proxy has it', () async {
        valueOf(
          await container
              .read(settingsRepositoryProvider)
              .setConnectionMode(ConnectionMode.proxy),
        );
        final changed = home.reconnect();
        await pumpEventQueue();
        gate.complete();
        await changed;
        await pumpEventQueue();

        expect(active().proxy?.mode, ConnectionMode.proxy);
        expect(vpn.replacements, hasLength(1));
      });

      test(
        'a session of another start is taken on, not written over',
        () async {
          vpn.emit(VpnStatus.disconnected);
          await pumpEventQueue();
          await container
              .read(settingsRepositoryProvider)
              .setConnectedServerIds([servers.last.id]);
          vpn.emit(VpnStatus.connected);
          await pumpEventQueue();
          vpn.inPlaceFailure = const ReplaceRefused();
          gate.complete();
          await pumpEventQueue();

          expect(active().handedOver, isNot([servers.first.id]));
          await active().recorded;
          expect(
            await container
                .read(settingsRepositoryProvider)
                .readConnectedServerIds(),
            [servers.last.id],
          );
        },
        skip: name == _recordWrite,
      );
    });
  }

  for (final (name, write) in <(String, Future<void> Function())>[
    ('rules', () => theirRules([site('ru'), site('cn')])),
    (
      'DNS',
      () async => valueOf(
        await container
            .read(settingsRepositoryProvider)
            .setStandardDns(StandardDns.quad9),
      ),
    ),
    (
      'mode',
      () async => valueOf(
        await container
            .read(settingsRepositoryProvider)
            .setConnectionMode(ConnectionMode.proxy),
      ),
    ),
  ]) {
    test('a write of the $name during the build ends the attempt', () async {
      await connect();
      final gate = files.buildGate = Completer();
      await land(_theirs);
      await write();
      gate.complete();
      await pumpEventQueue();

      expect(vpn.inPlace, isEmpty);
      expect(active().routing!.awaited, isNotNull);
      expect(asks.count, 1);
    });
  }

  test('a write of the rules while the record is written asks nothing of the '
      'core', () async {
    await connect();
    final gate = reads.settingsWriteGate = Completer();
    await land(_theirs);
    await theirRules([site('ru'), site('cn')]);
    gate.complete();
    await pumpEventQueue();

    expect(vpn.inPlace, isEmpty);
    expect((await stored()).awaits, isTrue);
    expect(asks.count, 1);
  });

  test('a write of the DNS while the store is looked at last asks nothing of '
      'the core', () async {
    await connect();
    final written = reads.settingsWriteGate = Completer();
    await land(_theirs);
    reads.hold();
    written.complete();
    await pumpEventQueue();
    expect(reads.held, 1);
    valueOf(
      await container
          .read(settingsRepositoryProvider)
          .setStandardDns(StandardDns.quad9),
    );
    reads.release();
    await pumpEventQueue();

    expect(vpn.inPlace, isEmpty);
    expect((await stored()).awaits, isTrue);
    expect(asks.count, 1);
  });

  test(
    'servers that go at every preparation are given up on after a few',
    () async {
      await home.selectAllProviders();
      await connect();
      var passing = await anotherProvider();
      var replaced = 0;
      reads.onGroupsRead = () async {
        // An attempt that never ends would keep the test from ending too.
        if (container.read(sessionStartProvider) != PendingStart.replacing ||
            replaced == 20) {
          return;
        }
        replaced++;
        await (db.delete(db.servers)
          ..where((server) => server.id.equals(passing))).go();
        passing = await anotherProvider();
      };

      await land(_theirs);
      await pumpEventQueue(times: 400);

      expect(replaced, HeldRoutingChange.attemptsPerChange);
      expect(vpn.inPlace, isEmpty);
      expect(asks.count, 1);
      expect(container.read(sessionStartProvider), PendingStart.none);
    },
  );

  group('with the link down', () {
    void link({required bool up}) => vpn.emitStats(
      VpnStats(
        downloadBytes: 0,
        uploadBytes: 0,
        durationMs: 1,
        linkUp: up,
        at: DateTime.utc(2026, 12, 24),
      ),
    );

    test('at every build, it is given up after a few', () async {
      await connect();
      final before = vpn.connectsPrepared;
      files.land(_theirs);
      for (var round = 0; round < 10; round++) {
        final gate = files.buildGate = Completer();
        link(up: true);
        await pumpEventQueue();
        link(up: false);
        await pumpEventQueue();
        gate.complete();
        await pumpEventQueue();
      }

      expect(
        vpn.connectsPrepared - before,
        HeldRoutingChange.attemptsPerChange,
      );
      expect(vpn.inPlace, isEmpty);
      expect(asks.count, 1);
    });

    test('since the write of the record, it is put off', () async {
      await connect();
      final gate = reads.settingsWriteGate = Completer();
      await land(_theirs);
      link(up: false);
      await pumpEventQueue();
      gate.complete();
      await pumpEventQueue();
      expect(vpn.inPlace, isEmpty);
      expect(asks.count, 0);
      expect((await stored()).awaits, isTrue);

      link(up: true);
      await pumpEventQueue();

      expectSwitchedOnce();
    });

    test('it waits, and switches once the link is back', () async {
      await connect();
      link(up: false);
      await pumpEventQueue();
      await land(_theirs);
      expect(vpn.inPlace, isEmpty);
      expect(asks.count, 0);

      link(up: true);
      await pumpEventQueue();
      link(up: true);
      await pumpEventQueue();

      expectSwitchedOnce();
    });

    test('since the build, it is put off and not given up', () async {
      await connect();
      final gate = files.buildGate = Completer();
      await land(_theirs);
      link(up: false);
      await pumpEventQueue();
      gate.complete();
      await pumpEventQueue();
      expect(vpn.inPlace, isEmpty);
      expect(asks.count, 0);
      expect(container.read(sessionStartProvider), PendingStart.none);

      link(up: true);
      await pumpEventQueue();

      expectSwitchedOnce();
    });
  });

  test('a session that is ending is not asked for', () async {
    await connect();
    final gate = files.buildGate = Completer();
    await land(_theirs);
    final mark = vpn.sessionMark;
    vpn.emit(VpnStatus.disconnecting);
    vpn.sessionMark = mark;
    gate.complete();
    await pumpEventQueue();

    expect(vpn.inPlace, isEmpty);
    expect(asks.count, 0);
  });

  test('a pick the core refused leaves the file to be taken up', () async {
    await connect();
    vpn.replaceRefused = true;
    final gate = vpn.refusalGate = Completer();
    final picked = home.selectServer(servers.last.id);
    await pumpEventQueue();
    await land(_theirs);
    expect(vpn.inPlace, isEmpty);

    gate.complete();
    await picked;
    await pumpEventQueue();

    expectSwitchedOnce();
  });

  test(
    'a pick refused before the core leaves the file to be taken up',
    () async {
      await connect();
      final gate = files.buildGate = Completer();
      vpn.refusalBeforeHandover = const ReplaceRefused();
      final picked = home.selectServer(servers.last.id);
      await pumpEventQueue();
      await land(_theirs);
      expect(vpn.inPlace, isEmpty);

      files.buildGate = null;
      gate.complete();
      await picked;
      vpn.refusalBeforeHandover = null;
      await pumpEventQueue();

      expectSwitchedOnce();
    },
  );

  group('after a relaunch over the session,', () {
    Future<void> close() async {
      await active().recorded;
      container.dispose();
      vpn.reportedSessionKind = VpnSessionKind.tunnel;
    }

    Future<void> relaunch() async {
      await launch();
      expect(active().routing!.awaited, isNotNull);
    }

    Future<void> expectTold() async {
      final before = vpn.connectsPrepared;
      await land(_theirs);
      await Future<void>.delayed(sessionMarkWait * 2.5);
      expect(vpn.connectsPrepared, before);
      expect(vpn.inPlace, isEmpty);
      expect(asks.count, 1);
    }

    test('it is taken up by itself', () async {
      await connect();
      await close();
      await relaunch();

      await land(_theirs);

      expectSwitchedOnce();
    });

    test('it is taken up once the core names the session', () async {
      await connect();
      await close();
      final mark = vpn.sessionMark;
      vpn.sessionMark = null;
      await relaunch();
      await land(_theirs);
      expect(vpn.inPlace, isEmpty);
      expect(asks.count, 0);

      vpn.markSession(mark);
      await pumpEventQueue();

      expectSwitchedOnce();
    });

    for (final (name, mark) in const [
      ('another session runs', VpnSessionMark('core:another')),
      ('the core was started again', VpnSessionMark('restarted:1')),
    ]) {
      test('a reconnect is asked for where $name', () async {
        await connect();
        await close();
        vpn.sessionMark = mark;
        await relaunch();

        await expectTold();
      });
    }

    test(
      'a reconnect is asked for where the mark could not be written',
      () async {
        vpn.marksSessions = false;
        await connect();
        reads.refusesSettingsWrites = true;
        vpn.markSession();
        await active().recorded;
        reads.refusesSettingsWrites = false;
        await close();
        await relaunch();

        await expectTold();
      },
    );

    test('it is taken up where the start writes the mark only then', () async {
      vpn.marksSessions = false;
      await connect();
      await close();
      vpn.markSession();
      await relaunch();
      await land(_theirs);
      expect(vpn.inPlace, isEmpty);
      expect(asks.count, 0);

      final settings = container.read(settingsRepositoryProvider);
      final session = (await settings.readConnectedSession())!;
      valueOf(
        await settings.setConnectedServerIds(
          session.serverIds,
          selection: session.selection,
          routing: session.routing,
          mark: vpn.sessionMark,
        ),
      );
      await Future<void>.delayed(sessionMarkWait * 2.5);

      expectSwitchedOnce();
    });

    test('the mark it is judged by is the one it is asked for', () async {
      vpn.marksSessions = false;
      await connect();
      await close();
      await relaunch();
      final settings = container.read(settingsRepositoryProvider);
      final session = (await settings.readConnectedSession())!;
      const judged = VpnSessionMark('core:judged');
      valueOf(
        await settings.setConnectedServerIds(
          session.serverIds,
          selection: session.selection,
          routing: session.routing,
          mark: judged,
        ),
      );
      vpn.sessionMark = judged;
      final read = reads.settingsReadGate = Completer();
      final mark = active().recordedSessionMark();
      await pumpEventQueue();

      vpn.sessionMark = const VpnSessionMark('core:another');
      read.complete();

      expect(await mark, judged);
    });

    test('it is taken up after a pick the core rolled back', () async {
      await connect();
      await close();
      await relaunch();
      vpn.swapFailure = const SwitchFailed();
      final gate = vpn.refusalGate = Completer();
      final picked = home.selectServer(servers.last.id);
      await pumpEventQueue();
      vpn.markSession();
      gate.complete();
      await picked;
      vpn.swapFailure = null;
      await pumpEventQueue();
      expect((await stored()).mark, vpn.sessionMark);

      await land(_theirs);

      expect(vpn.inPlace, hasLength(1));
      expect(asks.count, 0);
    });
  });

  test('a session the tile started with the app closed is taken up once it is '
      'open', () async {
    container.dispose();
    vpn
      ..marksSessions = false
      ..reportedSessionKind = VpnSessionKind.tunnel;
    headlessContainerForTesting =
        () async => ProviderContainer(
          overrides: [
            appDatabaseProvider.overrideWithValue(db),
            appVersionProvider.overrideWithValue('0.0.0-test'),
            ...files.dataOverrides,
            vpnServiceProvider.overrideWithValue(vpn),
            systemPermissionReadsProvider.overrideWithValue(
              SystemPermissionReads(vpnConsent: () async => true),
            ),
          ],
        );
    addTearDown(() => headlessContainerForTesting = null);
    final heard = vpn.onStatusChanged
        .where((update) => update.status == VpnStatus.connected)
        .listen(
          (_) => Timer(const Duration(milliseconds: 100), vpn.markSession),
        );
    addTearDown(heard.cancel);

    await onVpnSystemStart(VpnSystemStart.quickAction);
    expect(vpn.status.status, VpnStatus.connected);
    await launch();
    unawaited(
      files.refreshSource(_theirs, GeoTagKind.site, owner: updateOwnerOf(null)),
    );
    await pumpEventQueue();
    await land(_theirs);

    expectSwitchedOnce();
  });

  test(
    'a mark that cannot be written keeps nothing from this process',
    () async {
      vpn.marksSessions = false;
      await connect();
      reads.refusesSettingsWrites = true;
      vpn.markSession();
      await active().recorded;
      reads.refusesSettingsWrites = false;

      await land(_theirs);

      expectSwitchedOnce();
    },
  );

  test('a late failure of the build leaves the record of a pick that is in the '
      'core', () async {
    await connect();
    vpn
      ..refusalBeforeHandover = const TunnelSetupFailed()
      ..refusalBeforeHandoverGate = Completer();
    final failing = vpn.refusalBeforeHandoverGate!;
    await land(_theirs);
    vpn.refusalBeforeHandover = null;
    final inCore = vpn.connectGate = Completer();
    final picked = home.selectServer(servers.last.id);
    await pumpEventQueue();
    expect(active().handedOver, [servers.last.id]);

    failing.complete();
    await pumpEventQueue();
    expect(active().handedOver, [servers.last.id]);
    expect(active().confirmed, isFalse);

    inCore.complete();
    expect(await picked, isA<Ok<void, ConnectFailure>>());
    expect(active().handedOver, [servers.last.id]);
  });
}

/// Another start's record can land before one that is already being written.
const _recordWrite = 'the write of the record';

typedef StoredSession = ({String? digest, bool awaits, VpnSessionMark? mark});

late int _routedRule;

ResolvedRoutes _routesTo(String link) => ResolvedRoutes(
  targets: VpnRouteTargets(servers: [VpnRouteServer(id: 's1', link: link)]),
  targetOfRule: {_routedRule: 's1'},
);
