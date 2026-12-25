// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/data/db/app_database.dart' show RoutingRule, SavedServer;
import 'package:glitch/data/db/tables.dart';
import 'package:glitch/data/repositories/config_repository.dart'
    show ProviderWithServers;
import 'package:glitch/data/repositories/route_target.dart';
import 'package:glitch/data/repositories/rule_repository.dart';
import 'package:glitch/data/repositories/settings_repository.dart';
import 'package:glitch/data/vpn/engine_support.dart' show EngineMode;
import 'package:glitch/data/vpn/route_targets.dart';
import 'package:glitch/data/vpn/routing_plan.dart';
import 'package:glitch/data/vpn/routing_rules_service.dart'
    show RoutingPlatform;
import 'package:glitch/data/vpn/session_routing.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart'
    show VpnEngine, VpnRouteServer, VpnRouteTargets;

import '../../support/fixtures.dart';

const _provider = 7;
const _here = ProviderServers(_provider);

String _digest(
  List<RuleGroupWithRules> groups, {
  AppPreferences? settings,
  ServerScope scope = _here,
  List<ProviderWithServers> providers = const [],
  List<int> serverIds = const [1, 2],
  ConnectionMode mode = ConnectionMode.vpn,
  VpnEngine? engine,
  RoutingPlatform platform = RoutingPlatform.android,
}) => routingDigest(
  groups: groups,
  scope: scope,
  preferences: settings ?? preferences(desktopAdvanced: true),
  providers: providers,
  serverIds: serverIds,
  mode: mode,
  engine: engine,
  platform: platform,
  runs: reachesNextSession,
);

RuleGroupWithRules _withRule(
  RuleKind kind,
  String value,
  RuleOutcome outcome, {
  int id = 1,
  bool geoFileHeld = true,
  RouteTarget? target,
  String? geositeUrl,
}) => ruleGroupWithRules(
  geositeUrl: geositeUrl,
  rules: [routingRule(id, kind, value, outcome, geoFileHeld: geoFileHeld)],
  targets: {if (target != null) id: target},
);

void main() {
  test('each setting a session starts with moves the digest', () {
    final group = ruleGroupWithRules(dnsServers: '["9.9.9.9"]');
    final digests = [
      for (final settings in [
        preferences(),
        preferences(catchAll: CatchAll.directAll),
        preferences(disableIpv6: true),
        preferences(disableUdp: true),
        preferences(engineMode: EngineMode.mihomo),
        preferences(tlsFingerprint: 'firefox'),
        preferences(xrayBalancerStrategy: 'random'),
        preferences(mihomoBalancerStrategy: 'random'),
        preferences(fakeIp: false),
        preferences(standardDns: StandardDns.quad9),
        preferences(standardDns: StandardDns.cloudflare),
      ])
        _digest([group], settings: settings),
    ];

    expect(digests.toSet(), hasLength(digests.length));
  });

  test('an app rule moves the digest of an Android tunnel alone', () {
    final apps = [_withRule(RuleKind.app, 'app.example', RuleOutcome.direct)];
    for (final (mode, platform, moves) in [
      (ConnectionMode.vpn, RoutingPlatform.android, true),
      (ConnectionMode.proxy, RoutingPlatform.android, false),
      (ConnectionMode.vpn, RoutingPlatform.desktop, false),
    ]) {
      expect(
        _digest(apps, mode: mode, platform: platform) !=
            _digest(const [], mode: mode, platform: platform),
        moves,
        reason: '$mode on $platform',
      );
    }
  });

  test('a process rule moves the digest on the desktop alone', () {
    final rules = [_withRule(RuleKind.process, 'game.exe', RuleOutcome.direct)];
    for (final platform in RoutingPlatform.values) {
      expect(
        _digest(rules, platform: platform) !=
            _digest(const [], platform: platform),
        platform == RoutingPlatform.desktop,
        reason: '$platform',
      );
    }
  });

  test('a setting no session starts with leaves the digest', () {
    final group = ruleGroupWithRules();

    expect(
      _digest([group], settings: preferences(shareHwid: true)),
      _digest([group], settings: preferences()),
    );
  });

  for (final (name, provider, moves) in [
    ('a user\'s own server', manualProvider, true),
    ('a provider\'s server', subscriptionProvider(1, 'Theirs'), false),
  ]) {
    test('the link of $name moves the digest: $moves, carried or behind a '
        'target', () {
      final server = savedServer(5, 'a', providerId: provider.id);
      String digest(SavedServer server, {required bool carried}) => _digest(
        [
          if (!carried)
            _withRule(
              RuleKind.domain,
              'example.org',
              RuleOutcome.route,
              target: const RouteTarget.server(serverId: 5, name: 'a'),
            ),
        ],
        providers: [
          ProviderWithServers(provider: provider, servers: [server]),
        ],
        serverIds: [if (carried) 5],
      );
      final edited = server.copyWith(rawLink: xrayCarriedLink('vless', 'b'));

      for (final carried in [true, false]) {
        expect(
          digest(edited, carried: carried) == digest(server, carried: carried),
          !moves,
        );
      }
    });
  }

  test('each DNS field moves the digest', () {
    final digests = [
      for (final group in [
        ruleGroupWithRules(),
        ruleGroupWithRules(dnsServers: '["9.9.9.9"]'),
        ruleGroupWithRules(dnsDirectServers: '["9.9.9.9"]'),
        ruleGroupWithRules(dnsHosts: '{"a.example":["1.1.1.1"]}'),
        ruleGroupWithRules(dnsHosts: '{"a.example":["1.1.1.2"]}'),
        // Only one of the engines reads this one.
        ruleGroupWithRules(domainStrategy: 'IPIfNonMatch'),
      ])
        _digest([group]),
    ];

    expect(digests.toSet(), hasLength(digests.length));
  });

  test(
    'the ids of the rows and the spelling of a matcher leave the digest',
    () {
      expect(
        _digest([
          _withRule(RuleKind.domain, 'Example.org', RuleOutcome.direct, id: 9),
        ]),
        _digest([
          _withRule(RuleKind.domain, 'example.org', RuleOutcome.direct),
        ]),
      );
    },
  );

  test('what tells one rule from another moves the digest', () {
    const berlin = RouteTarget.server(serverId: 1, name: 'Berlin');
    final digests = [
      for (final group in [
        ruleGroupWithRules(),
        _withRule(RuleKind.domain, 'example.org', RuleOutcome.direct),
        _withRule(RuleKind.domain, 'example.org', RuleOutcome.reject),
        _withRule(RuleKind.full, 'example.org', RuleOutcome.direct),
        _withRule(
          RuleKind.domain,
          'example.org',
          RuleOutcome.route,
          target: berlin,
        ),
        _withRule(
          RuleKind.domain,
          'example.org',
          RuleOutcome.route,
          target: const RouteTarget.server(serverId: 2, name: 'Berlin'),
        ),
        _withRule(RuleKind.geosite, 'ru', RuleOutcome.direct),
        _withRule(
          RuleKind.geosite,
          'ru',
          RuleOutcome.direct,
          geositeUrl: 'https://mine.example/geosite.dat',
        ),
        _withRule(RuleKind.app, 'org.example', RuleOutcome.direct),
      ])
        _digest([group]),
    ];

    expect(digests.toSet(), hasLength(digests.length));
  });

  test('a server a rule routes to can be renamed', () {
    String routedTo(String name) => _digest([
      _withRule(
        RuleKind.domain,
        'example.org',
        RuleOutcome.route,
        target: RouteTarget.server(serverId: 1, name: name),
      ),
    ]);

    expect(routedTo('Berlin'), routedTo('Berlin 2'));
  });

  group('the order of the rules', () {
    String inOrder(List<(RuleKind, String, RuleOutcome)> rules) => _digest([
      ruleGroupWithRules(
        rules: [
          for (final (index, (kind, value, outcome)) in rules.indexed)
            routingRule(index, kind, value, outcome),
        ],
        targets: {
          for (final index in rules.indexed.map((rule) => rule.$1))
            index: const RouteTarget.server(serverId: 1, name: 'Berlin'),
        },
      ),
    ]);

    test('is nothing among those that block, bypass or go through', () {
      const one = (RuleKind.domain, 'one.example', RuleOutcome.direct);
      const two = (RuleKind.domain, 'two.example', RuleOutcome.reject);

      expect(inOrder([one, two]), inOrder([two, one]));
    });

    test('counts among those that route to a target', () {
      const one = (RuleKind.keyword, 'one', RuleOutcome.route);
      const two = (RuleKind.keyword, 'two', RuleOutcome.route);

      expect(inOrder([one, two]), isNot(inOrder([two, one])));
    });

    test('counts among those of one app', () {
      const direct = (RuleKind.app, 'org.example', RuleOutcome.direct);
      const proxy = (RuleKind.app, 'org.example', RuleOutcome.proxy);
      const other = (RuleKind.app, 'org.other', RuleOutcome.direct);

      expect(inOrder([direct, proxy]), isNot(inOrder([proxy, direct])));
      expect(inOrder([direct, other]), inOrder([other, direct]));
    });
  });

  group('the rules of one app', () {
    const app = 'org.example';
    final bypassed = routingRule(1, RuleKind.app, app, RuleOutcome.direct);
    final through = routingRule(2, RuleKind.app, app, RuleOutcome.proxy);
    final onList = routingRule(
      3,
      RuleKind.app,
      app,
      RuleOutcome.proxy,
      fromAppList: true,
    );

    String inProviderGroup(
      List<RoutingRule> rules, {
      CatchAll catchAll = CatchAll.proxyAll,
    }) => _digest([
      ruleGroupWithRules(provider: true, providerId: _provider, rules: rules),
    ], settings: preferences(desktopAdvanced: true, catchAll: catchAll));

    test('count in their order beside the provider\'s list', () {
      expect(
        inProviderGroup([bypassed, onList]),
        isNot(inProviderGroup([onList, bypassed])),
      );
    });

    test('count in their order across the groups', () {
      String mineAt(int position) => _digest([
        ruleGroupWithRules(position: position, rules: [bypassed]),
        ruleGroupWithRules(
          id: 2,
          provider: true,
          providerId: _provider,
          position: 1,
          rules: [onList],
        ),
      ]);

      expect(mineAt(0), isNot(mineAt(2)));
    });

    test('count only in the mode that carries them', () {
      for (final (rule, carriedIn, other) in [
        (onList, CatchAll.directAll, CatchAll.proxyAll),
        (bypassed, CatchAll.proxyAll, CatchAll.directAll),
      ]) {
        expect(
          inProviderGroup([rule], catchAll: carriedIn),
          isNot(inProviderGroup([], catchAll: carriedIn)),
        );
        expect(
          inProviderGroup([rule], catchAll: other),
          inProviderGroup([], catchAll: other),
        );
      }
    });

    test('leave the digest where they give way to the user\'s site', () {
      String besideMySite(List<RoutingRule> rules) => _digest([
        _withRule(RuleKind.domain, 'mine.org', RuleOutcome.proxy, id: 9),
        ruleGroupWithRules(
          id: 2,
          provider: true,
          providerId: _provider,
          position: 1,
          rules: rules,
        ),
      ], settings: preferences(catchAll: CatchAll.directAll));

      expect(besideMySite([onList]), besideMySite([]));
    });

    test('count where the tunnel acts on them alone', () {
      String underSelectedOnly(List<RoutingRule> rules) => _digest([
        ruleGroupWithRules(rules: rules),
      ], settings: preferences(catchAll: CatchAll.directAll));

      expect(inProviderGroup([through]), inProviderGroup([]));
      expect(underSelectedOnly([bypassed]), underSelectedOnly([]));
      expect(underSelectedOnly([through]), isNot(underSelectedOnly([])));
    });

    test('leave the digest after the first', () {
      expect(inProviderGroup([bypassed, through]), inProviderGroup([bypassed]));
    });
  });

  test('a geo rule counts once its category is held', () {
    final waiting = _withRule(
      RuleKind.geosite,
      'ru',
      RuleOutcome.direct,
      geoFileHeld: false,
    );

    expect(_digest([waiting]), _digest([ruleGroupWithRules()]));
  });

  group('a group', () {
    final provider = ruleGroupWithRules(
      id: 2,
      provider: true,
      providerId: _provider,
      position: 1,
      rules: [routingRule(2, RuleKind.domain, 'its.org', RuleOutcome.direct)],
    );
    final mine = _withRule(RuleKind.domain, 'mine.org', RuleOutcome.direct);

    test('with no rule that runs leaves the digest', () {
      expect(
        _digest([mine, ruleGroupWithRules(id: 3, isDefault: false)]),
        _digest([mine]),
      );
    });

    test('out of reach of the session leaves the digest', () {
      expect(
        _digest([mine, provider], scope: const ProviderServers(8)),
        _digest([mine], scope: const ProviderServers(8)),
      );
      expect(_digest([mine, provider]), isNot(_digest([mine])));
    });

    test('of any provider could be in force where the servers are not '
        'known', () {
      expect(
        _digest([mine, provider], scope: const UnknownServers()),
        isNot(_digest([mine], scope: const UnknownServers())),
      );
    });

    test('takes its place in the order', () {
      final first = ruleGroupWithRules(
        id: 2,
        provider: true,
        providerId: _provider,
        position: -1,
        rules: provider.rules,
      );

      expect(_digest([mine, provider]), isNot(_digest([mine, first])));
    });
  });

  test('a session\'s routing is read back as it was stored', () {
    for (final scope in [
      _here,
      const EveryProviderServers({1, 2}),
    ]) {
      final stored = jsonDecode(
        jsonEncode(SessionRouting(scope: scope, digest: 'a').toJson()),
      );

      final read = SessionRouting.fromJson(stored)!;

      expect(read.digest, 'a');
      switch ((scope, read.scope)) {
        case (ProviderServers(:final providerId), final ProviderServers scope):
          expect(scope.providerId, providerId);
        case (
          EveryProviderServers(:final providerIds),
          final EveryProviderServers scope,
        ):
          expect(scope.providerIds, providerIds);
        case (_, final other):
          fail('read back as $other');
      }
    }
    expect(SessionRouting.fromJson(null), isNull);
    expect(SessionRouting.fromJson({'digest': 'a'}), isNull);
  });

  group('a session that waits for its files', () {
    const awaited = AwaitedGeoFiles(
      asked: 'asked',
      connection: 'connection',
      engine: 'xray',
      carried: {'one', 'two'},
    );

    test('is read back as it was stored, and once tried waits no more', () {
      const session = SessionRouting(
        scope: _here,
        digest: 'a',
        awaited: awaited,
        geoLists: {'1 geosite:ads': 'geosite:gaa_ads'},
      );
      SessionRouting reread(SessionRouting session) =>
          SessionRouting.fromJson(jsonDecode(jsonEncode(session.toJson())))!;

      expect(reread(session).awaited!.toJson(), awaited.toJson());
      expect(reread(session.spent).awaited, isNull);
      expect(session.spent.digest, 'a');
      for (final kept in [session, session.spent, session.refusing('b')]) {
        expect(reread(kept).geoLists, session.geoLists);
      }
    });

    AwaitedGeoFiles candidate({
      String asked = 'asked',
      String connection = 'connection',
      String engine = 'xray',
      Set<String> carried = const {'one', 'two', 'three'},
    }) => AwaitedGeoFiles(
      asked: asked,
      connection: connection,
      engine: engine,
      carried: carried,
    );

    test('is widened by the same one with more rules alone', () {
      expect(awaited.isWidenedBy(candidate()), isTrue);
      for (final other in [
        candidate(asked: 'else'),
        candidate(connection: 'else'),
        candidate(engine: 'mihomo'),
        candidate(carried: const {'one', 'two'}),
        candidate(carried: const {'one', 'three', 'four'}),
      ]) {
        expect(
          awaited.isWidenedBy(other),
          isFalse,
          reason: '${other.toJson()}',
        );
      }
    });
  });

  group('the rules a session carries', () {
    Set<String> carried({
      int id = 1,
      int serverId = 1,
      String link = 'vless://a',
      RouteFault? fault,
      RuleOutcome outcome = RuleOutcome.route,
      String? geositeUrl,
    }) => carriedRules(
      groups: [
        _withRule(
          RuleKind.geosite,
          'ru',
          outcome,
          id: id,
          geositeUrl: geositeUrl,
        ),
      ],
      scope: _here,
      ruleIds: {id},
      routes: ResolvedRoutes(
        targets: VpnRouteTargets(
          servers: [VpnRouteServer(id: 's$serverId', link: link)],
        ),
        targetOfRule: {if (fault == null) id: 's$serverId'},
        faultOfRule: {if (fault != null) id: fault},
      ),
    );

    test('are the same under other ids', () {
      expect(carried(id: 5, serverId: 9), carried());
    });

    test('differ by outcome, file and what the target became', () {
      expect({
        ...carried(),
        ...carried(link: 'vless://b'),
        ...carried(fault: RouteFault.notCarried),
        ...carried(fault: RouteFault.missing),
        ...carried(outcome: RuleOutcome.direct),
        ...carried(geositeUrl: 'https://else.example/geosite.dat'),
      }, hasLength(6));
    });

    test('are the geo rules and the routes that ran', () {
      expect(
        carriedRules(
          groups: [
            _withRule(RuleKind.domain, 'a.example', RuleOutcome.direct),
            _withRule(RuleKind.geosite, 'cn', RuleOutcome.direct, id: 2),
          ],
          scope: _here,
          ruleIds: {1},
          routes: ResolvedRoutes.none,
        ),
        isEmpty,
      );
    });
  });
}
