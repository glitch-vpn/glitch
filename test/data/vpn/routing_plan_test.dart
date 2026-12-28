// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/data/db/app_database.dart';
import 'package:glitch/data/db/tables.dart';
import 'package:glitch/data/repositories/rule_repository.dart';
import 'package:glitch/data/repositories/settings_repository.dart';
import 'package:glitch/data/vpn/routing_plan.dart';
import 'package:glitch/data/vpn/routing_rules_service.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart';

import '../../support/fixtures.dart';

const _ownProvider = 1;
const _example = 10;
const _notAVpn = 20;

String _json(List<String> entries) => jsonEncode(entries);

RuleGroupWithRules _user({
  int id = 1,
  int position = 0,
  bool enabled = true,
  bool isDefault = true,
  String? dnsServers,
  String? dnsDirectServers,
  String? dnsHosts,
  String? domainStrategy,
  Set<int>? serverGroupIds,
  List<RoutingRule> rules = const [],
}) => ruleGroupWithRules(
  id: id,
  position: position,
  enabled: enabled,
  isDefault: isDefault,
  serverGroupIds: serverGroupIds,
  dnsServers: dnsServers,
  dnsDirectServers: dnsDirectServers,
  dnsHosts: dnsHosts,
  domainStrategy: domainStrategy,
  rules: rules,
);

RuleGroupWithRules _provider({
  required int id,
  required int providerId,
  int position = 0,
  bool enabled = true,
  String? dnsServers,
  String? dnsDirectServers,
  String? domainStrategy,
  Uri? origin,
  List<RoutingRule> rules = const [],
}) => ruleGroupWithRules(
  id: id,
  provider: true,
  providerId: providerId,
  position: position,
  enabled: enabled,
  dnsServers: dnsServers,
  dnsDirectServers: dnsDirectServers,
  domainStrategy: domainStrategy,
  subscriptionOrigin: origin,
  rules: rules,
);

List<int> _ids(List<RuleGroupWithRules> groups) => [
  for (final group in groups) group.group.id,
];

RoutingPlan _plan(
  List<RuleGroupWithRules> groups, {
  ServerScope scope = const EveryProviderServers({_example}),
  RoutingDepth depth = RoutingDepth.advanced,
  AppPreferences? preferences,
  VpnEngine engine = VpnEngine.xray,
}) => planRouting(
  groups: groups,
  scope: scope,
  depth: depth,
  preferences: preferences ?? _preferences(),
  engine: engine,
);

AppPreferences _preferences({
  StandardDns standardDns = StandardDns.automatic,
  bool fakeIp = true,
}) => preferences(standardDns: standardDns, fakeIp: fakeIp);

/// The tiers the engine receives for [plan], through the assembler.
List<VpnRoutingTier> _tiers(RoutingPlan plan) =>
    const RoutingRulesService()
        .assemble(
          engine: VpnEngine.xray,
          platform: RoutingPlatform.desktop,
          plan: plan,
          preferences: _preferences(),
        )
        .routing!
        .tiers;

void main() {
  group('groups in force', () {
    const poolOfBoth = EveryProviderServers({_example, _notAVpn});
    final user = _user(id: 1, position: 0);
    final example = _provider(id: 2, providerId: _example, position: 1);
    final notAVpn = _provider(id: 3, providerId: _notAVpn, position: 2);
    final groups = [notAVpn, example, user];

    List<int> forced(ServerScope scope, {List<RuleGroupWithRules>? among}) =>
        _ids(groupsInForce(groups: among ?? groups, scope: scope));

    test('a provider\'s group acts on its own provider\'s servers only', () {
      expect(forced(const ProviderServers(_ownProvider)), [1]);
      expect(forced(const ProviderServers(_notAVpn)), [1, 3]);
      expect(forced(const ProviderServers(_example)), [1, 2]);
    });

    test('a user\'s group on All servers acts on every server', () {
      for (final scope in const [
        ProviderServers(_ownProvider),
        ProviderServers(_example),
        poolOfBoth,
      ]) {
        expect(forced(scope, among: [user]), [1]);
      }
    });

    test('a user\'s group acts on a provider in its set', () {
      final chosen = _user(id: 4, isDefault: false, serverGroupIds: {_example});

      expect(forced(const ProviderServers(_example), among: [chosen]), [4]);
    });

    test(
      'a user\'s group acts on the user\'s own servers when they are in its set',
      () {
        final chosen = _user(
          id: 4,
          isDefault: false,
          serverGroupIds: {_ownProvider},
        );

        expect(forced(const ProviderServers(_ownProvider), among: [chosen]), [
          4,
        ]);
        expect(
          forced(const ProviderServers(_example), among: [chosen]),
          isEmpty,
        );
      },
    );

    test('a user\'s group does not act on a provider outside its set', () {
      final chosen = _user(id: 4, isDefault: false, serverGroupIds: {_example});

      expect(forced(const ProviderServers(_notAVpn), among: [chosen]), isEmpty);
      expect(
        forced(const ProviderServers(_ownProvider), among: [chosen]),
        isEmpty,
      );
    });

    test('an empty set acts nowhere, under Auto too', () {
      final nowhere = _user(id: 4, isDefault: false, serverGroupIds: {});

      for (final scope in const [
        ProviderServers(_ownProvider),
        ProviderServers(_example),
        poolOfBoth,
      ]) {
        expect(forced(scope, among: [nowhere]), isEmpty);
      }
    });

    group('under Auto across providers', () {
      test('a group on All servers is in force', () {
        expect(forced(poolOfBoth, among: [user]), [1]);
      });

      test('a set naming every provider of the pool is in force', () {
        final both = _user(
          id: 4,
          isDefault: false,
          serverGroupIds: {_example, _notAVpn, _ownProvider},
        );

        expect(forced(poolOfBoth, among: [both]), [4]);
      });

      test('a set missing one provider of the pool is not', () {
        final one = _user(
          id: 4,
          isDefault: false,
          serverGroupIds: {_example, _ownProvider},
        );

        expect(forced(poolOfBoth, among: [one]), isEmpty);
      });

      test('a provider the pool does not hold is not asked for', () {
        final exampleOnly = _user(
          id: 4,
          isDefault: false,
          serverGroupIds: {_example},
        );

        expect(
          forced(const EveryProviderServers({_example}), among: [exampleOnly]),
          [4],
        );
      });

      test(
        'a provider\'s group is in force only in a pool of its provider',
        () {
          expect(forced(poolOfBoth), [1]);
          expect(forced(const EveryProviderServers({_example})), [1, 2]);
        },
      );
    });

    test('a user\'s set is in force in Standard as in Advanced', () {
      final nowhere = _user(id: 4, isDefault: false, serverGroupIds: {});
      final chosen = _user(id: 5, isDefault: false, serverGroupIds: {_example});
      final among = [user, nowhere, chosen, example, notAVpn];

      for (final depth in RoutingDepth.values) {
        List<int> planned(ServerScope scope) =>
            _ids(_plan(among, scope: scope, depth: depth).groups);

        expect(planned(poolOfBoth), [1], reason: '$depth, a pool of both');
        expect(
          planned(const ProviderServers(_ownProvider)),
          [1],
          reason: '$depth, the user\'s own servers',
        );
        expect(
          planned(const ProviderServers(_example)),
          [1, 5, 2],
          reason: '$depth, Example VPN\'s servers',
        );
      }
    });

    test('a switched-off group is not in force', () {
      final off = _provider(id: 4, providerId: _example, enabled: false);
      expect(
        _ids(
          groupsInForce(
            groups: [user, off],
            scope: const ProviderServers(_example),
          ),
        ),
        [1],
      );
    });

    test('groups are read by position, not by the order they arrive in', () {
      expect(
        _ids(
          groupsInForce(
            groups: [
              _user(id: 1, position: 2),
              _user(id: 2, position: 0, isDefault: false),
            ],
            scope: const EveryProviderServers({_example}),
          ),
        ),
        [2, 1],
      );
    });
  });

  group('DNS', () {
    test('field by field names its group', () {
      final user = _user(
        id: 1,
        position: 1,
        dnsServers: _json(['https://user.example/dns']),
        dnsDirectServers: _json(['https://direct.user.example/dns']),
        domainStrategy: 'asis',
      );
      final linked = _provider(
        id: 2,
        providerId: _example,
        position: 0,
        domainStrategy: 'ipifnonmatch',
        dnsServers: _json(['https://provider.example/dns']),
      );
      final plan = _plan([user, linked]);

      expect(plan.dns.servers, ['https://provider.example/dns']);
      expect(plan.dns.serversFrom, same(linked));
      expect(plan.dns.directServers, ['https://direct.user.example/dns']);
      expect(plan.dns.directServersFrom, same(user));
      expect(plan.dns.domainStrategy, 'ipifnonmatch');
      expect(plan.dns.domainStrategyFrom, same(linked));
    });

    test('a profile that sets only a strategy leaves the user resolvers', () {
      final user = _user(
        position: 1,
        dnsServers: _json(['https://user.example/dns']),
      );
      final linked = _provider(
        id: 2,
        providerId: _example,
        domainStrategy: 'ipondemand',
      );
      final plan = _plan([user, linked]);

      expect(plan.dns.servers, ['https://user.example/dns']);
      expect(plan.dns.serversFrom, same(user));
    });

    test('none set leaves the engine\'s default and names no group', () {
      final plan = _plan([_user()]);

      expect(plan.dns.servers, isEmpty);
      expect(plan.dns.serversFrom, isNull);
      expect(plan.dns.directServersFrom, isNull);
      expect(plan.dns.domainStrategy, '');
      expect(plan.dns.domainStrategyFrom, isNull);
    });

    test('a stored entry holding two lines hands the engine two', () {
      final plan = _plan([
        _user(dnsServers: _json(['1.1.1.1\n8.8.8.8'])),
      ]);

      expect(plan.dns.servers, ['1.1.1.1', '8.8.8.8']);
    });

    test('an address with a comma is handed over whole', () {
      const address = 'https://dns.example/q?tags=a,b';
      for (final group in [
        _user(dnsServers: _json([address])),
        _provider(id: 2, providerId: _example, dnsServers: _json([address])),
      ]) {
        expect(_plan([group]).dns.servers, [address]);
      }
    });

    test('a list the engine cannot read falls through', () {
      final first = _user(id: 1, dnsServers: _json(['dhcp://eth0']));
      final second = _provider(
        id: 2,
        providerId: _example,
        position: 1,
        dnsServers: _json(['https://second.example/dns']),
      );

      expect(_plan([first, second]).dns.servers, [
        'https://second.example/dns',
      ]);
      expect(_plan([first, second]).dns.serversFrom, same(second));
      // mihomo reads what xray cannot, so the first group stands there.
      expect(
        _plan([first, second], engine: VpnEngine.mihomo).dns.serversFrom,
        same(first),
      );
    });

    test('records come from every group of the user\'s own in force, the first '
        'to name a domain deciding it', () {
      final records = jsonEncode({
        'a.example': ['1.2.3.4'],
        'b.example': ['9.9.9.9'],
      });
      final other = _user(
        id: 2,
        isDefault: false,
        dnsHosts: jsonEncode({
          'b.example': ['5.6.7.8'],
        }),
      );
      final defaultGroup = _user(id: 1, position: 1, dnsHosts: records);

      expect(_plan([other, defaultGroup]).dns.hosts, {
        'a.example': ['1.2.3.4'],
        'b.example': ['5.6.7.8'],
      });
      final off = _user(
        id: 3,
        isDefault: false,
        enabled: false,
        dnsHosts: records,
      );
      expect(_plan([off]).dns.hosts, isEmpty);
    });

    test('the default group switched off drops its records', () {
      final off = _user(
        enabled: false,
        dnsHosts: jsonEncode({
          'a.example': ['1.2.3.4'],
        }),
      );

      expect(_plan([off]).dns.hosts, isEmpty);
    });

    test('a provider resolver loses its fragment', () {
      final linked = _provider(
        id: 2,
        providerId: _example,
        dnsServers: _json(['https://r.example/dns#DIRECT']),
      );
      final user = _user(
        position: 1,
        dnsServers: _json(['tcp://user.example#DIRECT']),
      );

      expect(
        _plan([
          linked,
          user,
        ], scope: const ProviderServers(_example)).dns.servers,
        ['https://r.example/dns'],
      );
      expect(
        _plan([user], scope: const ProviderServers(_notAVpn)).dns.servers,
        ['tcp://user.example#DIRECT'],
      );
    });

    test('a provider resolver is held to its subscription origin', () {
      final linked = _provider(
        id: 2,
        providerId: _example,
        origin: Uri.parse('https://sub.example/x'),
        dnsServers: _json([
          'http://plain.example/dns',
          'https://ok.example/dns',
        ]),
      );
      final unknownOrigin = _provider(
        id: 3,
        providerId: _notAVpn,
        dnsServers: _json(['192.168.0.1']),
      );

      expect(_plan([linked]).dns.servers, ['https://ok.example/dns']);
      expect(_plan([unknownOrigin]).dns.servers, isEmpty);
    });

    for (final engine in VpnEngine.values) {
      test('a home resolver in any group of the user\'s own is asked on '
          '${engine.name}', () {
        final typed = _user(
          id: 2,
          isDefault: false,
          dnsServers: _json(['10.8.0.1', 'tcp://192.168.0.1#DIRECT']),
          dnsDirectServers: _json(['192.168.0.1']),
        );
        final dns = _plan([typed], engine: engine).dns;

        expect(dns.servers, ['10.8.0.1', 'tcp://192.168.0.1#DIRECT']);
        expect(dns.directServers, ['192.168.0.1']);
      });
    }

    test('malformed DNS JSON yields empty parts, never a throw', () {
      final broken = _user(
        dnsServers: '{not json',
        dnsDirectServers: '"text"',
        dnsHosts: '[1, 2]',
      );
      final plan = _plan([broken]);

      expect(plan.dns.servers, isEmpty);
      expect(plan.dns.directServers, isEmpty);
      expect(plan.dns.hosts, isEmpty);
    });

    test('mode follows fakeIp and the strategy is empty on mihomo', () {
      final user = _user(domainStrategy: 'ipifnonmatch');

      expect(_plan([user]).dns.domainStrategy, 'ipifnonmatch');
      expect(_plan([user], engine: VpnEngine.mihomo).dns.domainStrategy, '');
      expect(_plan([user]).dns.mode, VpnDnsMode.fakeIp);
      expect(
        _plan([user], preferences: _preferences(fakeIp: false)).dns.mode,
        VpnDnsMode.normal,
      );
    });
  });

  group('Standard DNS', () {
    final user = _user(
      dnsServers: _json(['tls://custom.example']),
      dnsDirectServers: _json(['https://direct.example/dns']),
      domainStrategy: 'ipifnonmatch',
    );
    final example = _provider(
      id: 2,
      providerId: _example,
      position: 1,
      dnsServers: _json(['https://provider.example/dns#DIRECT']),
      dnsDirectServers: _json(['https://provider-direct.example/dns']),
    );

    PlannedDns standard(
      StandardDns choice, {
      ServerScope scope = const ProviderServers(_example),
    }) =>
        _plan(
          [user, example],
          scope: scope,
          depth: RoutingDepth.standard,
          preferences: _preferences(standardDns: choice),
        ).dns;

    test('each of the seven choices', () {
      expect(standard(StandardDns.automatic).servers, isEmpty);
      expect(standard(StandardDns.automatic).serversFrom, isNull);
      expect(standard(StandardDns.provider).servers, [
        'https://provider.example/dns',
      ]);
      expect(standard(StandardDns.provider).serversFrom, same(example));
      expect(standard(StandardDns.cloudflare).servers, ['1.1.1.1']);
      expect(standard(StandardDns.quad9).servers, ['9.9.9.9']);
      expect(standard(StandardDns.adguard).servers, ['94.140.14.14']);
      expect(standard(StandardDns.google).servers, ['8.8.8.8']);
      expect(standard(StandardDns.custom).servers, ['tls://custom.example']);
      expect(standard(StandardDns.custom).serversFrom, same(user));
    });

    test('Custom reads the default group whether or not it is switched on', () {
      final off = _user(
        enabled: false,
        dnsServers: _json(['tls://custom.example']),
      );

      final dns =
          _plan(
            [off, example],
            scope: const ProviderServers(_example),
            depth: RoutingDepth.standard,
            preferences: _preferences(standardDns: StandardDns.custom),
          ).dns;

      expect(dns.servers, ['tls://custom.example']);
      expect(dns.serversFrom, same(off));
    });

    test('Provider under Auto is asked where the pool is that provider\'s', () {
      List<String> under(Set<int> pooled) =>
          standard(
            StandardDns.provider,
            scope: EveryProviderServers(pooled),
          ).servers;

      expect(under({_example}), ['https://provider.example/dns']);
      expect(under({_example, _notAVpn}), isEmpty);
      expect(under({}), isEmpty);
    });

    test('direct servers and strategy come from the default group', () {
      final dns = standard(StandardDns.cloudflare);

      expect(dns.directServers, ['https://direct.example/dns']);
      expect(dns.directServersFrom, same(user));
      expect(dns.domainStrategy, 'ipifnonmatch');
    });

    test('Provider reads the provider\'s direct servers first', () {
      final dns = standard(StandardDns.provider);

      expect(dns.directServers, ['https://provider-direct.example/dns']);
      expect(dns.directServersFrom, same(example));
    });
  });

  group('rules', () {
    test('a matcher a higher group decides is gone lower', () {
      final high = _user(
        id: 1,
        position: 0,
        rules: [
          routingRule(1, RuleKind.domain, 'a.example', RuleOutcome.direct),
        ],
      );
      final low = _provider(
        id: 2,
        providerId: _example,
        position: 1,
        rules: [
          routingRule(2, RuleKind.domain, 'A.example.', RuleOutcome.reject),
          routingRule(3, RuleKind.domain, 'b.example', RuleOutcome.proxy),
        ],
      );
      final plan = _plan([low, high]);

      expect(plan.rules[RuleOutcome.direct]!.single.from, same(high));
      expect(plan.rules[RuleOutcome.reject], isEmpty);
      expect(plan.rules[RuleOutcome.proxy]!.single.from, same(low));
    });

    test('a rule that cannot act is not listed', () {
      final group = _user(
        id: 1,
        position: 0,
        rules: [
          routingRule(1, RuleKind.ip, '010.0.0.0/8', RuleOutcome.reject),
          routingRule(2, RuleKind.keyword, 'domain:x', RuleOutcome.reject),
          routingRule(3, RuleKind.regexp, r'^(?!a).*', RuleOutcome.reject),
        ],
      );

      expect(
        _plan([group]).rules[RuleOutcome.reject]!.map((rule) => rule.rule.id),
        [3],
      );
    });

    test('process rules merge block>direct>proxy', () {
      final high = _user(
        id: 1,
        position: 0,
        rules: [routingRule(1, RuleKind.process, 'x.exe', RuleOutcome.proxy)],
      );
      final low = _provider(
        id: 2,
        providerId: _example,
        position: 1,
        rules: [routingRule(2, RuleKind.process, 'x.exe', RuleOutcome.reject)],
      );
      final plan = _plan([high, low]);

      expect(plan.rules[RuleOutcome.reject]!.single.from, same(low));
      expect(plan.rules[RuleOutcome.proxy], isEmpty);
    });

    test('a matcher one group names twice goes by the stronger outcome', () {
      RuleOutcome? decided(List<RuleOutcome> outcomes) {
        final plan = _plan([
          _provider(
            id: 2,
            providerId: _example,
            position: 1,
            rules: [
              for (final (index, outcome) in outcomes.indexed)
                routingRule(index + 1, RuleKind.domain, 'a.example', outcome),
            ],
          ),
        ]);
        return plan.rules.entries
            .singleWhere((entry) => entry.value.isNotEmpty)
            .key;
      }

      expect(
        decided([RuleOutcome.proxy, RuleOutcome.route]),
        RuleOutcome.route,
      );
      expect(
        decided([RuleOutcome.route, RuleOutcome.direct]),
        RuleOutcome.direct,
      );
    });

    test('an app is decided by the first rule naming it', () {
      final high = _user(
        id: 1,
        position: 0,
        rules: [routingRule(1, RuleKind.app, 'a.b', RuleOutcome.proxy)],
      );
      final low = _provider(
        id: 2,
        providerId: _example,
        position: 1,
        rules: [routingRule(2, RuleKind.app, 'a.b', RuleOutcome.reject)],
      );
      final plan = _plan([high, low]);

      expect(plan.rules[RuleOutcome.proxy]!.single.from, same(high));
      expect(plan.rules[RuleOutcome.reject], isEmpty);
    });

    test('lists a provider\'s app only where its rule acts', () {
      List<int> through(CatchAll catchAll) => [
        for (final planned
            in _plan([
              _user(
                id: 1,
                position: 0,
                rules: [
                  routingRule(1, RuleKind.domain, 'a.org', RuleOutcome.proxy),
                ],
              ),
              _provider(
                id: 2,
                providerId: _example,
                position: 1,
                rules: [routingRule(2, RuleKind.app, 'a.b', RuleOutcome.proxy)],
              ),
            ], preferences: preferences(catchAll: catchAll)).rules[RuleOutcome
                .proxy]!)
          planned.rule.id,
      ];

      expect(through(CatchAll.proxyAll), [1, 2]);
      expect(through(CatchAll.directAll), [1]);
    });

    test('the engine receives one tier per group in force, in order', () {
      final high = _user(
        id: 1,
        position: 0,
        rules: [
          routingRule(1, RuleKind.domain, 'u.example', RuleOutcome.proxy),
        ],
      );
      final low = _provider(
        id: 2,
        providerId: _example,
        position: 1,
        rules: [
          routingRule(2, RuleKind.domain, 'p.example', RuleOutcome.direct),
        ],
      );
      const scope = ProviderServers(_example);
      final tiers = _tiers(_plan([low, high], scope: scope));

      expect(tiers[0].proxy, ['domain:u.example']);
      expect(tiers[1].direct, ['domain:p.example']);
    });

    test('Catch All is the preference', () {
      final plan = _plan([
        _user(),
      ], preferences: preferences(catchAll: CatchAll.directAll));

      expect(plan.catchAll, CatchAll.directAll);
    });
  });
}
