// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

// Conformance with docs/providers/routing.md in glitch-vpn/docs, section by
// section. Group names are the page's headings and test names quote or
// paraphrase its sentences. What subscription_page_conformance_test.dart already
// holds for the `routing` and `routing-enable` headers is repeated only where
// this page says more.
//
// The page is the specification: a test the app fails keeps asserting the page
// and is skipped with the card that tracks the difference.
//
// Not held at the data layer, and where it is held instead:
// - The engine's own matching: label boundaries of `domain:` and `full:`,
//   regular expressions, what `geoip:` and `geosite:` entries resolve to, and
//   reject beating direct beating proxy across a tier. The core owns them
//   (`docs/map/vpn.md`); the data layer's share, one list per outcome in one
//   tier, is held here.
// - That routing reaches the engine when a connection starts, that a change of
//   applications waits for the next connection, and that AmneziaWG ignores DNS
//   beyond one plain resolver: connect and the core.
// - That `tls://` works on mihomo and not on xray: the engine judges an entry.
// - The named settings screens: how a group is drawn, the unsupported mark, the
//   switch and the consent switch. Their stored side is held here.
// - Advice to providers: name a resolver by IP, leave `domainStrategy` at
//   `asis`, check tags against the exact file.

import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/result.dart';
import 'package:glitch/data/db/app_database.dart';
import 'package:glitch/data/db/tables.dart';
import 'package:glitch/data/net/address_policy.dart';
import 'package:glitch/data/repositories/repository_failure.dart';
import 'package:glitch/data/repositories/rule_repository.dart';
import 'package:glitch/data/repositories/settings_repository.dart';
import 'package:glitch/data/net/subscription_client.dart';
import 'package:glitch/data/sources/import_link.dart';
import 'package:glitch/data/sources/routing_delivery.dart';
import 'package:glitch/data/sources/routing_link_import.dart';
import 'package:glitch/data/sources/routing_profile.dart';
import 'package:glitch/data/sources/rule_content.dart';
import 'package:glitch/data/sources/rule_values.dart';
import 'package:glitch/data/vpn/route_targets.dart';
import 'package:glitch/data/vpn/routing_plan.dart';
import 'package:glitch/data/vpn/routing_rules_service.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart';

import '../support/fake_transport.dart';
import '../support/link_verdicts.dart';
import '../support/results.dart';
import '../support/routing_fixtures.dart';
import '../support/scripted_server.dart';
import '../support/subscription_harness.dart';

const _vless =
    'vless://11111111-1111-1111-1111-111111111111@one.example.com:443#One';

const _publicSubscription = 'https://sub.example.com/token';

/// The page's own example, verbatim.
const _pageProfile = '''
{
  "name": "example-rules",
  "geoip": "https://example.com/geo/geoip.dat",
  "geosite": "https://example.com/geo/geosite.dat",
  "domainStrategy": "ipifnonmatch",
  "dns": {
    "servers": ["https://cloudflare-dns.com/dns-query"],
    "directServers": ["77.88.8.8"]
  },
  "reject": ["geosite:category-ads-all"],
  "direct": ["geosite:category-ru", "geoip:ru", "app:com.my.bank"],
  "proxy": ["example.com", "process:Discord.exe"]
}
''';

/// The page's "Other formats accepted" example, verbatim.
const _pageLegacyProfile = '''
{
  "Name": "example-rules",
  "Geoipurl": "https://example.com/geo/geoip.dat",
  "Geositeurl": "https://example.com/geo/geosite.dat",
  "DomainStrategy": "IPIfNonMatch",
  "RemoteDNSDomain": "https://cloudflare-dns.com/dns-query",
  "RemoteDNSIP": "1.1.1.1",
  "DomesticDNSIP": "77.88.8.8",
  "DnsHosts": { "cloudflare-dns.com": "1.1.1.1" },
  "BlockSites": ["geosite:category-ads-all"],
  "BlockIp": [],
  "DirectSites": ["geosite:category-ru"],
  "DirectIp": ["geoip:ru"],
  "ProxySites": ["example.com"],
  "ProxyIp": [],
  "GlobalProxy": "true",
  "FakeDNS": "false",
  "LastUpdated": "1790951622"
}
''';

/// The example under "Send sites through a named server", verbatim.
const _pageRoutes = '''
{
  "routes": [
    { "server": "🇳🇱 Amsterdam", "match": ["geosite:netflix", "example.nl"] },
    { "chain": ["🇩🇪 Berlin", "🇳🇱 Amsterdam"], "match": ["domain:example.org"] }
  ]
}
''';

String _profile({
  String? name = 'provider-rules',
  List<String> direct = const ['example.com'],
  List<String> reject = const [],
  List<String> proxy = const [],
  String? geoip,
  String? geosite,
  String? domainStrategy,
  List<String>? servers,
  List<String>? directServers,
}) => jsonEncode({
  if (name != null) 'name': name,
  if (geoip != null) 'geoip': geoip,
  if (geosite != null) 'geosite': geosite,
  if (domainStrategy != null) 'domainStrategy': domainStrategy,
  if (servers != null || directServers != null)
    'dns': {
      if (servers != null) 'servers': servers,
      if (directServers != null) 'directServers': directServers,
    },
  if (reject.isNotEmpty) 'reject': reject,
  if (direct.isNotEmpty) 'direct': direct,
  if (proxy.isNotEmpty) 'proxy': proxy,
});

RuleGroupContent _parsed(String json) => valueOf(parseRoutingProfile(json));

List<String> _decoded(String? encoded) =>
    (jsonDecode(encoded!) as List).cast<String>();

/// The ways the page names the user's own network, each written as a host.
const _localHosts = [
  '127.0.0.1',
  '10.1.2.3',
  '172.16.0.1',
  '172.31.255.254',
  '192.168.1.10',
  '169.254.1.1',
  '100.64.0.1',
  '[::1]',
  '[fe80::1]',
  '[fd00::1]',
  'localhost',
  'printer.localhost',
  'nas.local',
  '2130706433',
  '0177.0.0.1',
];

/// Plans and assembles a session in Advanced on the servers of the provider of
/// the first provider group in [groups], read in the order given; with none, on
/// Auto across providers.
AssembledRouting _assembleOnProvider({
  required VpnEngine engine,
  required RoutingPlatform platform,
  List<RuleGroupWithRules> groups = const [],
  required AppPreferences preferences,
}) {
  final provider = groups.where((group) => group.group.providerId != null);
  final ServerScope scope =
      provider.isEmpty
          ? const EveryProviderServers({})
          : ProviderServers(provider.first.group.providerId!);
  final ordered = [
    for (final (index, group) in groups.indexed)
      RuleGroupWithRules(
        group: group.group.copyWith(position: index),
        rules: group.rules,
        providerName: group.providerName,
        subscriptionOrigin: group.subscriptionOrigin,
      ),
  ];
  return const RoutingRulesService().assemble(
    engine: engine,
    platform: platform,
    plan: planRouting(
      groups: ordered,
      scope: scope,
      depth: RoutingDepth.advanced,
      preferences: preferences,
      engine: engine,
    ),
    scope: scope,
    preferences: preferences,
  );
}

void main() {
  final harness = SubscriptionHarness();

  Future<void> serve(
    int id,
    String body, {
    Map<String, String> headers = const {},
  }) async {
    harness.server.script(ScriptedResponse.text(200, body, headers: headers));
    valueOf(await harness.refresher().refresh(id));
  }

  /// Carries [carrier] on a `routing` header.
  Future<void> deliver(int id, String carrier, {String body = _vless}) =>
      serve(id, body, headers: {'routing': carrier});

  Future<void> deliverProfile(int id, String json) =>
      deliver(id, routingProfile(json));

  Future<RuleGroupWithRules?> groupOf(int id) async {
    for (final group in await harness.rules.loadGroups()) {
      if (group.group.providerId == id) return group;
    }
    return null;
  }

  Future<RuleGroupWithRules> userGroup() async =>
      (await harness.rules.loadGroups()).singleWhere(
        (group) => group.group.providerId == null,
      );

  Set<(RuleKind, String, RuleOutcome)> rulesOf(RuleGroupWithRules? group) => {
    for (final rule in group?.rules ?? const <RoutingRule>[])
      (rule.kind, rule.value, rule.outcome),
  };

  Set<(String, RuleOutcome)> appRulesOf(RuleGroupWithRules? group) => {
    for (final (kind, value, outcome) in rulesOf(group))
      if (kind == RuleKind.app) (value, outcome),
  };

  var publicSubscriptions = 0;

  /// A subscription on a public host, refreshed over [responses] in order. The
  /// last answers every later call, so a test that must not see a second fetch
  /// reads `calls`.
  Future<(int, FakeSubscriptionTransport)> refreshPublic(
    List<FetchResponse> responses,
  ) async {
    final id = await harness.create(
      Uri.parse('$_publicSubscription${publicSubscriptions++}'),
    );
    final transport = FakeSubscriptionTransport(responses);
    valueOf(await harness.refresher(over: transport).refresh(id));
    return (id, transport);
  }

  Future<(int, FakeSubscriptionTransport)> deliverPublic(String json) =>
      refreshPublic([
        fetchResponse(
          200,
          body: _vless,
          headers: {'routing': routingProfile(json)},
        ),
      ]);

  Future<(int, FakeSubscriptionTransport)> autoroutingPublic(
    String address, {
    String? profile,
  }) => refreshPublic([
    fetchResponse(
      200,
      body: _vless,
      headers: {'routing': 'glitch://autorouting/add/$address'},
    ),
    fetchResponse(200, body: profile ?? _profile()),
  ]);

  group('Send sites through a named server', () {
    test('routes sends what match lists through a server or a chain', () {
      final rules = valueOf(readProviderProfile(_pageRoutes)).rules;

      expect(rules.map((rule) => rule.value), [
        'netflix',
        'example.nl',
        'example.org',
      ]);
      expect(rules.map((rule) => rule.outcome).toSet(), {RuleOutcome.route});
      expect(rules.first.routeNames, ['🇳🇱 Amsterdam']);
      expect(rules.last.routeNames, ['🇩🇪 Berlin', '🇳🇱 Amsterdam']);
    });

    test('only servers of this subscription count, and a name holds when its '
        'server changes', () async {
      String body(String host) => [
        'vless://11111111-1111-1111-1111-111111111111@$host:443'
            '?security=tls#${Uri.encodeComponent('🇳🇱 Amsterdam')}',
        'vless://11111111-1111-1111-1111-111111111111@berlin.example.com:443'
            '?security=tls#${Uri.encodeComponent('🇩🇪 Berlin')}',
      ].join('\n');
      Future<ResolvedRoutes> resolved(int id) async {
        final providers = await harness.configs.loadProviders();
        return resolveRoutes(
          groups: [(await groupOf(id))!],
          providers: providers,
          engine: VpnEngine.xray,
          verdicts: stubLinkVerdicts([
            for (final entry in providers)
              for (final server in entry.servers) server.rawLink,
          ]),
        );
      }

      Future<List<String>> hostsOf(int id) async => [
        for (final server in (await resolved(id)).targets.servers)
          Uri.parse(server.link).host,
      ];

      final other = await harness.create(harness.server.url('/other'));
      await serve(other, body('other.example.com'));
      final id = await harness.create();
      await deliver(
        id,
        routingProfile(_pageRoutes),
        body: body('one.example.com'),
      );
      expect(await hostsOf(id), ['one.example.com', 'berlin.example.com']);
      expect((await resolved(id)).faultOfRule, isEmpty);

      await serve(id, body('two.example.com'));
      expect(await hostsOf(id), ['two.example.com', 'berlin.example.com']);

      await serve(id, _vless);
      expect((await resolved(id)).faultOfRule.values.toSet(), {
        RouteFault.missing,
      });
    });

    test('a mistake in the form of routes refuses the whole profile, and the '
        'previous one stays', () async {
      final broken = jsonEncode({
        'proxy': ['example.com'],
        'routes': [
          {
            'chain': ['🇩🇪 Berlin'],
            'match': ['example.org'],
          },
        ],
      });

      final id = await harness.create();
      await deliverProfile(id, _pageRoutes);
      await deliverProfile(id, broken);

      final rules = (await groupOf(id))!.rules;
      expect(rules.map((rule) => rule.value), [
        'netflix',
        'example.nl',
        'example.org',
      ]);
    });

    test('match takes no app: and no process: entry', () {
      final content = valueOf(
        readProviderProfile(
          jsonEncode({
            'routes': [
              {
                'server': 'Berlin',
                'match': ['example.org', 'app:com.example', 'process:a.exe'],
              },
            ],
          }),
        ),
      );

      expect(content.rules.single.value, 'example.org');
      expect(content.droppedEntryCount, 2);
    });
  });

  group('Routing profiles', () {
    test('a delivered profile is a named group the user can switch off and '
        'edit', () async {
      final id = await harness.create();
      await deliverProfile(id, _profile(name: 'Rules'));
      final group = (await groupOf(id))!;

      expect(group.label, 'Rules');
      expect(group.rules, isNotEmpty);

      final rule = group.rules.first;
      valueOf(
        await harness.rules.addRule(
          groupId: group.group.id,
          kind: RuleKind.domain,
          value: 'user.example',
          outcome: RuleOutcome.proxy,
        ),
      );
      valueOf(await harness.rules.updateRule(rule.id, value: 'other.test'));
      valueOf(await harness.rules.deleteRule(rule.id));

      valueOf(await harness.rules.setGroupEnabled(group.group.id, false));
      expect((await groupOf(id))!.group.enabled, isFalse);
    });

    test('a provider\'s group is read only from its own subscription: '
        'profiles never combine across providers', () async {
      final first = await harness.create();
      final second = await harness.create(harness.server.url('/second'));
      await deliverProfile(first, _profile(direct: ['first.example']));
      await deliverProfile(second, _profile(direct: ['second.example']));

      expect(rulesOf(await groupOf(first)), {
        (RuleKind.domain, 'first.example', RuleOutcome.direct),
      });
      expect(rulesOf(await groupOf(second)), {
        (RuleKind.domain, 'second.example', RuleOutcome.direct),
      });

      // The connect hands the assembler the connected provider's group alone.
      final assembled = _assembleOnProvider(
        engine: VpnEngine.xray,
        platform: RoutingPlatform.desktop,
        groups: [(await groupOf(second))!],
        preferences: await harness.settings.read(),
      );
      expect(assembled.routing!.tiers.expand((tier) => tier.direct), [
        'domain:second.example',
      ]);
    });
  });

  group('How a profile reaches the client', () {
    test('the routing header carries base64 of the JSON, or a link', () async {
      final profile = _profile(direct: ['carried.example']);
      for (final carrier in [
        routingProfile(profile),
        'glitch://routing/add/${routingProfile(profile)}',
      ]) {
        final id = await harness.create(
          harness.server.url('/${carrier.hashCode}'),
        );
        await deliver(id, carrier);

        expect(rulesOf(await groupOf(id)), {
          (RuleKind.domain, 'carried.example', RuleOutcome.direct),
        }, reason: carrier);
      }
    });

    test('the page\'s base64 header example delivers example-rules', () async {
      final id = await harness.create();
      await deliver(id, nativeRoutingBase64);

      final group = (await groupOf(id))!;
      expect(group.label, 'example-rules');
      expect(rulesOf(group), {
        (RuleKind.geosite, 'category-ru', RuleOutcome.direct),
        (RuleKind.geoip, 'ru', RuleOutcome.direct),
      });
    });

    test('a line in the subscription body carries the link form', () async {
      final id = await harness.create();
      final link =
          'glitch://routing/add/'
          '${routingProfile(_profile(direct: ['body.example']))}';
      await serve(id, '# routing: $link\n$_vless');

      expect(rulesOf(await groupOf(id)), {
        (RuleKind.domain, 'body.example', RuleOutcome.direct),
      });
    });

    test('a line in the subscription body carries the profile, base64 of it, '
        'a link, or off', () async {
      final json = _profile(direct: ['body.example']);
      final id = await harness.create();

      for (final carrier in [
        json,
        routingProfile(json),
        'glitch://routing/add/${routingProfile(json)}',
      ]) {
        await serve(id, '#routing: $carrier\n$_vless');
        expect(rulesOf(await groupOf(id)), {
          (RuleKind.domain, 'body.example', RuleOutcome.direct),
        }, reason: carrier);

        await serve(id, '#routing: off\n$_vless');
        expect(
          rulesOf(await groupOf(id)),
          isEmpty,
          reason: 'off after $carrier',
        );
      }
    });

    test(
      'a deep link the user opens attaches nothing to a subscription',
      () async {
        final link = 'glitch://routing/add/${routingProfile(_profile())}';

        expect(await readImportedLink(link), isA<ImportedRoutingProfile>());
        expect(await harness.rules.loadGroups(), hasLength(1));
        expect(
          (await harness.rules.loadGroups()).single.group.providerId,
          isNull,
        );
      },
    );

    test(
      'a profile whose name matches one already attached replaces it, and '
      'so does any other: a later profile replaces whatever its name',
      () async {
        final id = await harness.create();
        await deliverProfile(
          id,
          _profile(name: 'first', direct: ['first.example']),
        );
        final firstGroup = (await groupOf(id))!.group.id;

        await deliverProfile(
          id,
          _profile(name: 'first', direct: ['same-name.example']),
        );
        expect(rulesOf(await groupOf(id)), {
          (RuleKind.domain, 'same-name.example', RuleOutcome.direct),
        });

        await deliverProfile(
          id,
          _profile(name: 'second', direct: ['other-name.example']),
        );
        final group = (await groupOf(id))!;
        expect(group.label, 'second');
        expect(rulesOf(group), {
          (RuleKind.domain, 'other-name.example', RuleOutcome.direct),
        });
        expect(group.group.id, firstGroup);
        expect(
          (await harness.rules.loadGroups()).where(
            (g) => g.group.providerId == id,
          ),
          hasLength(1),
        );
      },
    );
  });

  group('Withdrawing your rules', () {
    Future<int> withDeliveredGroup() async {
      final id = await harness.create();
      await deliverProfile(
        id,
        _profile(
          geoip: 'https://example.com/geo/geoip.dat',
          geosite: 'https://example.com/geo/geosite.dat',
          domainStrategy: 'ipifnonmatch',
          servers: ['https://cloudflare-dns.com/dns-query'],
          directServers: ['77.88.8.8'],
        ),
      );
      final group = (await groupOf(id))!.group;
      expect(group.geoipUrl, isNotNull);
      expect(group.dnsServers, isNotNull);
      return id;
    }

    for (final (header, value) in const [
      ('routing', 'off'),
      ('routing-enable', '0'),
    ]) {
      test('$header: $value empties the group: the rules, the geo addresses, '
          'the resolvers and the domain strategy', () async {
        final id = await withDeliveredGroup();
        await serve(id, _vless, headers: {header: value});

        final group = (await groupOf(id))!;
        expect(group.rules, isEmpty);
        expect(group.group.geoipUrl, isNull);
        expect(group.group.geositeUrl, isNull);
        expect(group.group.domainStrategy, isNull);
        expect(group.group.dnsServers, isNull);
        expect(group.group.dnsDirectServers, isNull);
      });
    }

    test('the group stays, and so does the user\'s switch on it, so '
        're-delivering lands in the state they left it in', () async {
      final id = await withDeliveredGroup();
      final groupId = (await groupOf(id))!.group.id;
      valueOf(await harness.rules.setGroupEnabled(groupId, false));

      await serve(id, _vless, headers: const {'routing': 'off'});
      final withdrawn = (await groupOf(id))!;
      expect(withdrawn.group.id, groupId);
      expect(withdrawn.group.enabled, isFalse);

      await deliverProfile(id, _profile(direct: ['again.example']));
      expect((await groupOf(id))!.group.enabled, isFalse);

      valueOf(await harness.rules.setGroupEnabled(groupId, true));
      await deliverProfile(id, _profile(direct: ['again.example']));
      final restored = (await groupOf(id))!;
      expect(restored.group.id, groupId);
      expect(restored.group.enabled, isTrue);
      expect(rulesOf(restored), {
        (RuleKind.domain, 'again.example', RuleOutcome.direct),
      });
    });

    test(
      'sending no routing at all leaves the last profile standing',
      () async {
        final id = await withDeliveredGroup();
        final before = rulesOf(await groupOf(id));

        await serve(id, _vless);
        await serve(id, _vless, headers: const {'routing-enable': 'maybe'});

        expect(rulesOf(await groupOf(id)), before);
        expect((await groupOf(id))!.group.geoipUrl, isNotNull);
      },
    );
  });

  group('Serving the profile from its own address', () {
    Future<(int, ScriptedServer)> subscriptionNaming() async {
      final profiles = await harness.extraServer();
      final id = await harness.create();
      return (id, profiles);
    }

    test('the client fetches that address once per refresh and reads the '
        'reply as a profile', () async {
      final (id, profiles) = await subscriptionNaming();
      final address = profiles.url('/rules.json');
      profiles.script(
        ScriptedResponse.text(200, _profile(direct: ['fetched.example'])),
      );
      await deliver(id, 'glitch://autorouting/add/$address');

      expect(profiles.requests, hasLength(1));
      expect(rulesOf(await groupOf(id)), {
        (RuleKind.domain, 'fetched.example', RuleOutcome.direct),
      });

      profiles.script(
        ScriptedResponse.text(200, _profile(direct: ['second.example'])),
      );
      await deliver(id, 'glitch://autorouting/add/$address');
      expect(profiles.requests, hasLength(2));
      expect(rulesOf(await groupOf(id)), {
        (RuleKind.domain, 'second.example', RuleOutcome.direct),
      });
    });

    test('http or https only: any other scheme is skipped and the '
        'subscription still loads', () async {
      for (final address in [
        'file:///etc/rules.json',
        'ftp://example.com/rules.json',
        'data:application/json,{}',
      ]) {
        final (id, transport) = await autoroutingPublic(address);

        expect(transport.calls, hasLength(1), reason: address);
        expect(await groupOf(id), isNull, reason: address);
        expect(await harness.serversOf(id), hasLength(1), reason: address);
      }
    });

    test('an https subscription cannot name an http address', () async {
      final (id, transport) = await autoroutingPublic(
        'http://rules.example.com/rules.json',
      );

      expect(transport.calls, hasLength(1));
      expect(await groupOf(id), isNull);
      expect(await harness.serversOf(id), hasLength(1));
    });

    test('an http subscription may name an http address', () async {
      final (id, profiles) = await subscriptionNaming();
      profiles.script(ScriptedResponse.text(200, _profile()));
      await deliver(id, 'glitch://autorouting/add/${profiles.url()}');

      expect(profiles.requests, hasLength(1));
      expect(await groupOf(id), isNotNull);
    });

    test('one hop: a fetched body naming another autorouting address is not '
        'followed', () async {
      final (id, profiles) = await subscriptionNaming();
      final next = await harness.extraServer();
      next.script(ScriptedResponse.text(200, _profile()));
      profiles.script(
        ScriptedResponse.text(
          200,
          'glitch://autorouting/add/${next.url('/second')}',
        ),
      );
      await deliver(id, 'glitch://autorouting/add/${profiles.url()}');

      expect(profiles.requests, hasLength(1));
      expect(next.requests, isEmpty);
      expect(await groupOf(id), isNull);
    });

    for (final host in _localHosts) {
      test('not the user\'s own network: an https subscription naming '
          'https://$host is skipped', () async {
        final (id, transport) = await autoroutingPublic('https://$host/r');

        expect(transport.calls, hasLength(1));
        expect(await groupOf(id), isNull);
        expect(await harness.serversOf(id), hasLength(1));
      });
    }

    test('a subscription served from a LAN address may name LAN addresses '
        'freely', () async {
      final (id, profiles) = await subscriptionNaming();
      profiles.script(ScriptedResponse.text(200, _profile()));
      await deliver(id, 'glitch://autorouting/add/${profiles.url()}');

      expect(profiles.url().host, '127.0.0.1');
      expect(await groupOf(id), isNotNull);
    });

    test('no redirect in the chain may leave TLS or enter the user\'s '
        'network', () {
      final origin = Uri.parse('https://rules.example.com/rules.json');

      expect(
        redirectTarget(
          origin: origin,
          from: origin,
          location: 'http://rules.example.com/rules.json',
        ),
        isNull,
      );
      for (final host in _localHosts) {
        expect(
          redirectTarget(
            origin: origin,
            from: origin,
            location: 'https://$host/r',
          ),
          isNull,
          reason: host,
        );
      }
    });

    test('the address is kept to show and for a 304, and each response '
        'replaces it', () async {
      final (id, profiles) = await subscriptionNaming();
      final address = profiles.url('/rules.json').toString();
      profiles.script(ScriptedResponse.text(200, _profile()));
      harness.server.script(
        ScriptedResponse.text(
          200,
          _vless,
          headers: {
            'routing': 'glitch://autorouting/add/$address',
            'etag': '"v1"',
          },
        ),
      );
      valueOf(await harness.refresher().refresh(id));
      expect((await harness.rowOf(id)).autoroutingUrl, address);

      // A 304 reads no headers; the address comes from the row and is dialled.
      profiles.script(
        ScriptedResponse.text(200, _profile(direct: ['changed.example'])),
      );
      harness.server.script(ScriptedResponse.empty(304));
      valueOf(await harness.refresher().refresh(id));
      expect(profiles.requests, hasLength(2));
      expect(rulesOf(await groupOf(id)), {
        (RuleKind.domain, 'changed.example', RuleOutcome.direct),
      });
      expect((await harness.rowOf(id)).autoroutingUrl, address);

      // A response naming none clears it.
      await serve(id, _vless);
      expect((await harness.rowOf(id)).autoroutingUrl, isNull);
    });

    test('withdraw on the subscription response itself', () async {
      final (id, profiles) = await subscriptionNaming();
      profiles.script(ScriptedResponse.text(200, _profile()));
      await deliver(id, 'glitch://autorouting/add/${profiles.url()}');
      expect((await groupOf(id))!.rules, isNotEmpty);

      await serve(id, _vless, headers: const {'routing': 'off'});

      expect((await groupOf(id))!.rules, isEmpty);
      expect((await harness.rowOf(id)).autoroutingUrl, isNull);
    });

    test('off served at an autorouting address leaves the delivered group '
        'standing', () async {
      final (id, profiles) = await subscriptionNaming();
      profiles.script(ScriptedResponse.text(200, _profile()));
      await deliver(id, 'glitch://autorouting/add/${profiles.url()}');
      final before = rulesOf(await groupOf(id));
      expect(before, isNotEmpty);

      profiles.script(ScriptedResponse.text(200, 'off'));
      await deliver(id, 'glitch://autorouting/add/${profiles.url()}');

      expect(rulesOf(await groupOf(id)), before);
    });
  });

  group('Format', () {
    test('the page\'s example profile is read field by field', () {
      final content = _parsed(_pageProfile);

      expect(content.name, 'example-rules');
      expect(content.geoipUrl, 'https://example.com/geo/geoip.dat');
      expect(content.geositeUrl, 'https://example.com/geo/geosite.dat');
      expect(content.domainStrategy, 'ipifnonmatch');
      expect(_decoded(content.dnsServers), [
        'https://cloudflare-dns.com/dns-query',
      ]);
      expect(_decoded(content.dnsDirectServers), ['77.88.8.8']);
      expect(
        {
          for (final rule in content.rules)
            (rule.kind, rule.value, rule.outcome),
        },
        {
          (RuleKind.geosite, 'category-ads-all', RuleOutcome.reject),
          (RuleKind.geosite, 'category-ru', RuleOutcome.direct),
          (RuleKind.geoip, 'ru', RuleOutcome.direct),
          (RuleKind.app, 'com.my.bank', RuleOutcome.direct),
          (RuleKind.domain, 'example.com', RuleOutcome.proxy),
          (RuleKind.process, 'Discord.exe', RuleOutcome.proxy),
        },
      );
    });

    test('the page\'s example profile, delivered, lands whole on the '
        'provider\'s group', () async {
      final id = await harness.create();
      await deliverProfile(id, _pageProfile);

      final group = (await groupOf(id))!;
      expect(group.label, 'example-rules');
      expect(group.group.geoipUrl, 'https://example.com/geo/geoip.dat');
      expect(group.group.geositeUrl, 'https://example.com/geo/geosite.dat');
      expect(group.group.domainStrategy, 'ipifnonmatch');
      expect(_decoded(group.group.dnsServers), [
        'https://cloudflare-dns.com/dns-query',
      ]);
      expect(_decoded(group.group.dnsDirectServers), ['77.88.8.8']);
      expect(group.rules, hasLength(6));
    });

    test(
      'name is required: a profile without one is refused',
      () async {
        expect(
          parseRoutingProfile(_profile(name: null)),
          isA<Err<RuleGroupContent, RoutingProfileFailure>>(),
        );

        final id = await harness.create();
        await deliverProfile(id, _profile(name: null));
        expect(await groupOf(id), isNull);
      },
      skip:
          'B-0025: a profile without a name is accepted and labelled with '
          'the provider\'s name (38g; B-0026 chose the fallback)',
    );

    test('a profile that carries nothing is refused', () async {
      for (final empty in [
        '{"name": "n"}',
        '{"name": "n", "reject": [], "direct": [], "proxy": []}',
      ]) {
        expect(
          failureOf(parseRoutingProfile(empty)),
          isA<RoutingProfileEmpty>(),
          reason: empty,
        );
      }

      final id = await harness.create();
      await deliverProfile(id, _profile(direct: ['kept.example']));
      await deliverProfile(id, '{"name": "n", "direct": []}');
      expect(rulesOf(await groupOf(id)), {
        (RuleKind.domain, 'kept.example', RuleOutcome.direct),
      });
    });

    test('one list per outcome: reject, direct and proxy', () {
      final rules =
          _parsed(
            _profile(
              reject: ['a.example'],
              direct: ['b.example'],
              proxy: ['c.example'],
            ),
          ).rules;

      expect(
        {for (final rule in rules) rule.value: rule.outcome},
        {
          'a.example': RuleOutcome.reject,
          'b.example': RuleOutcome.direct,
          'c.example': RuleOutcome.proxy,
        },
      );
    });

    test(
      'domainStrategy is asis (default), ipifnonmatch or ipondemand',
      () async {
        expect(_parsed(_profile()).domainStrategy, isNull);

        for (final strategy in ['asis', 'ipifnonmatch', 'ipondemand']) {
          final id = await harness.create(harness.server.url('/$strategy'));
          await deliverProfile(id, _profile(domainStrategy: strategy));
          expect((await groupOf(id))!.group.domainStrategy, strategy);
        }

        final unset = _assembleOnProvider(
          engine: VpnEngine.xray,
          platform: RoutingPlatform.desktop,
          preferences: await harness.settings.read(),
        );
        expect(unset.domainStrategy, '');
      },
    );

    test('everything except name and the rules is optional', () async {
      final id = await harness.create();
      await deliverProfile(id, '{"name": "bare", "direct": ["bare.example"]}');

      final group = (await groupOf(id))!;
      expect(group.group.geoipUrl, isNull);
      expect(group.group.geositeUrl, isNull);
      expect(group.group.domainStrategy, isNull);
      expect(group.group.dnsServers, isNull);
      expect(group.group.dnsDirectServers, isNull);
      expect(group.rules, hasLength(1));
    });

    test('unknown fields are ignored', () async {
      final id = await harness.create();
      await deliverProfile(
        id,
        '{"name": "n", "direct": ["kept.example"], "comment": "x", '
        '"version": 1, "extra": {"deep": [1, 2]}}',
      );

      expect(rulesOf(await groupOf(id)), {
        (RuleKind.domain, 'kept.example', RuleOutcome.direct),
      });
    });

    test('an unknown field that is spelled like a field of the other format '
        'is ignored too', () async {
      final content = _parsed(
        '{"name": "n", "direct": ["kept.example"], "GlobalProxy": "false"}',
      );

      expect(content.rules.map((rule) => rule.value), ['kept.example']);
    });

    test('dns.hosts is dropped at parse', () async {
      final content = _parsed(
        '{"name": "n", "direct": ["a.example"], "dns": {"servers": '
        '["1.1.1.1"], "hosts": {"bank.example": "203.0.113.9"}}}',
      );
      expect(_decoded(content.dnsServers), ['1.1.1.1']);

      final id = await harness.create();
      await deliverProfile(
        id,
        '{"name": "n", "direct": ["a.example"], "dns": {"hosts": '
        '{"bank.example": "203.0.113.9"}}}',
      );
      expect((await groupOf(id))!.group.dnsHosts, isNull);

      final assembled = _assembleOnProvider(
        engine: VpnEngine.xray,
        platform: RoutingPlatform.desktop,
        groups: [(await groupOf(id))!],
        preferences: (await harness.settings.read()),
      );
      expect(assembled.dns!.hosts, isEmpty);
    });
  });

  group('Rule entries', () {
    test('each entry is typed by its prefix, and an entry with none is an '
        'IP or CIDR if it parses as one, otherwise a domain suffix', () {
      const expected = {
        'domain:example.com': (RuleKind.domain, 'example.com'),
        'full:www.example.com': (RuleKind.full, 'www.example.com'),
        'keyword:ads': (RuleKind.keyword, 'ads'),
        r'regexp:^ads\d+\.example\.com$': (
          RuleKind.regexp,
          r'^ads\d+\.example\.com$',
        ),
        'geosite:category-ru': (RuleKind.geosite, 'category-ru'),
        'geoip:ru': (RuleKind.geoip, 'ru'),
        'app:com.example.app': (RuleKind.app, 'com.example.app'),
        'process:Example.exe': (RuleKind.process, 'Example.exe'),
        '203.0.113.7': (RuleKind.ip, '203.0.113.7'),
        '203.0.113.0/24': (RuleKind.ip, '203.0.113.0/24'),
        '2001:db8::/32': (RuleKind.ip, '2001:db8::/32'),
        'example.org': (RuleKind.domain, 'example.org'),
      };

      final rules =
          _parsed(
            jsonEncode({'name': 'n', 'proxy': expected.keys.toList()}),
          ).rules;

      expect(
        [for (final rule in rules) (rule.kind, rule.value)],
        [for (final entry in expected.values) entry],
      );
    });

    test('an entry the parser cannot type fails the profile', () {
      for (final entry in ['nonsense:thing', 'domain:', '']) {
        expect(
          failureOf(parseRoutingProfile(_profile(direct: [entry]))),
          isA<RoutingRuleUnclassified>(),
          reason: entry,
        );
      }
    });

    test('app: and process: each land as their own kind, and an app rule goes '
        'to the operating system\'s split tunnel rather than a tier', () async {
      final id = await harness.create();
      await deliverProfile(
        id,
        _profile(direct: ['app:com.example.app', 'process:Example.exe']),
      );
      final group = (await groupOf(id))!;
      final preferences = await harness.settings.read();

      final android = _assembleOnProvider(
        engine: VpnEngine.mihomo,
        platform: RoutingPlatform.android,
        groups: [group],
        preferences: preferences,
      );
      expect(android.splitTunnelingApps, ['com.example.app']);
      expect(
        android.routing!.tiers.expand((tier) => tier.direct),
        isNot(contains('app:com.example.app')),
      );

      final desktop = _assembleOnProvider(
        engine: VpnEngine.xray,
        platform: RoutingPlatform.desktop,
        groups: [group],
        preferences: preferences,
      );
      expect(desktop.splitTunnelingApps, isEmpty);
      expect(
        desktop.routing!.tiers.expand((tier) => tier.direct),
        contains('process:Example.exe'),
      );
    });

    Future<Map<String, bool>> supportOf(
      VpnEngine engine,
      RoutingPlatform platform,
    ) async {
      final id = await harness.create();
      await deliverProfile(
        id,
        _profile(direct: ['app:com.example.app', 'process:Example.exe']),
      );
      final group = (await groupOf(id))!;
      final assembled = _assembleOnProvider(
        engine: engine,
        platform: platform,
        groups: [group],
        preferences: await harness.settings.read(),
      );
      return {
        for (final rule in group.rules)
          rule.value:
              assembled.ruleSupport
                  .singleWhere((support) => support.ruleId == rule.id)
                  .support ==
              RuleSupportState.supported,
      };
    }

    test('a rule for a platform the user is not on is marked unsupported '
        'rather than dropped', () async {
      expect(await supportOf(VpnEngine.xray, RoutingPlatform.desktop), {
        'com.example.app': false,
        'Example.exe': true,
      });
      expect(await supportOf(VpnEngine.xray, RoutingPlatform.android), {
        'com.example.app': true,
        'Example.exe': false,
      });
    });

    test(
      'process: has no equivalent on Android, whichever engine runs',
      () async {
        expect(await supportOf(VpnEngine.mihomo, RoutingPlatform.android), {
          'com.example.app': true,
          'Example.exe': false,
        });
      },
    );

    test('domain:.ru and domain:ru are one rule, and keyword: keeps its '
        'dots', () {
      expect(
        matcherKey(RuleKind.domain, '.ru'),
        matcherKey(RuleKind.domain, 'ru'),
      );
      expect(
        matcherKey(RuleKind.full, '.www.example.com.'),
        matcherKey(RuleKind.full, 'www.example.com'),
      );
      expect(
        matcherKey(RuleKind.keyword, '.ads.'),
        isNot(matcherKey(RuleKind.keyword, 'ads')),
      );
    });

    test('geosite: accepts the attribute form and a category containing !, '
        'and geoip: the inverse form', () async {
      final id = await harness.create();
      await deliverProfile(
        id,
        _profile(
          direct: ['geosite:cn@ads', 'geosite:geolocation-!cn'],
          proxy: ['geoip:!ru'],
        ),
      );

      expect(rulesOf(await groupOf(id)), {
        (RuleKind.geosite, 'cn@ads', RuleOutcome.direct),
        (RuleKind.geosite, 'geolocation-!cn', RuleOutcome.direct),
        (RuleKind.geoip, '!ru', RuleOutcome.proxy),
      });
    });

    test('a negated geoip in direct is left out, since it sends everything '
        'but one country outside the tunnel', () async {
      final id = await harness.create();
      await deliverProfile(id, _profile(direct: ['geoip:!ru', 'kept.example']));

      expect(rulesOf(await groupOf(id)), {
        (RuleKind.domain, 'kept.example', RuleOutcome.direct),
      });
      expect((await groupOf(id))!.group.droppedEntryCount, 1);
    });
  });

  group('Outcomes and precedence', () {
    test('every rule goes to the list of its outcome, whatever its place in '
        'the profile or how narrow it is', () async {
      final id = await harness.create();
      await deliverProfile(
        id,
        _profile(
          proxy: ['203.0.113.7', 'example.com'],
          direct: ['geoip:ru'],
          reject: ['geosite:category-ads-all'],
        ),
      );

      final assembled = _assembleOnProvider(
        engine: VpnEngine.xray,
        platform: RoutingPlatform.desktop,
        groups: [(await groupOf(id))!],
        preferences: await harness.settings.read(),
      );

      // Reject, then direct, then proxy is the core's reading of one tier.
      final tier = assembled.routing!.tiers.single;
      expect(tier.block, ['geosite:category-ads-all']);
      expect(tier.direct, ['geoip:ru']);
      expect(tier.proxy, ['203.0.113.7', 'domain:example.com']);
    });

    test('unmatched traffic follows the user\'s Catch All, which a profile '
        'cannot set, and the default tunnels everything', () async {
      expect((await harness.settings.read()).catchAll, CatchAll.proxyAll);

      final id = await harness.create();
      await deliverProfile(id, _pageLegacyProfile);
      await deliverProfile(
        id,
        _pageLegacyProfile.replaceAll(
          '"GlobalProxy": "true"',
          '"GlobalProxy": "false"',
        ),
      );

      expect((await harness.settings.read()).catchAll, CatchAll.proxyAll);
      final assembled = _assembleOnProvider(
        engine: VpnEngine.xray,
        platform: RoutingPlatform.desktop,
        groups: [(await groupOf(id))!],
        preferences: await harness.settings.read(),
      );
      expect(assembled.routing!.mode, 'proxy-all');
    });
  });

  group('Addresses you name', () {
    String geoProfile(String field, String address) => jsonEncode({
      'name': 'n',
      'direct': ['geoip:ru'],
      field: address,
    });

    String? addressOf(RuleGroupWithRules group, String field) =>
        field == 'geoip' ? group.group.geoipUrl : group.group.geositeUrl;

    for (final field in ['geoip', 'geosite']) {
      test('an https subscription naming an http $field address has the '
          'address dropped and its rules kept', () async {
        final (id, _) = await deliverPublic(_profile(direct: ['kept.example']));

        final transport = FakeSubscriptionTransport([
          fetchResponse(
            200,
            body: _vless,
            headers: {
              'routing': routingProfile(
                geoProfile(field, 'http://example.com/geo/$field.dat'),
              ),
            },
          ),
        ]);
        valueOf(await harness.refresher(over: transport).refresh(id));

        final group = (await groupOf(id))!;
        expect(rulesOf(group), {(RuleKind.geoip, 'ru', RuleOutcome.direct)});
        expect(addressOf(group, field), isNull);
        expect(group.group.droppedEntryCount, 1);
      });

      for (final host in _localHosts) {
        test('an https subscription naming $field at https://$host has the '
            'address dropped and its rules kept', () async {
          final (id, _) = await deliverPublic(
            geoProfile(field, 'https://$host/$field.dat'),
          );

          final group = (await groupOf(id))!;
          expect(addressOf(group, field), isNull);
          expect(rulesOf(group), {(RuleKind.geoip, 'ru', RuleOutcome.direct)});
          expect(await harness.serversOf(id), hasLength(1));
        });
      }

      test('a $field address outside http and https is dropped and its '
          'rules kept', () async {
        final (id, _) = await deliverPublic(
          geoProfile(field, 'ftp://example.com/$field.dat'),
        );

        final group = (await groupOf(id))!;
        expect(addressOf(group, field), isNull);
        expect(rulesOf(group), {(RuleKind.geoip, 'ru', RuleOutcome.direct)});
      });

      test('a $field address that is not text or is blank is dropped as '
          'a bad address', () async {
        for (final bad in [
          7,
          ['x'],
          '  ',
        ]) {
          final (id, _) = await deliverPublic(
            jsonEncode({
              'name': 'n',
              'direct': ['geoip:ru'],
              field: bad,
            }),
          );

          final group = (await groupOf(id))!;
          expect(addressOf(group, field), isNull, reason: '$bad');
          expect(group.group.droppedEntryCount, 1, reason: '$bad');
        }
      });

      test('a subscription served from a LAN address may name a LAN $field '
          'address', () async {
        final id = await harness.create();
        await deliverProfile(
          id,
          geoProfile(field, 'http://192.168.1.10/$field.dat'),
        );

        final group = (await groupOf(id))!.group;
        expect(
          field == 'geoip' ? group.geoipUrl : group.geositeUrl,
          'http://192.168.1.10/$field.dat',
        );
      });
    }

    test('a refused profile leaves the previous group standing', () async {
      final id = await harness.create();
      await deliverProfile(id, _profile(direct: ['kept.example']));
      await deliverProfile(
        id,
        jsonEncode({
          'name': 'n',
          'direct': ['0.0.0.0/0'],
        }),
      );

      expect(rulesOf(await groupOf(id)), {
        (RuleKind.domain, 'kept.example', RuleOutcome.direct),
      });
    });

    test(
      'the rule reads the address as written, not where it resolves',
      () async {
        final (id, _) = await deliverPublic(
          geoProfile('geoip', 'https://localtest.me/geoip.dat'),
        );

        expect(
          (await groupOf(id))!.group.geoipUrl,
          'https://localtest.me/geoip.dat',
        );
      },
    );

    test('an https subscription naming an http resolver has that entry '
        'dropped and the rest of the list applies', () async {
      final (id, _) = await deliverPublic(
        _profile(
          servers: ['https://1.1.1.1/dns-query', 'http://dns.example.com/q'],
          directServers: ['77.88.8.8', 'http://dns.example.com/q'],
        ),
      );

      final group = (await groupOf(id))!.group;
      expect(_decoded(group.dnsServers), ['https://1.1.1.1/dns-query']);
      expect(_decoded(group.dnsDirectServers), ['77.88.8.8']);
    });

    test('a resolver on the user\'s network is dropped, whatever its '
        'spelling, and the rest of the list applies', () async {
      final (id, _) = await deliverPublic(
        _profile(
          servers: [
            'https://1.1.1.1/dns-query',
            for (final host in _localHosts) host,
            for (final host in _localHosts) 'https://$host/dns-query',
          ],
          directServers: ['77.88.8.8', '192.168.1.1', 'localhost'],
        ),
      );

      final group = (await groupOf(id))!.group;
      expect(_decoded(group.dnsServers), ['https://1.1.1.1/dns-query']);
      expect(_decoded(group.dnsDirectServers), ['77.88.8.8']);
    });

    test('a list that empties leaves the provider\'s DNS unapplied', () async {
      final (id, _) = await deliverPublic(
        _profile(servers: ['192.168.1.1'], directServers: ['localhost']),
      );
      final group = (await groupOf(id))!;
      expect(group.group.dnsServers, isNull);
      expect(group.group.dnsDirectServers, isNull);
      expect(group.rules, isNotEmpty);

      final user = await harness.rules.setGroupDnsServers(
        (await userGroup()).group.id,
        '["9.9.9.9"]',
      );
      expect(user, isA<Ok<void, RepositoryFailure>>());
      final assembled = _assembleOnProvider(
        engine: VpnEngine.mihomo,
        platform: RoutingPlatform.desktop,
        groups: [group, await userGroup()],
        preferences: await harness.settings.read(),
      );
      expect(assembled.dns!.servers, ['9.9.9.9']);
    });

    test('a resolver is dropped when it asks for whichever resolvers the '
        'network hands out, or is written in a shape the client cannot '
        'read', () async {
      final (id, _) = await deliverPublic(
        _profile(
          servers: [
            'system',
            'dhcp://',
            'dhcp://eth0',
            'dns://[10.0.0.53:53]',
            '8.8.8.8@192.168.1.1:53',
            '1.1.1.1',
          ],
        ),
      );

      expect(_decoded((await groupOf(id))!.group.dnsServers), ['1.1.1.1']);
    });

    test(
      'a subscription served from a LAN address keeps a LAN resolver',
      () async {
        final id = await harness.create();
        await deliverProfile(id, _profile(servers: ['192.168.1.1', '1.1.1.1']));

        expect(_decoded((await groupOf(id))!.group.dnsServers), [
          '192.168.1.1',
          '1.1.1.1',
        ]);
      },
    );
  });

  group('Android apps cannot be rejected', () {
    test('rejecting an app: rule is left out, not treated as direct', () async {
      expect(
        ruleFault(RuleKind.app, 'com.example.app', RuleOutcome.reject),
        RuleFault.appCannotReject,
      );

      final id = await harness.create();
      await deliverProfile(id, _profile(direct: ['kept.example']));
      await deliverProfile(
        id,
        _profile(direct: ['other.example'], reject: ['app:com.example.app']),
      );

      expect(rulesOf(await groupOf(id)), {
        (RuleKind.domain, 'other.example', RuleOutcome.direct),
      });
      expect((await groupOf(id))!.group.droppedEntryCount, 1);
    });

    test('an app: rule may go direct or proxy', () async {
      final id = await harness.create();
      await deliverProfile(
        id,
        _profile(direct: ['app:com.a'], proxy: ['app:com.b']),
      );

      expect(rulesOf(await groupOf(id)), {
        (RuleKind.app, 'com.a', RuleOutcome.direct),
        (RuleKind.app, 'com.b', RuleOutcome.proxy),
      });
    });

    test('desktop process: rules can be rejected', () async {
      final id = await harness.create();
      await deliverProfile(
        id,
        _profile(direct: const [], reject: ['process:Ads.exe']),
      );

      expect(rulesOf(await groupOf(id)), {
        (RuleKind.process, 'Ads.exe', RuleOutcome.reject),
      });
    });

    test('the per-app-proxy-list header in bypass mode is read as app: rules '
        'with the outcome direct and joins the provider\'s group', () async {
      final id = await harness.create();
      await deliverProfile(id, _profile(direct: ['kept.example']));
      await harness.rules.addRule(
        groupId: (await userGroup()).group.id,
        kind: RuleKind.app,
        value: 'com.user.choice',
        outcome: RuleOutcome.direct,
      );

      await serve(
        id,
        _vless,
        headers: const {
          'per-app-proxy-mode': 'bypass',
          'per-app-proxy-list': 'com.first.app,com.second.app',
        },
      );

      expect(appRulesOf(await groupOf(id)), {
        ('com.first.app', RuleOutcome.direct),
        ('com.second.app', RuleOutcome.direct),
      });
      expect(rulesOf(await userGroup()), {
        (RuleKind.app, 'com.user.choice', RuleOutcome.direct),
      });
    });

    group('the app list', () {
      const bypass = {
        'per-app-proxy-mode': 'bypass',
        'per-app-proxy-list': 'com.first.app,com.second.app',
      };

      Future<Set<(String, RuleOutcome)>> listedApps(int id) async =>
          appRulesOf(await groupOf(id));

      test('creates the provider\'s group when it had none', () async {
        final id = await harness.create();

        await serve(id, _vless, headers: bypass);

        expect(await listedApps(id), {
          ('com.first.app', RuleOutcome.direct),
          ('com.second.app', RuleOutcome.direct),
        });
        expect((await groupOf(id))!.group.enabled, isTrue);
      });

      test('is replaced by the next response\'s list', () async {
        final id = await harness.create();
        await serve(id, _vless, headers: bypass);

        await serve(
          id,
          _vless,
          headers: const {
            'per-app-proxy-mode': 'bypass',
            'per-app-proxy-list': '[com.second.app, com.third.app]',
          },
        );

        expect(await listedApps(id), {
          ('com.second.app', RuleOutcome.direct),
          ('com.third.app', RuleOutcome.direct),
        });
      });

      test(
        'is removed by a response without it, the profile staying',
        () async {
          final id = await harness.create();
          await deliverProfile(id, _profile(direct: ['kept.example']));
          await serve(id, _vless, headers: bypass);

          await serve(id, _vless);

          expect(await listedApps(id), isEmpty);
          expect(rulesOf(await groupOf(id)), {
            (RuleKind.domain, 'kept.example', RuleOutcome.direct),
          });
        },
      );

      test('is read from `#` lines of the body', () async {
        final id = await harness.create();

        await serve(
          id,
          '# per-app-proxy-mode: bypass\n'
          '# per-app-proxy-list: com.first.app\n$_vless',
        );

        expect(await listedApps(id), {('com.first.app', RuleOutcome.direct)});
      });

      test('survives a new profile, which keeps its own rules apart', () async {
        final id = await harness.create();
        await serve(
          id,
          _vless,
          headers: {
            ...bypass,
            'routing': routingProfile(_profile(direct: ['old.example'])),
          },
        );

        await serve(
          id,
          _vless,
          headers: {
            ...bypass,
            'routing': routingProfile(_profile(direct: ['new.example'])),
          },
        );

        expect(await listedApps(id), {
          ('com.first.app', RuleOutcome.direct),
          ('com.second.app', RuleOutcome.direct),
        });
        expect(
          rulesOf(
            await groupOf(id),
          ).where((rule) => rule.$1 == RuleKind.domain),
          {(RuleKind.domain, 'new.example', RuleOutcome.direct)},
        );
      });

      test('a profile\'s own app: rule is not taken for the list\'s', () async {
        final id = await harness.create();
        await deliverProfile(id, _profile(direct: ['app:com.profile.app']));
        await serve(id, _vless, headers: bypass);

        await serve(id, _vless);

        expect(await listedApps(id), {('com.profile.app', RuleOutcome.direct)});
      });

      test('mode on makes the listed apps proxy rules of the group', () async {
        final id = await harness.create();
        await serve(id, _vless, headers: bypass);

        await serve(
          id,
          _vless,
          headers: {...bypass, 'per-app-proxy-mode': 'on'},
        );

        expect(await listedApps(id), {
          ('com.first.app', RuleOutcome.proxy),
          ('com.second.app', RuleOutcome.proxy),
        });
      });

      test('does nothing in mode off and removes the earlier list', () async {
        final id = await harness.create();
        await serve(id, _vless, headers: bypass);

        await serve(
          id,
          _vless,
          headers: {...bypass, 'per-app-proxy-mode': 'off'},
        );

        expect(await listedApps(id), isEmpty);
      });

      test('drops an entry that is no package name and names it', () async {
        final id = await harness.create();
        harness.server.script(
          ScriptedResponse.text(
            200,
            _vless,
            headers: const {
              'per-app-proxy-mode': 'bypass',
              'per-app-proxy-list': 'com.first.app,not a package',
            },
          ),
        );

        final outcome = valueOf(await harness.refresher().refresh(id));

        expect(await listedApps(id), {('com.first.app', RuleOutcome.direct)});
        expect(
          outcome.routingRefused,
          isA<RoutingLinkRuleRefused>().having(
            (refusal) => refusal.entry,
            'entry',
            'not a package',
          ),
        );
      });

      test(
        'is stored in a group the user switched off, and leaves it off',
        () async {
          final id = await harness.create();
          await deliverProfile(id, _profile(direct: ['kept.example']));
          await harness.rules.setGroupEnabled(
            (await groupOf(id))!.group.id,
            false,
          );

          await serve(id, _vless, headers: bypass);

          expect(await listedApps(id), {
            ('com.first.app', RuleOutcome.direct),
            ('com.second.app', RuleOutcome.direct),
          });
          expect((await groupOf(id))!.group.enabled, isFalse);
        },
      );

      test('replaces the earlier list in a group switched off, which stays '
          'off until the user switches it on', () async {
        final id = await harness.create();
        await serve(id, _vless, headers: {...bypass, 'etag': '"v1"'});
        await harness.rules.setGroupEnabled(
          (await groupOf(id))!.group.id,
          false,
        );

        await serve(
          id,
          _vless,
          headers: {
            'per-app-proxy-mode': 'bypass',
            'per-app-proxy-list': 'com.third.app',
            'etag': '"v2"',
          },
        );

        expect(await listedApps(id), {('com.third.app', RuleOutcome.direct)});
        expect((await groupOf(id))!.group.enabled, isFalse);
        expect((await harness.rowOf(id)).etag, '"v2"');

        await harness.rules.setGroupEnabled(
          (await groupOf(id))!.group.id,
          true,
        );
        expect(await listedApps(id), {('com.third.app', RuleOutcome.direct)});
      });

      test('a failed write keeps the validators so the next refresh tries '
          'again', () async {
        final id = await harness.create();
        await serve(id, _vless, headers: {'etag': '"v1"'});
        await harness.db.customStatement(
          'ALTER TABLE rule_groups RENAME TO moved',
        );

        await serve(id, _vless, headers: {...bypass, 'etag': '"v2"'});

        expect((await harness.rowOf(id)).etag, '"v1"');
      });

      test('leaves the user\'s own groups alone', () async {
        final id = await harness.create();
        await harness.rules.addRule(
          groupId: (await userGroup()).group.id,
          kind: RuleKind.app,
          value: 'com.user.choice',
          outcome: RuleOutcome.proxy,
        );

        await serve(id, _vless, headers: bypass);
        await serve(id, _vless);

        expect(rulesOf(await userGroup()), {
          (RuleKind.app, 'com.user.choice', RuleOutcome.proxy),
        });
      });
    });
  });

  group('DNS', () {
    const accepted = [
      '1.1.1.1',
      '1.1.1.1:53',
      'dns.example.com',
      'dns.example.com:5353',
      '2606:4700:4700::1111',
      '[2606:4700:4700::1111]',
      '[2606:4700:4700::1111]:53',
      'https://cloudflare-dns.com/dns-query',
      'tls://dns.example.com',
      'quic://dns.example.com',
      'tcp://8.8.8.8',
    ];

    test('dns.servers and dns.directServers accept a plain IP or name with or '
        'without a port, an IPv6 literal bracketed or bare, and a URL with a '
        'scheme', () async {
      final (id, _) = await deliverPublic(
        _profile(servers: accepted, directServers: accepted),
      );

      final group = (await groupOf(id))!.group;
      expect(_decoded(group.dnsServers), accepted);
      expect(_decoded(group.dnsDirectServers), accepted);
    });

    test('entries reach the engine as written', () async {
      final (id, _) = await deliverPublic(
        _profile(servers: accepted, directServers: accepted),
      );

      final assembled = _assembleOnProvider(
        engine: VpnEngine.mihomo,
        platform: RoutingPlatform.desktop,
        groups: [(await groupOf(id))!],
        preferences: await harness.settings.read(),
      );

      expect(assembled.dns!.servers, accepted);
      expect(assembled.dns!.directServers, accepted);
    });

    test(
      'the group read first sets each field, a provider\'s or your own',
      () async {
        final id = await harness.create();
        await deliverProfile(
          id,
          _profile(
            domainStrategy: 'ipifnonmatch',
            servers: ['1.1.1.1'],
            directServers: ['77.88.8.8'],
          ),
        );
        final userId = (await userGroup()).group.id;
        await harness.rules.setGroupDnsServers(userId, '["9.9.9.9"]');
        await harness.rules.setGroupDomainStrategy(userId, 'ipondemand');
        final provider = (await groupOf(id))!;
        final user = await userGroup();
        final preferences = await harness.settings.read();

        AssembledRouting assemble(List<RuleGroupWithRules> groups) =>
            _assembleOnProvider(
              engine: VpnEngine.xray,
              platform: RoutingPlatform.desktop,
              groups: groups,
              preferences: preferences,
            );

        final providerFirst = assemble([provider, user]);
        expect(providerFirst.dns!.servers, ['1.1.1.1']);
        expect(providerFirst.dns!.directServers, ['77.88.8.8']);
        expect(providerFirst.domainStrategy, 'ipifnonmatch');

        final userFirst = assemble([user, provider]);
        expect(userFirst.dns!.servers, ['9.9.9.9']);
        expect(userFirst.dns!.directServers, ['77.88.8.8']);
        expect(userFirst.domainStrategy, 'ipondemand');
      },
    );
  });

  group('domainStrategy', () {
    test('only xray has the concept: mihomo drops the value', () async {
      final id = await harness.create();
      await deliverProfile(id, _profile(domainStrategy: 'ipifnonmatch'));
      final group = await groupOf(id);
      final preferences = await harness.settings.read();

      String strategyOn(VpnEngine engine) =>
          _assembleOnProvider(
            engine: engine,
            platform: RoutingPlatform.desktop,
            groups: [group!],
            preferences: preferences,
          ).domainStrategy;

      expect(strategyOn(VpnEngine.xray), 'ipifnonmatch');
      expect(strategyOn(VpnEngine.mihomo), '');
    });
  });

  group('Other formats accepted', () {
    test(
      'the page\'s example in the other shape is read as the native one',
      () {
        final legacy = _parsed(_pageLegacyProfile);
        final native = _parsed(_pageProfile);

        expect(legacy.name, native.name);
        expect(legacy.geoipUrl, native.geoipUrl);
        expect(legacy.geositeUrl, native.geositeUrl);
        expect(legacy.domainStrategy, 'ipifnonmatch');
        expect(
          {
            for (final rule in legacy.rules)
              (rule.kind, rule.value, rule.outcome),
          },
          {
            (RuleKind.geosite, 'category-ads-all', RuleOutcome.reject),
            (RuleKind.geosite, 'category-ru', RuleOutcome.direct),
            (RuleKind.geoip, 'ru', RuleOutcome.direct),
            (RuleKind.domain, 'example.com', RuleOutcome.proxy),
          },
        );
      },
    );

    test('each field is read as the page\'s table says', () {
      final content = _parsed(
        jsonEncode({
          'Name': 'n',
          'BlockSites': ['block-site.example'],
          'BlockIp': ['203.0.113.1'],
          'DirectSites': ['direct-site.example'],
          'DirectIp': ['203.0.113.2'],
          'ProxySites': ['proxy-site.example'],
          'ProxyIp': ['203.0.113.3'],
          'Geoipurl': 'https://example.com/a.dat',
          'Geositeurl': 'https://example.com/b.dat',
          'DomainStrategy': 'IPOnDemand',
          'RemoteDNSDomain': 'https://dns.example.com/dns-query',
          'RemoteDNSIP': '1.1.1.1',
          'RemoteDns': '9.9.9.9',
          'DomesticDNSDomain': 'https://domestic.example.com/dns-query',
          'DomesticDNSIP': '77.88.8.8',
          'DomesticDns': '77.88.8.9',
        }),
      );

      expect(
        {for (final rule in content.rules) rule.value: rule.outcome},
        {
          'block-site.example': RuleOutcome.reject,
          '203.0.113.1': RuleOutcome.reject,
          'direct-site.example': RuleOutcome.direct,
          '203.0.113.2': RuleOutcome.direct,
          'proxy-site.example': RuleOutcome.proxy,
          '203.0.113.3': RuleOutcome.proxy,
        },
      );
      expect(content.geoipUrl, 'https://example.com/a.dat');
      expect(content.geositeUrl, 'https://example.com/b.dat');
      expect(content.domainStrategy, 'ipondemand');
      expect(
        _decoded(content.dnsServers),
        unorderedEquals([
          'https://dns.example.com/dns-query',
          '1.1.1.1',
          '9.9.9.9',
        ]),
      );
      expect(
        _decoded(content.dnsDirectServers),
        unorderedEquals([
          'https://domestic.example.com/dns-query',
          '77.88.8.8',
          '77.88.8.9',
        ]),
      );
    });

    test('DnsHosts is dropped', () async {
      final id = await harness.create();
      await deliverProfile(id, _pageLegacyProfile);

      expect((await groupOf(id))!.group.dnsHosts, isNull);
    });

    test('GlobalProxy, RemoteDNSType, DomesticDNSType, FakeDNS and '
        'LastUpdated are read and ignored', () async {
      final before = await harness.settings.read();
      final id = await harness.create();
      await deliverProfile(
        id,
        jsonEncode({
          ...(jsonDecode(_pageLegacyProfile) as Map<String, Object?>),
          'GlobalProxy': 'false',
          'FakeDNS': 'true',
          'RemoteDNSType': 'DoH',
          'DomesticDNSType': 'DoH',
          'LastUpdated': '1',
        }),
      );

      final after = await harness.settings.read();
      expect(after.catchAll, before.catchAll);
      expect(after.fakeIp, before.fakeIp);
      expect(after.disableIpv6, before.disableIpv6);
      expect(after.disableUdp, before.disableUdp);

      final stored = (await groupOf(id))!;
      expect(stored.rules, hasLength(4));
      expect(_decoded(stored.group.dnsServers), [
        'https://cloudflare-dns.com/dns-query',
        '1.1.1.1',
      ]);
    });
  });

  group('What a profile cannot do', () {
    test('change the user\'s Catch All, IPv6 or UDP settings', () async {
      await harness.settings.setCatchAll(CatchAll.directAll);
      await harness.settings.setDisableIpv6(true);
      await harness.settings.setDisableUdp(true);
      final before = await harness.settings.read();

      final id = await harness.create();
      await deliverProfile(
        id,
        jsonEncode({
          'name': 'n',
          'direct': ['a.example'],
          'catchAll': 'proxy-all',
          'disableIPv6': false,
          'disableUDP': false,
          'killSwitch': false,
        }),
      );
      await deliverProfile(id, _pageLegacyProfile);

      final after = await harness.settings.read();
      expect(after.catchAll, before.catchAll);
      expect(after.disableIpv6, before.disableIpv6);
      expect(after.disableUdp, before.disableUdp);
    });

    test('turn the device identifier on', () async {
      await harness.settings.setShareHwid(false);

      final id = await harness.create();
      await deliverProfile(
        id,
        jsonEncode({
          'name': 'n',
          'direct': ['a.example'],
          'hwid': true,
          'shareHwid': true,
          'x-hwid': 'on',
        }),
      );
      await serve(id, _vless, headers: const {'x-hwid': 'on'});

      expect((await harness.settings.read()).shareHwid, isFalse);
      expect(
        harness.server.requests.map((request) => request.header('x-hwid')),
        everyElement(isNull),
      );
    });

    test('hide anything from the user, including its own rules: they are '
        'always visible and can always be switched off', () async {
      final id = await harness.create();
      await deliverProfile(
        id,
        jsonEncode({
          'name': 'n',
          'direct': ['a.example'],
          'hidden': true,
          'hide': true,
          'enabled': true,
          'locked': true,
        }),
      );

      final group = (await groupOf(id))!;
      expect(group.rules, hasLength(1));
      expect(
        (await harness.rules.loadGroups()).map((g) => g.group.id),
        contains(group.group.id),
      );

      valueOf(await harness.rules.setGroupEnabled(group.group.id, false));
      await deliverProfile(id, _profile(direct: ['b.example']));
      expect((await groupOf(id))!.group.enabled, isFalse);
    });

    test(
      'reach the user\'s other subscriptions, or the user\'s own rules',
      () async {
        final own = await userGroup();
        final other = await harness.create(harness.server.url('/other'));
        await deliverProfile(other, _profile(direct: ['other.example']));
        final mine = await harness.create();

        await deliverProfile(
          mine,
          _profile(
            name: 'other',
            direct: ['mine.example'],
            geoip: 'https://example.com/geoip.dat',
          ),
        );

        expect(rulesOf(await groupOf(other)), {
          (RuleKind.domain, 'other.example', RuleOutcome.direct),
        });
        expect((await groupOf(other))!.group.geoipUrl, isNull);
        expect(rulesOf(await groupOf(mine)), {
          (RuleKind.domain, 'mine.example', RuleOutcome.direct),
        });
        final ownAfter = await userGroup();
        expect(ownAfter.group.geoipUrl, own.group.geoipUrl);
        expect(ownAfter.rules, isEmpty);
      },
    );
  });

  group('Delivery forms the page names', () {
    test('routingDeliveryFrom reads base64, a link, off and an autorouting '
        'address', () {
      expect(
        routingDeliveryFrom(routingProfile(_profile())),
        isA<RoutingProfileDelivered>(),
      );
      expect(
        routingDeliveryFrom(
          'glitch://routing/add/${routingProfile(_profile())}',
        ),
        isA<RoutingProfileDelivered>(),
      );
      expect(routingDeliveryFrom('off'), isA<RoutingWithdrawn>());
      expect(
        routingDeliveryFrom(
          'glitch://autorouting/add/https://example.com/rules.json',
        ),
        isA<RoutingProfileAt>().having(
          (at) => at.url,
          'url',
          'https://example.com/rules.json',
        ),
      );
    });
  });
}
