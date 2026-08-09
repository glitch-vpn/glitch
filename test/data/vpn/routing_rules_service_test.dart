// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/data/db/tables.dart';
import 'package:glitch_vpn/data/repositories/rule_repository.dart';
import 'package:glitch_vpn/data/vpn/routing_rules_service.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart';

import '../../support/fixtures.dart';

const _service = RoutingRulesService();

void main() {
  group('tier order and inclusion', () {
    test('user tier precedes the provider tier', () {
      final assembled = _service.assemble(
        engine: VpnEngine.xray,
        platform: RoutingPlatform.desktop,
        userRules: ruleGroupWithRules(
          id: 1,
          rules: [
            routingRule(1, RuleKind.domain, 'user.example', RuleOutcome.proxy),
          ],
        ),
        providerRules: ruleGroupWithRules(
          id: 2,
          provider: true,
          rules: [
            routingRule(
              2,
              RuleKind.domain,
              'provider.example',
              RuleOutcome.proxy,
            ),
          ],
        ),
        preferences: preferences(overrideProviderRules: true),
      );

      final tiers = assembled.routing!.tiers;
      expect(tiers, hasLength(2));
      expect(tiers[0].proxy, ['domain:user.example']);
      expect(tiers[1].proxy, ['domain:provider.example']);
    });

    test('the user tier is absent when override is off', () {
      final assembled = _service.assemble(
        engine: VpnEngine.xray,
        platform: RoutingPlatform.desktop,
        userRules: ruleGroupWithRules(
          id: 1,
          rules: [
            routingRule(1, RuleKind.domain, 'user.example', RuleOutcome.proxy),
          ],
        ),
        providerRules: ruleGroupWithRules(
          id: 2,
          provider: true,
          rules: [
            routingRule(
              2,
              RuleKind.domain,
              'provider.example',
              RuleOutcome.proxy,
            ),
          ],
        ),
        preferences: preferences(),
      );

      final tiers = assembled.routing!.tiers;
      expect(tiers, hasLength(1));
      expect(tiers.single.proxy, ['domain:provider.example']);
    });

    test('the user tier is absent when the user group is disabled', () {
      final assembled = _service.assemble(
        engine: VpnEngine.xray,
        platform: RoutingPlatform.desktop,
        userRules: ruleGroupWithRules(
          id: 1,
          enabled: false,
          rules: [
            routingRule(1, RuleKind.domain, 'user.example', RuleOutcome.proxy),
          ],
        ),
        providerRules: ruleGroupWithRules(
          id: 2,
          provider: true,
          rules: [
            routingRule(
              2,
              RuleKind.domain,
              'provider.example',
              RuleOutcome.proxy,
            ),
          ],
        ),
        preferences: preferences(overrideProviderRules: true),
      );

      expect(assembled.routing!.tiers, hasLength(1));
      expect(assembled.routing!.tiers.single.proxy, [
        'domain:provider.example',
      ]);
    });

    test('the provider tier is absent when disabled', () {
      final assembled = _service.assemble(
        engine: VpnEngine.xray,
        platform: RoutingPlatform.desktop,
        userRules: ruleGroupWithRules(
          id: 1,
          rules: [
            routingRule(1, RuleKind.domain, 'user.example', RuleOutcome.proxy),
          ],
        ),
        providerRules: ruleGroupWithRules(
          id: 2,
          provider: true,
          enabled: false,
          rules: [
            routingRule(
              2,
              RuleKind.domain,
              'provider.example',
              RuleOutcome.proxy,
            ),
          ],
        ),
        preferences: preferences(overrideProviderRules: true),
      );

      expect(assembled.routing!.tiers, hasLength(1));
      expect(assembled.routing!.tiers.single.proxy, ['domain:user.example']);
    });

    test('no group leaves routing with mode and switches but no tiers', () {
      final assembled = _service.assemble(
        engine: VpnEngine.mihomo,
        platform: RoutingPlatform.android,
        preferences: preferences(disableUdp: true),
      );

      expect(assembled.routing, isNotNull);
      expect(assembled.routing!.tiers, isEmpty);
      expect(assembled.routing!.mode, 'proxy-all');
      expect(assembled.routing!.disableUDP, isTrue);
    });
  });

  group('bucketing and matcher rendering', () {
    test('each kind renders to its matcher and ip is bare', () {
      final assembled = _service.assemble(
        engine: VpnEngine.xray,
        platform: RoutingPlatform.desktop,
        providerRules: ruleGroupWithRules(
          provider: true,
          rules: [
            routingRule(1, RuleKind.geosite, 'cn@ads', RuleOutcome.proxy),
            routingRule(2, RuleKind.geoip, '!ru', RuleOutcome.proxy),
            routingRule(3, RuleKind.domain, 'example.com', RuleOutcome.proxy),
            routingRule(
              4,
              RuleKind.full,
              'host.example.com',
              RuleOutcome.proxy,
            ),
            routingRule(5, RuleKind.keyword, 'ads.', RuleOutcome.proxy),
            routingRule(6, RuleKind.regexp, r'.*\.example', RuleOutcome.proxy),
            routingRule(7, RuleKind.process, 'Discord.exe', RuleOutcome.proxy),
            routingRule(8, RuleKind.ip, '10.0.0.0/8', RuleOutcome.proxy),
          ],
        ),
        preferences: preferences(),
      );

      expect(assembled.routing!.tiers.single.proxy, [
        'geosite:cn@ads',
        'geoip:!ru',
        'domain:example.com',
        'full:host.example.com',
        'keyword:ads.',
        r'regexp:.*\.example',
        'process:Discord.exe',
        '10.0.0.0/8',
      ]);
    });

    test('outcomes bucket into block, direct and proxy', () {
      final assembled = _service.assemble(
        engine: VpnEngine.xray,
        platform: RoutingPlatform.desktop,
        providerRules: ruleGroupWithRules(
          provider: true,
          rules: [
            routingRule(1, RuleKind.geosite, 'ads', RuleOutcome.reject),
            routingRule(2, RuleKind.geoip, 'ru', RuleOutcome.direct),
            routingRule(3, RuleKind.domain, 'example.com', RuleOutcome.proxy),
          ],
        ),
        preferences: preferences(),
      );

      final tier = assembled.routing!.tiers.single;
      expect(tier.block, ['geosite:ads']);
      expect(tier.direct, ['geoip:ru']);
      expect(tier.proxy, ['domain:example.com']);
    });
  });

  group('split tunneling', () {
    test('proxy-all makes a blacklist and app→direct is meaningful', () {
      final assembled = _service.assemble(
        engine: VpnEngine.mihomo,
        platform: RoutingPlatform.android,
        providerRules: ruleGroupWithRules(
          provider: true,
          rules: [
            routingRule(1, RuleKind.app, 'com.my.bank', RuleOutcome.direct),
            routingRule(2, RuleKind.app, 'com.skipped', RuleOutcome.proxy),
          ],
        ),
        preferences: preferences(catchAll: CatchAll.proxyAll),
      );

      expect(assembled.splitTunnelingType, SplitTunnelingType.blacklist);
      expect(assembled.splitTunnelingApps, ['com.my.bank']);
    });

    test('direct-all makes a whitelist and app→proxy is meaningful', () {
      final assembled = _service.assemble(
        engine: VpnEngine.mihomo,
        platform: RoutingPlatform.android,
        providerRules: ruleGroupWithRules(
          provider: true,
          rules: [
            routingRule(1, RuleKind.app, 'com.through.vpn', RuleOutcome.proxy),
            routingRule(2, RuleKind.app, 'com.skipped', RuleOutcome.direct),
          ],
        ),
        preferences: preferences(catchAll: CatchAll.directAll),
      );

      expect(assembled.splitTunnelingType, SplitTunnelingType.whitelist);
      expect(assembled.splitTunnelingApps, ['com.through.vpn']);
    });

    test('app rules never enter a tier', () {
      final assembled = _service.assemble(
        engine: VpnEngine.xray,
        platform: RoutingPlatform.android,
        providerRules: ruleGroupWithRules(
          provider: true,
          rules: [
            routingRule(1, RuleKind.app, 'com.my.bank', RuleOutcome.direct),
          ],
        ),
        preferences: preferences(),
      );

      expect(assembled.routing!.tiers, isEmpty);
      expect(assembled.splitTunnelingApps, ['com.my.bank']);
    });

    test('no app rule leaves split tunneling unset', () {
      final assembled = _service.assemble(
        engine: VpnEngine.xray,
        platform: RoutingPlatform.android,
        providerRules: ruleGroupWithRules(
          provider: true,
          rules: [
            routingRule(1, RuleKind.domain, 'example.com', RuleOutcome.proxy),
          ],
        ),
        preferences: preferences(),
      );

      expect(assembled.splitTunnelingType, isNull);
      expect(assembled.splitTunnelingApps, isEmpty);
    });

    test('desktop produces no split tunneling even with app rules', () {
      final assembled = _service.assemble(
        engine: VpnEngine.mihomo,
        platform: RoutingPlatform.desktop,
        providerRules: ruleGroupWithRules(
          provider: true,
          rules: [
            routingRule(1, RuleKind.app, 'com.my.bank', RuleOutcome.direct),
            routingRule(2, RuleKind.app, 'com.through.vpn', RuleOutcome.proxy),
          ],
        ),
        preferences: preferences(catchAll: CatchAll.proxyAll),
      );

      expect(assembled.splitTunnelingType, isNull);
      expect(assembled.splitTunnelingApps, isEmpty);
    });

    test('the split collects across both included groups', () {
      final assembled = _service.assemble(
        engine: VpnEngine.mihomo,
        platform: RoutingPlatform.android,
        userRules: ruleGroupWithRules(
          id: 1,
          rules: [
            routingRule(1, RuleKind.app, 'com.user.app', RuleOutcome.direct),
          ],
        ),
        providerRules: ruleGroupWithRules(
          id: 2,
          provider: true,
          rules: [
            routingRule(
              2,
              RuleKind.app,
              'com.provider.app',
              RuleOutcome.direct,
            ),
          ],
        ),
        preferences: preferences(overrideProviderRules: true),
      );

      expect(assembled.splitTunnelingApps, [
        'com.user.app',
        'com.provider.app',
      ]);
    });
  });

  group('per-rule support', () {
    RuleGroupWithRules mixed() => ruleGroupWithRules(
      provider: true,
      rules: [
        routingRule(1, RuleKind.app, 'com.app', RuleOutcome.direct),
        routingRule(2, RuleKind.process, 'App.exe', RuleOutcome.proxy),
        routingRule(3, RuleKind.geoip, 'ru', RuleOutcome.direct),
      ],
    );

    Map<int, bool> support(VpnEngine engine, RoutingPlatform platform) => {
      for (final s
          in _service
              .assemble(
                engine: engine,
                platform: platform,
                providerRules: mixed(),
                preferences: preferences(),
              )
              .ruleSupport)
        s.ruleId: s.supported,
    };

    test('android with mihomo: app and process and geo all supported', () {
      expect(support(VpnEngine.mihomo, RoutingPlatform.android), {
        1: true,
        2: true,
        3: true,
      });
    });

    test('android with xray: process is desktop-only so unsupported', () {
      expect(support(VpnEngine.xray, RoutingPlatform.android), {
        1: true,
        2: false,
        3: true,
      });
    });

    test('desktop with xray: process supported, app unsupported', () {
      expect(support(VpnEngine.xray, RoutingPlatform.desktop), {
        1: false,
        2: true,
        3: true,
      });
    });

    test('desktop with mihomo: process supported, app unsupported', () {
      expect(support(VpnEngine.mihomo, RoutingPlatform.desktop), {
        1: false,
        2: true,
        3: true,
      });
    });

    test('awg: process and geo unsupported, app follows the platform', () {
      expect(support(VpnEngine.awg, RoutingPlatform.android), {
        1: true,
        2: false,
        3: false,
      });
      expect(support(VpnEngine.awg, RoutingPlatform.desktop), {
        1: false,
        2: false,
        3: false,
      });
    });
  });

  group('awg pin', () {
    test('routing and domainStrategy fall away but the split survives', () {
      final assembled = _service.assemble(
        engine: VpnEngine.awg,
        platform: RoutingPlatform.android,
        providerRules: ruleGroupWithRules(
          provider: true,
          domainStrategy: 'ipifnonmatch',
          rules: [
            routingRule(1, RuleKind.geoip, 'ru', RuleOutcome.direct),
            routingRule(2, RuleKind.app, 'com.my.bank', RuleOutcome.direct),
          ],
        ),
        preferences: preferences(disableIpv6: true),
      );

      expect(assembled.routing, isNull);
      expect(assembled.domainStrategy, '');
      expect(assembled.splitTunnelingType, SplitTunnelingType.blacklist);
      expect(assembled.splitTunnelingApps, ['com.my.bank']);
    });
  });

  group('mode, kill-switches, dns and domainStrategy', () {
    test('mode maps from Catch All', () {
      expect(
        _service
            .assemble(
              engine: VpnEngine.xray,
              platform: RoutingPlatform.desktop,
              preferences: preferences(catchAll: CatchAll.directAll),
            )
            .routing!
            .mode,
        'direct-all',
      );
    });

    test('kill-switches ride VpnRouting', () {
      final routing =
          _service
              .assemble(
                engine: VpnEngine.xray,
                platform: RoutingPlatform.desktop,
                preferences: preferences(disableIpv6: true, disableUdp: true),
              )
              .routing!;

      expect(routing.disableIPv6, isTrue);
      expect(routing.disableUDP, isTrue);
      expect(routing.localNetworksDirect, isTrue);
    });

    test('dns round-trips the JSON columns and drops DoT', () {
      final assembled = _service.assemble(
        engine: VpnEngine.xray,
        platform: RoutingPlatform.desktop,
        providerRules: ruleGroupWithRules(
          provider: true,
          dnsServers:
              '["https://cloudflare-dns.com/dns-query","tls://1.1.1.1"]',
          dnsDirectServers: '["77.88.8.8"]',
        ),
        preferences: preferences(),
      );

      final dns = assembled.dns!;
      expect(dns.mode, VpnDnsMode.fakeIp);
      expect(dns.servers, ['https://cloudflare-dns.com/dns-query']);
      expect(dns.directServers, ['77.88.8.8']);
    });

    test('dns comes from the provider group, not the user group', () {
      final assembled = _service.assemble(
        engine: VpnEngine.xray,
        platform: RoutingPlatform.desktop,
        userRules: ruleGroupWithRules(id: 1, dnsServers: '["9.9.9.9"]'),
        providerRules: ruleGroupWithRules(id: 2, provider: true),
        preferences: preferences(overrideProviderRules: true),
      );

      expect(assembled.dns, isNull);
    });

    test('dns is dropped when the provider group is disabled', () {
      final assembled = _service.assemble(
        engine: VpnEngine.xray,
        platform: RoutingPlatform.desktop,
        providerRules: ruleGroupWithRules(
          provider: true,
          enabled: false,
          dnsServers: '["1.1.1.1"]',
        ),
        preferences: preferences(),
      );

      expect(assembled.dns, isNull);
    });

    test('malformed dns JSON yields empty parts, never a throw', () {
      final assembled = _service.assemble(
        engine: VpnEngine.xray,
        platform: RoutingPlatform.desktop,
        providerRules: ruleGroupWithRules(
          provider: true,
          dnsServers: 'not json',
          dnsDirectServers: '{"unexpected":"object"}',
        ),
        preferences: preferences(),
      );

      expect(assembled.dns, isNull);
    });

    test('domainStrategy passes for xray and lowercases', () {
      expect(
        _service
            .assemble(
              engine: VpnEngine.xray,
              platform: RoutingPlatform.desktop,
              providerRules: ruleGroupWithRules(
                provider: true,
                domainStrategy: 'IPIfNonMatch',
              ),
              preferences: preferences(),
            )
            .domainStrategy,
        'ipifnonmatch',
      );
    });

    test('domainStrategy is dropped for mihomo, which has none', () {
      expect(
        _service
            .assemble(
              engine: VpnEngine.mihomo,
              platform: RoutingPlatform.desktop,
              providerRules: ruleGroupWithRules(
                provider: true,
                domainStrategy: 'ipifnonmatch',
              ),
              preferences: preferences(),
            )
            .domainStrategy,
        '',
      );
    });

    test('an unknown domainStrategy is dropped', () {
      expect(
        _service
            .assemble(
              engine: VpnEngine.xray,
              platform: RoutingPlatform.desktop,
              providerRules: ruleGroupWithRules(
                provider: true,
                domainStrategy: 'bogus',
              ),
              preferences: preferences(),
            )
            .domainStrategy,
        '',
      );
    });
  });
}
