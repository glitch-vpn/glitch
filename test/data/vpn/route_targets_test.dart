// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/utils/untrusted_input.dart';
import 'package:glitch/data/db/app_database.dart' show RoutingRule, SavedServer;
import 'package:glitch/data/db/tables.dart';
import 'package:glitch/data/repositories/config_repository.dart';
import 'package:glitch/data/repositories/route_target.dart';
import 'package:glitch/data/repositories/route_target_names.dart';
import 'package:glitch/data/repositories/rule_repository.dart';
import 'package:glitch/data/sources/link_label.dart';
import 'package:glitch/data/sources/parsed_server.dart';
import 'package:glitch/data/vpn/engine_support.dart';
import 'package:glitch/data/vpn/link_verdicts.dart';
import 'package:glitch/data/vpn/route_targets.dart';
import 'package:glitch/data/vpn/routing_plan.dart';
import 'package:glitch/data/vpn/routing_rules_service.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart';

import '../../support/fixtures.dart';
import '../../support/link_verdicts.dart';

final _berlin = savedServer(1, 'berlin', providerId: 1);
final _otherBerlin = savedServer(5, 'berlin', providerId: 1);
final _oslo = savedServer(2, 'oslo', providerId: 1);
final _riga = savedServer(3, 'riga', providerId: 1);
final _hysteria = hysteriaServer(4, 'hysteria');

final _providers = [
  ProviderWithServers(
    provider: manualProvider,
    servers: [_berlin, _oslo, _riga, _hysteria],
  ),
];

/// The user's own group, or the group a provider delivered when
/// [ownerProviderId] names it.
RuleGroupWithRules _groupOf(
  Map<RoutingRule, RouteTarget?> routes, {
  int? ownerProviderId,
}) => ruleGroupWithRules(
  provider: ownerProviderId != null,
  providerId: ownerProviderId,
  rules: routes.keys.toList(),
  targets: {
    for (final MapEntry(:key, :value) in routes.entries)
      if (value != null) key.id: value,
  },
);

RoutingRule _route(int id, String domain) =>
    routingRule(id, RuleKind.domain, domain, RuleOutcome.route);

const _chain = RouteTarget.chain([
  RouteHop(serverId: 1, label: 'berlin'),
  RouteHop(serverId: 2, label: 'oslo'),
]);

final _defaultVerdicts = stubLinkVerdicts([
  _berlin.rawLink,
  _oslo.rawLink,
  _riga.rawLink,
  _hysteria.rawLink,
]);

ResolvedRoutes _resolve(
  Map<RoutingRule, RouteTarget?> routes,
  VpnEngine engine, {
  LinkVerdicts? verdicts,
  List<ProviderWithServers>? providers,
  int? ownerProviderId,
}) => resolveRoutes(
  groups: [_groupOf(routes, ownerProviderId: ownerProviderId)],
  providers: providers ?? _providers,
  engine: engine,
  verdicts: verdicts ?? _defaultVerdicts,
);

void main() {
  group('a server', () {
    for (final engine in VpnEngine.values) {
      test('reaches the core as its own target on ${engine.name}', () {
        final rule = _route(1, 'a.example');
        final routes = _resolve({
          rule: const RouteTarget.server(serverId: 2, name: 'oslo'),
        }, engine);

        expect(routes.targets.servers.single.id, 's2');
        expect(routes.targets.servers.single.link, _oslo.rawLink);
        expect(routes.targetOfRule[1], 's2');
        expect(routes.faultOf(1), isNull);
        expect(routes.targets.validationError(), isNull);
      });
    }

    test('that is gone is a missing target', () {
      final rule = _route(1, 'a.example');
      final routes = _resolve({
        rule: const RouteTarget.server(serverId: null, name: 'oslo'),
      }, VpnEngine.xray);

      expect(routes.faultOf(1), RouteFault.missing);
      expect(routes.targets.isEmpty, isTrue);
    });

    test('that is not stored any more is a missing target', () {
      final routes = _resolve({
        _route(1, 'a.example'): const RouteTarget.server(
          serverId: 99,
          name: 'oslo',
        ),
      }, VpnEngine.mihomo);

      expect(routes.faultOf(1), RouteFault.missing);
    });

    test('the engine cannot carry is not carried, never dropped', () {
      final rule = _route(1, 'a.example');
      final target = RouteTarget.server(serverId: 4, name: 'hysteria');

      expect(
        _resolve({rule: target}, VpnEngine.xray).faultOf(1),
        RouteFault.notCarried,
      );
      expect(_resolve({rule: target}, VpnEngine.mihomo).faultOf(1), isNull);
    });
  });

  group('a group', () {
    test('balances over the servers of its provider the engine carries', () {
      final routes = _resolve({
        _route(1, 'a.example'): const RouteTarget.group(
          providerId: 1,
          name: 'Remote',
        ),
      }, VpnEngine.xray);

      final group = routes.targets.groups.single;
      expect(group.id, 'g1');
      expect(group.servers, ['s1', 's2', 's3']);
      expect(routes.targets.servers.map((s) => s.id), ['s1', 's2', 's3']);
      expect(routes.targets.validationError(), isNull);
    });

    test('of a provider with no servers is missing', () {
      final routes = _resolve({
        _route(1, 'a.example'): const RouteTarget.group(
          providerId: 7,
          name: 'Empty',
        ),
      }, VpnEngine.xray);

      expect(routes.faultOf(1), RouteFault.missing);
    });

    test('is shared by the rules that name it', () {
      final routes = _resolve({
        _route(1, 'a.example'): const RouteTarget.group(
          providerId: 1,
          name: 'Remote',
        ),
        _route(2, 'b.example'): const RouteTarget.group(
          providerId: 1,
          name: 'Remote',
        ),
      }, VpnEngine.mihomo);

      expect(routes.targets.groups, hasLength(1));
      expect(routes.targetOfRule, {1: 'g1', 2: 'g1'});
    });
  });

  group('a server a profile named', () {
    test('that one server answers to is that server, not a group, until the '
        'core\'s places for servers are taken', () {
      const overCap = VpnRouteTargets.maxServers + 1;
      final servers = [
        for (var id = 1; id <= overCap; id++) savedServer(id, 'n$id'),
      ];
      final routes = resolveRoutes(
        groups: [
          _groupOf({
            for (final server in servers)
              _route(
                server.id,
                'd${server.id}.example',
              ): RouteTarget.providerName(providerId: 1, name: server.name),
          }, ownerProviderId: 1),
        ],
        providers: [
          ProviderWithServers(provider: manualProvider, servers: servers),
        ],
        engine: VpnEngine.xray,
        verdicts: stubLinkVerdicts([
          for (final server in servers) server.rawLink,
        ]),
      );

      expect(routes.targets.groups, isEmpty);
      expect(routes.targetOfRule, {
        for (final server in servers.take(VpnRouteTargets.maxServers))
          server.id: 's${server.id}',
      });
      expect(routes.faultOfRule, {overCap: RouteFault.notCarried});
      expect(routes.targets.validationError(), isNull);
    });

    test('that one server answers to counts in the choice of the engine', () {
      final group = _groupOf({
        _route(1, 'a.example'): const RouteTarget.providerName(
          providerId: 1,
          name: 'hysteria',
        ),
      }, ownerProviderId: 1);
      final links = routeTargetLinks([group], _providers);

      expect(links.named.map((link) => link.name), ['hysteria']);
      expect(links.groupMembers, isEmpty);
      final engine = sessionEngine(
        pool:
            routeTargetLinks([
              _groupOf({
                _route(2, 'b.example'): const RouteTarget.server(
                  serverId: 1,
                  name: 'berlin',
                ),
              }),
            ], _providers).named,
        named: links.named,
        available: {VpnEngine.xray, VpnEngine.mihomo},
        mode: EngineMode.auto,
        verdicts: _defaultVerdicts,
      );
      expect(engine, VpnEngine.mihomo);
      expect(
        resolveRoutes(
          groups: [group],
          providers: _providers,
          engine: VpnEngine.xray,
          verdicts: _defaultVerdicts,
        ).faultOf(1),
        RouteFault.notCarried,
      );
    });

    test('is every server of the provider with that name', () {
      final routes = resolveRoutes(
        groups: [
          _groupOf({
            _route(1, 'a.example'): const RouteTarget.providerName(
              providerId: 1,
              name: 'berlin',
            ),
          }, ownerProviderId: 1),
        ],
        providers: [
          ProviderWithServers(
            provider: manualProvider,
            servers: [_berlin, _otherBerlin, _oslo],
          ),
        ],
        engine: VpnEngine.xray,
        verdicts: stubLinkVerdicts([
          _berlin.rawLink,
          _otherBerlin.rawLink,
          _oslo.rawLink,
        ]),
      );

      expect(routes.targets.groups.single.servers, ['s1', 's5']);
    });

    test('that no server answers to is missing', () {
      final routes = resolveRoutes(
        groups: [
          _groupOf({
            _route(1, 'a.example'): const RouteTarget.providerName(
              providerId: 1,
              name: 'madrid',
            ),
          }, ownerProviderId: 1),
        ],
        providers: _providers,
        engine: VpnEngine.xray,
        verdicts: _defaultVerdicts,
      );

      expect(routes.faultOf(1), RouteFault.missing);
    });

    test('is looked up among the servers of its own provider only', () {
      final group = _groupOf({
        _route(1, 'a.example'): const RouteTarget.providerName(
          providerId: 1,
          name: 'berlin',
        ),
      }, ownerProviderId: 2);
      final routes = resolveRoutes(
        groups: [group],
        providers: _providers,
        engine: VpnEngine.xray,
        verdicts: _defaultVerdicts,
      );

      expect(routes.faultOf(1), RouteFault.missing);
      expect(routes.targets.isEmpty, isTrue);
      expect(routeTargetLinks([group], _providers).named, isEmpty);
    });

    test('is looked up among that provider\'s servers in the user\'s group '
        'too', () {
      final otherBerlin = savedServer(8, 'berlin', providerId: 2);
      final routes = resolveRoutes(
        groups: [
          _groupOf({
            _route(1, 'a.example'): const RouteTarget.providerName(
              providerId: 1,
              name: 'berlin',
            ),
            _route(2, 'b.example'): const RouteTarget.providerName(
              providerId: null,
              name: 'berlin',
            ),
          }),
        ],
        providers: [
          ..._providers,
          ProviderWithServers(
            provider: subscriptionProvider(2, 'Other'),
            servers: [otherBerlin],
          ),
        ],
        engine: VpnEngine.xray,
        verdicts: stubLinkVerdicts([_berlin.rawLink, otherBerlin.rawLink]),
      );

      expect(routes.targetOfRule, {1: 's1'});
      expect(routes.faultOf(2), RouteFault.missing);
    });
  });

  test("a provider's group leaves out a server waiting for removal while it "
      'has another', () {
    final leaving = savedServer(1, 'leaving', pendingRemoval: true);
    final staying = savedServer(2, 'staying');

    ResolvedRoutes resolve(List<SavedServer> servers) => _resolve(
      {
        _route(1, 'a.example'): const RouteTarget.group(
          providerId: 1,
          name: 'Mine',
        ),
      },
      VpnEngine.xray,
      verdicts: stubLinkVerdicts([leaving.rawLink, staying.rawLink]),
      providers: [
        ProviderWithServers(provider: manualProvider, servers: servers),
      ],
    );

    expect(resolve([leaving, staying]).targets.groups.single.servers, ['s2']);
    expect(resolve([leaving]).targets.groups.single.servers, ['s1']);
  });

  group('the names of a profile', () {
    SavedServer flagged(
      int id,
      String name,
      String flag, {
      String? countryCode,
      bool pendingRemoval = false,
    }) => savedServer(
      id,
      name,
      countryCode: countryCode,
      pendingRemoval: pendingRemoval,
    ).copyWith(
      rawLink: relabelLink(
        xrayCarriedLink('vless', '$name$id'),
        name,
        countryCode: flag,
      ),
    );

    ResolvedRoutes resolve(
      RouteTarget target,
      List<SavedServer> servers, {
      int ownerProviderId = 1,
      int matchers = 1,
    }) => _resolve(
      {
        for (var id = 1; id <= matchers; id++)
          _route(id, 'd$id.example'): target,
      },
      VpnEngine.xray,
      verdicts: stubLinkVerdicts([
        for (final server in servers) server.rawLink,
      ]),
      providers: [
        ProviderWithServers(provider: manualProvider, servers: servers),
      ],
      ownerProviderId: ownerProviderId,
    );
    RouteTarget named(String name) =>
        RouteTarget.providerName(providerId: 1, name: name);
    RouteTarget chainOf(List<String> names) =>
        RouteTarget.namedChain(providerId: 1, names: names);

    test('match with the flag of the link, or with none written', () {
      final servers = [
        flagged(1, 'amsterdam', 'nl'),
        flagged(2, 'berlin', 'de', countryCode: 'nl'),
      ];
      String? idOf(String name) =>
          resolve(named(name), servers).targetOfRule[1];

      expect(idOf('🇳🇱 amsterdam'), 's1');
      expect(idOf('amsterdam 🇳🇱'), 's1');
      expect(idOf('amsterdam'), 's1');
      expect(idOf('🇩🇪 amsterdam'), isNull);
      expect(
        idOf('🇳🇱 berlin'),
        isNull,
        reason: 'the country learned from the exit is not the flag',
      );
      expect(idOf('Amsterdam'), isNull);
      expect(idOf('🇳🇱'), isNull);
      expect(
        resolve(named('🇩🇪 amsterdam'), servers).faultOf(1),
        RouteFault.missing,
      );
    });

    test('written with no flag stand for every server of that name', () {
      final servers = [flagged(1, 'edge', 'nl'), flagged(2, 'edge', 'de')];

      expect(resolve(named('edge'), servers).targets.groups.single.servers, [
        's1',
        's2',
      ]);
      expect(resolve(named('🇩🇪 edge'), servers).targetOfRule[1], 's2');
    });

    test('never stand for a server waiting for removal', () {
      final leaving = flagged(1, 'edge', 'nl', pendingRemoval: true);
      final staying = flagged(2, 'edge', 'nl');

      expect(resolve(named('edge'), [leaving, staying]).targetOfRule[1], 's2');
      expect(resolve(named('edge'), [leaving]).faultOf(1), RouteFault.missing);
      expect(
        resolve(chainOf(['berlin', 'edge']), [
          flagged(3, 'berlin', 'de'),
          leaving,
        ]).faultOf(1),
        RouteFault.missing,
      );
    });

    test('are compared at their whole length', () {
      final longest = 'n' * maximumDisplayedText;
      SavedServer called(String name) =>
          savedServer(1, 'edge').copyWith(name: name);
      bool matches(String written, String stored) =>
          resolve(named(written), [called(stored)]).targetOfRule.isNotEmpty;

      expect(matches(longest, longest), isTrue);
      expect(matches('$longest one', '$longest two'), isFalse);
      expect(matches('$longest one', '$longest one'), isFalse);
      expect(matches(displayedText('$longest one'), '$longest two'), isFalse);
    });

    test('are looked up once in a set of servers', () {
      final servers = [flagged(1, 'edge', 'nl')];

      expect(serversNamed('🇳🇱 edge', servers), hasLength(1));
      expect(
        serversNamed('🇳🇱 edge', servers),
        same(serversNamed('🇳🇱 edge', servers)),
      );
    });

    test('that stand for one server under two names make no chain', () {
      final berlin = flagged(1, 'berlin', 'de');
      final renamed = flagged(2, 'spare', 'de').copyWith(
        rawLink: relabelLink(berlin.rawLink, 'spare', countryCode: 'de'),
      );
      final routes = resolve(chainOf(['berlin', 'spare']), [berlin, renamed]);

      expect(routes.faultOf(1), RouteFault.notCarried);
      expect(routes.targets.isEmpty, isTrue);
    });

    test('hold when the key behind a name changes', () {
      expect(
        resolve(named('🇳🇱 edge'), [flagged(1, 'edge', 'nl')]).targetOfRule[1],
        's1',
      );
      expect(
        resolve(named('🇳🇱 edge'), [flagged(9, 'edge', 'nl')]).targetOfRule[1],
        's9',
      );
    });

    test('make one chain of the first server each stands for', () {
      final servers = [
        flagged(1, 'berlin', 'de'),
        flagged(2, 'edge', 'nl'),
        flagged(3, 'edge', 'nl'),
      ];
      final routes = resolve(
        chainOf(['berlin', '🇳🇱 edge']),
        servers,
        matchers: 20,
      );

      expect(routes.targets.chains.single.hops, ['s1', 's2']);
      expect(routes.targetOfRule, {for (var id = 1; id <= 20; id++) id: 'c1'});
      expect(routes.faultOfRule, isEmpty);
      expect(routes.targets.validationError(), isNull);
    });

    test('never shorten a chain or send it through one server twice', () {
      final servers = [flagged(1, 'berlin', 'de'), flagged(2, 'edge', 'nl')];
      final missing = resolve(chainOf(['berlin', 'oslo']), servers);
      final repeated = resolve(chainOf(['berlin', '🇩🇪 berlin']), servers);

      expect(missing.faultOf(1), RouteFault.missing);
      expect(repeated.faultOf(1), RouteFault.notCarried);
      expect(missing.targets.isEmpty && repeated.targets.isEmpty, isTrue);
    });

    test('of a chain never reach another provider\'s servers', () {
      final routes = resolve(chainOf(['berlin', 'edge']), [
        flagged(1, 'berlin', 'de'),
        flagged(2, 'edge', 'nl'),
      ], ownerProviderId: 2);

      expect(routes.faultOf(1), RouteFault.missing);
      expect(routes.targets.isEmpty, isTrue);
    });

    test('that several servers share take the core\'s places for groups', () {
      final servers = [
        for (var id = 1; id <= 34; id++) savedServer(id, 'n${(id + 1) ~/ 2}'),
      ];
      final routes = _resolve(
        {
          for (var name = 1; name <= 17; name++)
            _route(name, 'd$name.example'): named('n$name'),
        },
        VpnEngine.xray,
        verdicts: stubLinkVerdicts([
          for (final server in servers) server.rawLink,
        ]),
        providers: [
          ProviderWithServers(provider: manualProvider, servers: servers),
        ],
        ownerProviderId: 1,
      );

      expect(routes.targets.groups, hasLength(VpnRouteTargets.maxGroups));
      expect(routes.faultOfRule, {17: RouteFault.notCarried});
    });
  });

  group('a chain', () {
    for (final engine in VpnEngine.values) {
      test('keeps its hops in order on ${engine.name}', () {
        final routes = _resolve({_route(1, 'a.example'): _chain}, engine);

        final chain = routes.targets.chains.single;
        expect(chain.id, 'c1');
        expect(chain.hops, ['s1', 's2']);
        expect(routes.targets.servers.map((s) => s.id), ['s1', 's2']);
        expect(routes.targets.validationError(), isNull);
      });
    }

    test('that lost a hop is missing and is never shortened', () {
      final routes = _resolve({
        _route(1, 'a.example'): const RouteTarget.chain([
          RouteHop(serverId: 1, label: 'berlin'),
          RouteHop(serverId: null, label: 'oslo'),
        ]),
      }, VpnEngine.mihomo);

      expect(routes.faultOf(1), RouteFault.missing);
      expect(routes.targets.chains, isEmpty);
    });

    test('with a hop xray does not dial through is not carried on xray', () {
      final socks = savedServer(
        6,
        'socks',
        protocol: ServerProtocol.socks,
      ).copyWith(rawLink: 'socks5://u:p@socks.example.com:1080#socks');
      final target = RouteTarget.chain([
        const RouteHop(serverId: 1, label: 'berlin'),
        RouteHop(serverId: socks.id, label: 'socks'),
      ]);
      ResolvedRoutes resolve(VpnEngine engine) => resolveRoutes(
        groups: [
          _groupOf({_route(1, 'a.example'): target}),
        ],
        providers: [
          ProviderWithServers(
            provider: manualProvider,
            servers: [_berlin, socks],
          ),
        ],
        engine: engine,
        verdicts: stubLinkVerdicts([_berlin.rawLink, socks.rawLink]),
      );

      expect(resolve(VpnEngine.xray).faultOf(1), RouteFault.notCarried);
      expect(resolve(VpnEngine.mihomo).faultOf(1), isNull);
    });

    test('reads laterHop apart from carried on hops after the first', () {
      final verdicts = verdictsForLinks({
        _berlin.rawLink: linkVerdictResult(
          xray: true,
          xrayLaterHop: true,
          mihomo: true,
          mihomoLaterHop: false,
        ),
        _oslo.rawLink: linkVerdictResult(
          xray: false,
          xrayLaterHop: true,
          mihomo: true,
          mihomoLaterHop: false,
        ),
      });

      expect(
        _resolve(
          {_route(1, 'a.example'): _chain},
          VpnEngine.xray,
          verdicts: verdicts,
        ).faultOf(1),
        isNull,
      );
      expect(
        _resolve(
          {_route(1, 'a.example'): _chain},
          VpnEngine.mihomo,
          verdicts: verdicts,
        ).faultOf(1),
        RouteFault.notCarried,
      );
    });

    test(
      'a socks or http first hop before a vless hop does not go to xray',
      () {
        final second = _oslo;
        final hops = [
          savedServer(
            6,
            'socks',
            protocol: ServerProtocol.socks,
          ).copyWith(rawLink: 'socks5://u:p@socks.example.com:1080#socks'),
          savedServer(
            7,
            'http',
            protocol: ServerProtocol.http,
          ).copyWith(rawLink: 'http://u:p@http.example.com:8080#http'),
        ];
        for (final first in hops) {
          final providers = [
            ProviderWithServers(
              provider: manualProvider,
              servers: [_berlin, second, first],
            ),
          ];
          final chain = RouteTarget.chain([
            RouteHop(serverId: first.id, label: first.name),
            RouteHop(serverId: second.id, label: second.name),
          ]);
          final group = _groupOf({_route(1, 'a.example'): chain});
          final verdicts = stubLinkVerdicts([
            first.rawLink,
            second.rawLink,
            _berlin.rawLink,
          ]);
          ResolvedRoutes on(VpnEngine engine) => resolveRoutes(
            groups: [group],
            providers: providers,
            engine: engine,
            verdicts: verdicts,
          );

          expect(
            on(VpnEngine.xray).faultOf(1),
            RouteFault.notCarried,
            reason: first.name,
          );
          expect(
            on(VpnEngine.xray).targets.chains,
            isEmpty,
            reason: first.name,
          );
          expect(
            on(VpnEngine.mihomo).faultOf(1),
            first.protocol == ServerProtocol.socks
                ? isNull
                : RouteFault.notCarried,
            reason: first.name,
          );

          final links = routeTargetLinks([group], providers);
          expect(
            sessionEngine(
              pool: links.laterHops,
              named: links.named,
              firstHops: links.firstHops,
              laterHops: links.laterHops,
              available: {VpnEngine.xray, VpnEngine.mihomo},
              mode: EngineMode.auto,
              verdicts: verdicts,
            ),
            first.protocol == ServerProtocol.socks
                ? VpnEngine.mihomo
                : VpnEngine.xray,
            reason: first.name,
          );
        }
      },
    );

    test('a vless first hop before a vless hop still goes to xray', () {
      final links = routeTargetLinks([
        _groupOf({_route(1, 'a.example'): _chain}),
      ], _providers);

      expect(
        sessionEngine(
          pool: links.laterHops,
          named: links.named,
          firstHops: links.firstHops,
          laterHops: links.laterHops,
          available: {VpnEngine.xray, VpnEngine.mihomo},
          mode: EngineMode.auto,
          verdicts: _defaultVerdicts,
        ),
        VpnEngine.xray,
      );
      expect(
        _resolve({_route(1, 'a.example'): _chain}, VpnEngine.xray).faultOf(1),
        isNull,
      );
      expect(
        _resolve({
          _route(1, 'a.example'): _chain,
        }, VpnEngine.xray).targets.chains,
        isNotEmpty,
      );
    });

    test('a first hop xray carries alone but not in a chain is not carried '
        'on xray', () {
      final verdicts = verdictsForLinks({
        _berlin.rawLink: linkVerdictResult(
          xray: true,
          xrayLaterHop: false,
          mihomo: true,
          mihomoLaterHop: false,
        ),
        _oslo.rawLink: linkVerdictResult(),
      });

      expect(
        _resolve(
          {_route(1, 'a.example'): _chain},
          VpnEngine.xray,
          verdicts: verdicts,
        ).faultOf(1),
        RouteFault.notCarried,
      );
      expect(
        _resolve(
          {_route(1, 'a.example'): _chain},
          VpnEngine.mihomo,
          verdicts: verdicts,
        ).faultOf(1),
        isNull,
      );
    });

    test('with a hop the engine cannot carry is not carried', () {
      final routes = _resolve({
        _route(1, 'a.example'): const RouteTarget.chain([
          RouteHop(serverId: 1, label: 'berlin'),
          RouteHop(serverId: 4, label: 'hysteria'),
        ]),
      }, VpnEngine.xray);

      expect(routes.faultOf(1), RouteFault.notCarried);
    });
  });

  group('rules that name the same servers', () {
    final servers = [
      _berlin,
      _otherBerlin,
      for (var id = 10; id < 20; id++) savedServer(id, 'n$id'),
    ];
    final providers = [
      ProviderWithServers(provider: manualProvider, servers: servers),
    ];
    final verdicts = stubLinkVerdicts([
      for (final server in servers) server.rawLink,
    ]);
    ResolvedRoutes resolve(
      Map<RoutingRule, RouteTarget?> routes, {
      int? ownerProviderId,
    }) => _resolve(
      routes,
      VpnEngine.xray,
      verdicts: verdicts,
      providers: providers,
      ownerProviderId: ownerProviderId,
    );
    RouteTarget chainOf(List<int> hops) => RouteTarget.chain([
      for (final id in hops) RouteHop(serverId: id, label: 'then $id'),
    ]);

    test('share one chain, under the id of the first of them', () {
      final rules = {
        for (var id = 1; id <= 20; id++)
          _route(id, 'd$id.example'): chainOf([1, 10]),
      };
      final routes = resolve(rules);

      expect(routes.targets.chains.single.id, 'c1');
      expect(routes.targets.chains.single.hops, ['s1', 's10']);
      expect(routes.targetOfRule, {for (var id = 1; id <= 20; id++) id: 'c1'});
      expect(routes.faultOfRule, isEmpty);
      expect(routes.targets.validationError(), isNull);
      expect(resolve(rules).targetOfRule, routes.targetOfRule);
    });

    test('share one group of the servers with that name', () {
      final routes = resolve({
        for (var id = 1; id <= 20; id++)
          _route(id, 'd$id.example'): const RouteTarget.providerName(
            providerId: 1,
            name: 'berlin',
          ),
      }, ownerProviderId: 1);

      expect(routes.targets.groups.single.id, 'n1');
      expect(routes.targets.groups.single.servers, ['s1', 's5']);
      expect(routes.targetOfRule, {for (var id = 1; id <= 20; id++) id: 'n1'});
      expect(routes.faultOfRule, isEmpty);
    });

    test('in another order are another chain', () {
      final routes = resolve({
        _route(1, 'a.example'): chainOf([1, 10]),
        _route(2, 'b.example'): chainOf([10, 1]),
      });

      expect(routes.targetOfRule, {1: 'c1', 2: 'c2'});
    });

    test('still join a chain once the core\'s cap is reached, and a new '
        'chain over it is not carried', () {
      final hops = [
        for (final entry in const [1, 5])
          for (var id = 10; id < 20; id++) [entry, id],
      ];
      final routes = resolve({
        for (final (index, pair) in hops.take(17).indexed)
          _route(index + 1, 'd$index.example'): chainOf(pair),
        _route(18, 'again.example'): chainOf(hops.first),
      });

      expect(routes.targets.chains, hasLength(VpnRouteTargets.maxChains));
      expect(routes.faultOfRule, {17: RouteFault.notCarried});
      expect(routes.targetOfRule[18], 'c1');
      expect(routes.targets.validationError(), isNull);
    });
  });

  group('the rules over what it settled', () {
    const service = RoutingRulesService();

    AssembledRouting assemble(
      Map<RoutingRule, RouteTarget?> routes,
      VpnEngine engine,
    ) {
      final group = _groupOf(routes);
      final prefs = preferences();
      return service.assemble(
        engine: engine,
        platform: RoutingPlatform.desktop,
        plan: RoutingPlan(
          groups: [group],
          dns: const PlannedDns(mode: VpnDnsMode.normal),
          rules: const {},
          catchAll: prefs.catchAll,
        ),
        preferences: prefs,
        routes: resolveRoutes(
          groups: [group],
          providers: _providers,
          engine: engine,
          verdicts: _defaultVerdicts,
        ),
      );
    }

    test('sends matchers of one target as one route of their tier', () {
      final assembled = assemble({
        _route(1, 'a.example'): const RouteTarget.server(
          serverId: 2,
          name: 'oslo',
        ),
        _route(2, 'b.example'): const RouteTarget.server(
          serverId: 2,
          name: 'oslo',
        ),
        _route(3, 'c.example'): _chain,
      }, VpnEngine.mihomo);

      final tier = assembled.routing!.tiers.single;
      expect([for (final route in tier.routes) route.to], ['s2', 'c3']);
      expect(tier.routes.first.match, ['domain:a.example', 'domain:b.example']);
      expect(tier.block, isEmpty);
      expect(assembled.routing!.targets!.chains.single.hops, ['s1', 's2']);
      expect(assembled.routing!.validationError(), isNull);
      expect(assembled.ruleSupport.map((r) => r.support).toSet(), {
        RuleSupportState.supported,
      });
    });

    test('keeps rules of one target in the order others stand in', () {
      const oslo = RouteTarget.server(serverId: 2, name: 'oslo');
      final assembled = assemble({
        _route(1, 'other.example'): _chain,
        _route(2, 'a.example'): oslo,
        _route(3, 'a.example'): _chain,
        _route(4, 'b.example'): _chain,
      }, VpnEngine.xray);

      expect(
        [
          for (final route in assembled.routing!.tiers.single.routes)
            '${route.to}: ${route.match.join(' ')}',
        ],
        [
          'c1: domain:other.example',
          's2: domain:a.example',
          'c1: domain:a.example domain:b.example',
        ],
      );
      expect(assembled.routing!.targets!.chains, hasLength(1));
      expect(assembled.routing!.validationError(), isNull);
    });

    test('sends a missing target as block at the same tier, marked', () {
      final assembled = assemble({
        _route(1, 'a.example'): const RouteTarget.server(
          serverId: null,
          name: 'oslo',
        ),
        routingRule(2, RuleKind.domain, 'b.example', RuleOutcome.proxy): null,
      }, VpnEngine.xray);

      final tier = assembled.routing!.tiers.single;
      expect(tier.block, ['domain:a.example']);
      expect(tier.proxy, ['domain:b.example']);
      expect(tier.direct, isEmpty);
      expect(tier.routes, isEmpty);
      expect(assembled.routing!.targets, isNull);
      expect(assembled.routing!.usesTargets, isFalse);
      expect(
        assembled.ruleSupport.firstWhere((r) => r.ruleId == 1).support,
        RuleSupportState.targetMissing,
      );
    });

    test('sends a target the engine cannot carry as block, marked', () {
      final assembled = assemble({
        _route(1, 'a.example'): const RouteTarget.server(
          serverId: 4,
          name: 'hysteria',
        ),
      }, VpnEngine.xray);

      expect(assembled.routing!.tiers.single.block, ['domain:a.example']);
      expect(assembled.ruleSupport.single.support, RuleSupportState.notCarried);
    });

    test('blocks a route rule that was never resolved', () {
      final group = _groupOf({
        _route(1, 'a.example'): const RouteTarget.server(
          serverId: 2,
          name: 'oslo',
        ),
      });
      final prefs = preferences();
      final assembled = service.assemble(
        engine: VpnEngine.xray,
        platform: RoutingPlatform.desktop,
        plan: RoutingPlan(
          groups: [group],
          dns: const PlannedDns(mode: VpnDnsMode.normal),
          rules: const {},
          catchAll: prefs.catchAll,
        ),
        preferences: prefs,
      );

      expect(assembled.routing!.tiers.single.block, ['domain:a.example']);
    });
  });

  group('the links that choose the engine', () {
    test('preserves hop positions and keeps group members for filtering', () {
      final links = routeTargetLinks([
        _groupOf({
          _route(1, 'a.example'): _chain,
          _route(2, 'b.example'): const RouteTarget.server(
            serverId: 4,
            name: 'hysteria',
          ),
          _route(3, 'c.example'): const RouteTarget.group(
            providerId: 1,
            name: 'Remote',
          ),
        }),
      ], _providers);

      expect(links.named.map((link) => link.name), ['hysteria']);
      expect(links.firstHops.map((link) => link.name), ['berlin']);
      expect(links.laterHops.map((link) => link.name), ['oslo']);
      expect(links.groupMembers.map((link) => link.name), [
        'berlin',
        'oslo',
        'riga',
        'hysteria',
      ]);
    });

    test('chooses the engine that can build the named link as a later hop', () {
      final servers = routeTargetLinks([
        _groupOf({_route(1, 'a.example'): _chain}),
      ], _providers);
      final verdicts = verdictsForLinks({
        _berlin.rawLink: linkVerdictResult(),
        _oslo.rawLink: linkVerdictResult(
          xray: false,
          xrayLaterHop: false,
          mihomo: false,
          mihomoLaterHop: true,
        ),
      });
      expect(
        sessionEngine(
          pool: servers.firstHops,
          named: servers.named,
          firstHops: servers.firstHops,
          laterHops: servers.laterHops,
          available: {VpnEngine.xray, VpnEngine.mihomo},
          mode: EngineMode.auto,
          verdicts: verdicts,
        ),
        VpnEngine.mihomo,
      );
    });
  });
}
