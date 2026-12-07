// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/data/db/app_database.dart' show RoutingRule;
import 'package:glitch_vpn/data/db/tables.dart';
import 'package:glitch_vpn/data/repositories/config_repository.dart';
import 'package:glitch_vpn/data/repositories/route_target.dart';
import 'package:glitch_vpn/data/repositories/rule_repository.dart';
import 'package:glitch_vpn/data/sources/parsed_server.dart';
import 'package:glitch_vpn/data/vpn/route_targets.dart';
import 'package:glitch_vpn/data/vpn/routing_plan.dart';
import 'package:glitch_vpn/data/vpn/routing_rules_service.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart';

import '../../support/fixtures.dart';

final _berlin = savedServer(1, 'berlin', providerId: 1);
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

ResolvedRoutes _resolve(
  Map<RoutingRule, RouteTarget?> routes,
  VpnEngine engine,
) => resolveRoutes(
  groups: [_groupOf(routes)],
  providers: _providers,
  engine: engine,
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
    test('is every server of the provider with that name', () {
      final twin = savedServer(5, 'berlin', providerId: 1);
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
            servers: [_berlin, twin, _oslo],
          ),
        ],
        engine: VpnEngine.xray,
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
      );

      expect(routes.faultOf(1), RouteFault.missing);
    });

    test('is looked up among the servers of its own provider only', () {
      const named = RouteTarget.providerName(providerId: 1, name: 'berlin');
      for (final owner in <int?>[null, 2]) {
        final routes = resolveRoutes(
          groups: [
            _groupOf({_route(1, 'a.example'): named}, ownerProviderId: owner),
          ],
          providers: _providers,
          engine: VpnEngine.xray,
        );

        expect(routes.faultOf(1), RouteFault.missing, reason: '$owner');
        expect(routes.targets.isEmpty, isTrue);
      }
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
      );

      expect(resolve(VpnEngine.xray).faultOf(1), RouteFault.notCarried);
      expect(resolve(VpnEngine.mihomo).faultOf(1), isNull);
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
        scope: const EveryProviderServers({}),
        preferences: prefs,
        routes: resolveRoutes(
          groups: [group],
          providers: _providers,
          engine: engine,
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
        scope: const EveryProviderServers({}),
        preferences: prefs,
      );

      expect(assembled.routing!.tiers.single.block, ['domain:a.example']);
    });
  });

  group('the links that choose the engine', () {
    test('are the servers a rule names and the hops of a chain', () {
      final links = namedServerLinks([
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

      expect(links.map((l) => l.name), ['berlin', 'oslo', 'hysteria']);
    });
  });
}
