// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/data/db/app_database.dart';
import 'package:glitch/data/db/tables.dart';
import 'package:glitch/data/geo/geo_defaults.dart';
import 'package:glitch/data/geo/geo_file_tags.dart';
import 'package:glitch/data/repositories/route_target.dart';
import 'package:glitch/data/repositories/rule_repository.dart';
import 'package:glitch/data/repositories/settings_repository.dart';
import 'package:glitch/data/vpn/routing_plan.dart';
import 'package:glitch/data/vpn/routing_rules_service.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart';

import '../../support/fixtures.dart';

const _service = RoutingRulesService();

/// Plans a session over the user's groups and the providers' and assembles it.
/// Auto is a pool of the providers the groups name, so a provider group is in
/// force there as it is on its own provider's servers, and what is under test is
/// what the assembler does with the groups; [userGroupsFirst] puts the user's ahead of the providers' in reading
/// order.
AssembledRouting _assemble({
  required VpnEngine engine,
  required RoutingPlatform platform,
  List<RuleGroupWithRules> ownRules = const [],
  List<RuleGroupWithRules> providerRules = const [],
  bool userGroupsFirst = false,
  required AppPreferences preferences,
  Set<String>? installedApps,
  Set<int> geoRuleIdsWithoutFile = const {},
  ServerScope? scopeOverride,
}) {
  final ordered = [
    if (userGroupsFirst) ...ownRules,
    ...providerRules,
    if (!userGroupsFirst) ...ownRules,
  ];
  final groups = [
    for (final (index, group) in ordered.indexed)
      RuleGroupWithRules(
        group: group.group.copyWith(position: index),
        rules: group.rules,
        providerName: group.providerName,
        subscriptionOrigin: group.subscriptionOrigin,
      ),
  ];
  final ServerScope scope =
      scopeOverride ??
      (providerRules.length != 1
          ? EveryProviderServers({
            for (final group in providerRules) group.group.providerId!,
          })
          : ProviderServers(providerRules.single.group.providerId!));
  final plan = planRouting(
    groups: groups,
    scope: scope,
    depth: RoutingDepth.advanced,
    preferences: preferences,
    engine: engine,
  );
  return _service.assemble(
    engine: engine,
    platform: platform,
    plan: plan,
    preferences: preferences,
    installedApps: installedApps,
    geoRuleIdsWithoutFile: geoRuleIdsWithoutFile,
  );
}

/// Every app the groups name, as the installed set of a device that has them.
Set<String> _namedApps(List<RuleGroupWithRules> groups) => {
  for (final group in groups)
    for (final rule in group.rules)
      if (rule.kind == RuleKind.app) rule.value.trim(),
};

void main() {
  for (final engine in VpnEngine.values) {
    for (final platform in RoutingPlatform.values) {
      for (final mode in ConnectionMode.values) {
        test(
          '$engine $platform $mode carries only the applicable app rules',
          () {
            final android = platform == RoutingPlatform.android;
            final tunnel = mode == ConnectionMode.vpn;
            final assembled = _assemble(
              engine: engine,
              platform: platform,
              preferences: preferences(
                connectionMode: mode,
                catchAll: CatchAll.directAll,
              ),
              installedApps: {'example.app'},
              ownRules: [
                ruleGroupWithRules(
                  id: 1,
                  rules: [
                    routingRule(
                      1,
                      RuleKind.app,
                      'example.app',
                      RuleOutcome.proxy,
                    ),
                    routingRule(
                      2,
                      RuleKind.process,
                      'example.exe',
                      RuleOutcome.proxy,
                    ),
                  ],
                ),
              ],
            );
            expect(
              assembled.routing!.mode,
              android && tunnel ? 'proxy-all' : 'direct-all',
            );
            expect(
              assembled.catchAll,
              android && tunnel ? CatchAll.proxyAll : CatchAll.directAll,
            );
            expect(
              assembled.splitTunnelingApps,
              android && tunnel ? ['example.app'] : isEmpty,
            );
            expect(assembled.ruleSupport.map((rule) => rule.support), [
              if (android)
                tunnel
                    ? RuleSupportState.supported
                    : RuleSupportState.requiresTunnel
              else
                RuleSupportState.notCarried,
              android
                  ? RuleSupportState.notCarried
                  : RuleSupportState.supported,
            ]);
            if (!android) {
              expect(assembled.routing!.tiers.single.proxy, [
                'process:example.exe',
              ]);
            }
          },
        );
      }
    }
  }

  group('tier order and inclusion', () {
    test('the user tier precedes the provider tier when override is on', () {
      final assembled = _assemble(
        engine: VpnEngine.xray,
        platform: RoutingPlatform.desktop,
        ownRules: [
          ruleGroupWithRules(
            id: 1,
            rules: [
              routingRule(
                1,
                RuleKind.domain,
                'user.example',
                RuleOutcome.proxy,
              ),
            ],
          ),
        ],
        providerRules: [
          ruleGroupWithRules(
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
        ],
        userGroupsFirst: true,
        preferences: preferences(),
      );

      final tiers = assembled.routing!.tiers;
      expect(tiers, hasLength(2));
      expect(tiers[0].proxy, ['domain:user.example']);
      expect(tiers[1].proxy, ['domain:provider.example']);
    });

    test('the provider tier precedes the user tier when override is off', () {
      final assembled = _assemble(
        engine: VpnEngine.xray,
        platform: RoutingPlatform.desktop,
        ownRules: [
          ruleGroupWithRules(
            id: 1,
            rules: [
              routingRule(
                1,
                RuleKind.domain,
                'user.example',
                RuleOutcome.proxy,
              ),
            ],
          ),
        ],
        providerRules: [
          ruleGroupWithRules(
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
        ],
        preferences: preferences(),
      );

      final tiers = assembled.routing!.tiers;
      expect(tiers, hasLength(2));
      expect(tiers[0].proxy, ['domain:provider.example']);
      expect(tiers[1].proxy, ['domain:user.example']);
    });

    test('the user tier is absent when the user group is disabled', () {
      final assembled = _assemble(
        engine: VpnEngine.xray,
        platform: RoutingPlatform.desktop,
        ownRules: [
          ruleGroupWithRules(
            id: 1,
            enabled: false,
            rules: [
              routingRule(
                1,
                RuleKind.domain,
                'user.example',
                RuleOutcome.proxy,
              ),
            ],
          ),
        ],
        providerRules: [
          ruleGroupWithRules(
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
        ],
        userGroupsFirst: true,
        preferences: preferences(),
      );

      expect(assembled.routing!.tiers, hasLength(1));
      expect(assembled.routing!.tiers.single.proxy, [
        'domain:provider.example',
      ]);
    });

    test('the provider tier is absent when disabled', () {
      final assembled = _assemble(
        engine: VpnEngine.xray,
        platform: RoutingPlatform.desktop,
        ownRules: [
          ruleGroupWithRules(
            id: 1,
            rules: [
              routingRule(
                1,
                RuleKind.domain,
                'user.example',
                RuleOutcome.proxy,
              ),
            ],
          ),
        ],
        providerRules: [
          ruleGroupWithRules(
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
        ],
        userGroupsFirst: true,
        preferences: preferences(),
      );

      expect(assembled.routing!.tiers, hasLength(1));
      expect(assembled.routing!.tiers.single.proxy, ['domain:user.example']);
    });

    test('no group leaves routing with mode and switches but no tiers', () {
      final assembled = _assemble(
        engine: VpnEngine.mihomo,
        platform: RoutingPlatform.android,
        preferences: preferences(disableUdp: true),
      );

      expect(assembled.routing, isNotNull);
      expect(assembled.routing!.tiers, isEmpty);
      expect(assembled.routing!.mode, 'proxy-all');
      expect(assembled.routing!.disableUDP, isTrue);
    });

    test(
      'the user tier applies without override when there is no provider',
      () {
        final assembled = _assemble(
          engine: VpnEngine.xray,
          platform: RoutingPlatform.desktop,
          ownRules: [
            ruleGroupWithRules(
              id: 1,
              rules: [
                routingRule(
                  1,
                  RuleKind.domain,
                  'user.example',
                  RuleOutcome.proxy,
                ),
              ],
            ),
          ],
          providerRules: const [],
          preferences: preferences(),
        );

        expect(assembled.routing!.tiers, hasLength(1));
        expect(assembled.routing!.tiers.single.proxy, ['domain:user.example']);
      },
    );
  });

  group('bucketing and matcher rendering', () {
    test('each kind renders to its matcher and ip is bare', () {
      final assembled = _assemble(
        engine: VpnEngine.xray,
        platform: RoutingPlatform.desktop,
        providerRules: [
          ruleGroupWithRules(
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
              routingRule(
                6,
                RuleKind.regexp,
                r'.*\.example',
                RuleOutcome.proxy,
              ),
              routingRule(
                7,
                RuleKind.process,
                'Discord.exe',
                RuleOutcome.proxy,
              ),
              routingRule(8, RuleKind.ip, '10.0.0.0/8', RuleOutcome.proxy),
            ],
          ),
        ],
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

    test('a stored matcher the core would refuse never reaches a tier', () {
      final assembled = _assemble(
        engine: VpnEngine.xray,
        platform: RoutingPlatform.desktop,
        providerRules: [
          ruleGroupWithRules(
            provider: true,
            rules: [
              routingRule(1, RuleKind.keyword, 'domain:x', RuleOutcome.proxy),
              routingRule(2, RuleKind.geoip, 'рф', RuleOutcome.proxy),
              routingRule(3, RuleKind.domain, 'example.com', RuleOutcome.proxy),
            ],
          ),
        ],
        preferences: preferences(),
      );

      expect(assembled.routing!.tiers.single.proxy, ['domain:example.com']);
    });

    test('a stored rule the form would refuse is handed to the core', () {
      final assembled = _assemble(
        engine: VpnEngine.mihomo,
        platform: RoutingPlatform.desktop,
        ownRules: [
          ruleGroupWithRules(
            rules: [
              routingRule(1, RuleKind.regexp, r'^(?!a).*', RuleOutcome.reject),
              routingRule(2, RuleKind.ip, '010.0.0.0/8', RuleOutcome.reject),
            ],
          ),
        ],
        providerRules: const [],
        preferences: preferences(),
      );

      expect(assembled.routing!.tiers.single.block, [
        r'regexp:^(?!a).*',
        '010.0.0.0/8',
      ]);
    });

    test('outcomes bucket into block, direct and proxy', () {
      final assembled = _assemble(
        engine: VpnEngine.xray,
        platform: RoutingPlatform.desktop,
        providerRules: [
          ruleGroupWithRules(
            provider: true,
            rules: [
              routingRule(1, RuleKind.geosite, 'ads', RuleOutcome.reject),
              routingRule(2, RuleKind.geoip, 'ru', RuleOutcome.direct),
              routingRule(3, RuleKind.domain, 'example.com', RuleOutcome.proxy),
            ],
          ),
        ],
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
      final assembled = _assemble(
        engine: VpnEngine.mihomo,
        platform: RoutingPlatform.android,
        providerRules: [
          ruleGroupWithRules(
            provider: true,
            rules: [
              routingRule(1, RuleKind.app, 'com.my.bank', RuleOutcome.direct),
              routingRule(2, RuleKind.app, 'com.skipped', RuleOutcome.proxy),
            ],
          ),
        ],
        preferences: preferences(catchAll: CatchAll.proxyAll),
      );

      expect(assembled.splitTunnelingType, SplitTunnelingType.blacklist);
      expect(assembled.splitTunnelingApps, ['com.my.bank']);
    });

    test('direct-all makes a whitelist and app→proxy is meaningful', () {
      final assembled = _assemble(
        engine: VpnEngine.mihomo,
        platform: RoutingPlatform.android,
        providerRules: [
          ruleGroupWithRules(
            provider: true,
            rules: [
              routingRule(
                1,
                RuleKind.app,
                'com.through.vpn',
                RuleOutcome.proxy,
              ),
              routingRule(2, RuleKind.app, 'com.skipped', RuleOutcome.direct),
            ],
          ),
        ],
        preferences: preferences(catchAll: CatchAll.directAll),
        installedApps: {'com.through.vpn', 'com.skipped'},
      );

      expect(assembled.splitTunnelingType, SplitTunnelingType.whitelist);
      expect(assembled.splitTunnelingApps, ['com.through.vpn']);
    });

    group('a whitelist holds installed apps only', () {
      AssembledRouting assembleWith(
        CatchAll catchAll,
        List<RuleGroupWithRules> providerRules,
        Set<String>? installedApps,
      ) => _assemble(
        engine: VpnEngine.xray,
        platform: RoutingPlatform.android,
        providerRules: providerRules,
        preferences: preferences(catchAll: catchAll),
        installedApps: installedApps,
      );

      RuleGroupWithRules onList(List<String> apps) => ruleGroupWithRules(
        id: 9,
        provider: true,
        rules: [
          for (final (index, app) in apps.indexed)
            routingRule(
              90 + index,
              RuleKind.app,
              app,
              RuleOutcome.proxy,
              fromAppList: true,
            ),
        ],
      );

      test('a mixed list keeps the installed apps', () {
        final assembled = assembleWith(
          CatchAll.directAll,
          [
            onList(['com.absent', 'com.present']),
          ],
          {'com.present'},
        );

        expect(assembled.splitTunnelingType, SplitTunnelingType.whitelist);
        expect(assembled.splitTunnelingApps, ['com.present']);
      });

      test('direct-all app→proxy rules for absent apps give no whitelist', () {
        final assembled = assembleWith(
          CatchAll.directAll,
          [
            ruleGroupWithRules(
              provider: true,
              rules: [
                routingRule(1, RuleKind.app, 'com.absent', RuleOutcome.proxy),
              ],
            ),
          ],
          {'com.other'},
        );

        expect(assembled.splitTunnelingType, isNull);
        expect(assembled.splitTunnelingApps, isEmpty);
      });

      test(
        'the packages asked about are those a rule sends through the tunnel',
        () {
          final packages = RoutingRulesService.packagesSentThroughTunnel([
            ruleGroupWithRules(
              rules: [
                routingRule(1, RuleKind.app, ' com.in ', RuleOutcome.proxy),
                routingRule(2, RuleKind.app, 'com.out', RuleOutcome.direct),
                routingRule(
                  3,
                  RuleKind.domain,
                  'example.com',
                  RuleOutcome.proxy,
                ),
                routingRule(4, RuleKind.app, ' ', RuleOutcome.proxy),
              ],
            ),
          ]);

          expect(packages, {'com.in'});
        },
      );

      test('the installed apps are needed only where a whitelist can form', () {
        RuleGroupWithRules group(
          RuleOutcome outcome, {
          bool provider = false,
        }) => ruleGroupWithRules(
          provider: provider,
          rules: [routingRule(1, RuleKind.app, 'com.app', outcome)],
        );

        InstalledAppsNeed need(RuleGroupWithRules g, CatchAll catchAll) =>
            RoutingRulesService.installedAppsNeed([g], catchAll);

        expect(
          need(group(RuleOutcome.direct), CatchAll.directAll),
          InstalledAppsNeed.none,
        );
        expect(
          need(group(RuleOutcome.proxy, provider: true), CatchAll.directAll),
          InstalledAppsNeed.fallbackOnUnknown,
        );
        expect(
          need(group(RuleOutcome.proxy), CatchAll.proxyAll),
          InstalledAppsNeed.none,
        );
        expect(
          need(group(RuleOutcome.proxy), CatchAll.directAll),
          InstalledAppsNeed.refuseOnUnknown,
        );
      });

      test('an unknown installed list gives no whitelist', () {
        final assembled = assembleWith(CatchAll.directAll, [
          onList(['com.present']),
        ], null);

        expect(assembled.splitTunnelingType, isNull);
        expect(assembled.splitTunnelingApps, isEmpty);
      });
    });

    group('an app named by several groups', () {
      AssembledRouting splitOf(
        CatchAll catchAll, {
        required List<RuleGroupWithRules> own,
        List<RuleGroupWithRules> providers = const [],
        bool overrideProviderRules = false,
      }) => _assemble(
        engine: VpnEngine.mihomo,
        platform: RoutingPlatform.android,
        ownRules: own,
        providerRules: providers,
        userGroupsFirst: overrideProviderRules,
        preferences: preferences(catchAll: catchAll),
        installedApps: _namedApps([...own, ...providers]),
      );

      List<String> appsOf(
        CatchAll catchAll, {
        required List<RuleGroupWithRules> own,
        List<RuleGroupWithRules> providers = const [],
        bool overrideProviderRules = false,
      }) =>
          splitOf(
            catchAll,
            own: own,
            providers: providers,
            overrideProviderRules: overrideProviderRules,
          ).splitTunnelingApps;

      RuleGroupWithRules appGroup(
        int id,
        RuleOutcome outcome, {
        bool provider = false,
        String app = 'com.bank',
        bool fromAppList = false,
      }) => ruleGroupWithRules(
        id: id,
        provider: provider,
        isDefault: !provider && id == 1,
        rules: [
          routingRule(id, RuleKind.app, app, outcome, fromAppList: fromAppList),
        ],
      );

      test('is decided by the highest group, in proxy-all', () {
        // A lower group's app→direct does not take the app out of the tunnel
        // against a higher group's app→proxy.
        expect(
          appsOf(
            CatchAll.proxyAll,
            own: [
              appGroup(1, RuleOutcome.proxy),
              appGroup(2, RuleOutcome.direct),
            ],
          ),
          isEmpty,
        );
        expect(
          appsOf(
            CatchAll.proxyAll,
            own: [
              appGroup(1, RuleOutcome.direct),
              appGroup(2, RuleOutcome.proxy),
            ],
          ),
          ['com.bank'],
        );
      });

      test('is decided by the highest group, in direct-all', () {
        expect(
          appsOf(
            CatchAll.directAll,
            own: [
              appGroup(1, RuleOutcome.direct),
              appGroup(2, RuleOutcome.proxy),
            ],
          ),
          isEmpty,
        );
        expect(
          appsOf(
            CatchAll.directAll,
            own: [
              appGroup(1, RuleOutcome.proxy),
              appGroup(2, RuleOutcome.direct),
            ],
          ),
          ['com.bank'],
        );
      });

      test('is decided across the user\'s and a provider\'s groups', () {
        final provider = appGroup(9, RuleOutcome.direct, provider: true);

        expect(
          appsOf(
            CatchAll.proxyAll,
            own: [appGroup(1, RuleOutcome.proxy)],
            providers: [provider],
            overrideProviderRules: true,
          ),
          isEmpty,
        );
        expect(
          appsOf(
            CatchAll.proxyAll,
            own: [appGroup(1, RuleOutcome.proxy)],
            providers: [provider],
          ),
          ['com.bank'],
        );
      });

      test('is decided by its first rule within one group', () {
        final group = ruleGroupWithRules(
          rules: [
            routingRule(1, RuleKind.app, 'com.bank', RuleOutcome.proxy),
            routingRule(2, RuleKind.app, 'com.bank', RuleOutcome.direct),
          ],
        );

        expect(appsOf(CatchAll.proxyAll, own: [group]), isEmpty);
      });

      test('keeps the other apps of a lower group', () {
        final lower = ruleGroupWithRules(
          id: 2,
          isDefault: false,
          rules: [
            routingRule(3, RuleKind.app, 'com.bank', RuleOutcome.direct),
            routingRule(4, RuleKind.app, 'com.other', RuleOutcome.direct),
          ],
        );

        expect(
          appsOf(
            CatchAll.proxyAll,
            own: [appGroup(1, RuleOutcome.proxy), lower],
          ),
          ['com.other'],
        );
      });

      group("a provider's app list", () {
        RuleGroupWithRules listed(RuleOutcome outcome, {bool enabled = true}) =>
            ruleGroupWithRules(
              id: 9,
              provider: true,
              enabled: enabled,
              rules: [
                for (final (index, app) in ['com.a.one', 'com.b.two'].indexed)
                  routingRule(
                    90 + index,
                    RuleKind.app,
                    app,
                    outcome,
                    fromAppList: true,
                  ),
              ],
            );
        final provider = listed(RuleOutcome.proxy).group.providerId!;
        // An app the user keeps out in one mode and lets in in the other.
        final mine = {
          CatchAll.proxyAll: appGroup(1, RuleOutcome.direct, app: 'com.mine'),
          CatchAll.directAll: appGroup(1, RuleOutcome.proxy, app: 'com.mine'),
        };

        for (final (where, scope) in [
          ('its own Auto', ProviderServers(provider)),
          (
            'Auto or Favourites over it alone',
            EveryProviderServers({provider}),
          ),
        ]) {
          for (final (mode, catchAll, outcome, type, apps) in [
            (
              'on',
              CatchAll.proxyAll,
              RuleOutcome.proxy,
              SplitTunnelingType.blacklist,
              ['com.mine'],
            ),
            (
              'bypass',
              CatchAll.proxyAll,
              RuleOutcome.direct,
              SplitTunnelingType.blacklist,
              ['com.mine', 'com.a.one', 'com.b.two'],
            ),
            (
              'on',
              CatchAll.directAll,
              RuleOutcome.proxy,
              SplitTunnelingType.whitelist,
              ['com.mine', 'com.a.one', 'com.b.two'],
            ),
            (
              'bypass',
              CatchAll.directAll,
              RuleOutcome.direct,
              SplitTunnelingType.whitelist,
              ['com.mine'],
            ),
          ]) {
            test('`$mode` fits itself to ${catchAll.name} under $where', () {
              final own = mine[catchAll]!;
              final assembled = _assemble(
                engine: VpnEngine.mihomo,
                platform: RoutingPlatform.android,
                ownRules: [own],
                providerRules: [listed(outcome)],
                scopeOverride: scope,
                userGroupsFirst: true,
                preferences: preferences(catchAll: catchAll),
                installedApps: {'com.mine', 'com.a.one', 'com.b.two'},
              );

              expect(assembled.splitTunnelingType, type);
              expect(assembled.splitTunnelingApps, apps);
            });
          }
        }

        test('alone in proxy-all, `on` leaves every app in the tunnel', () {
          final assembled = splitOf(
            CatchAll.proxyAll,
            own: const [],
            providers: [listed(RuleOutcome.proxy)],
          );

          expect(assembled.splitTunnelingType, isNull);
          expect(assembled.catchAll, CatchAll.proxyAll);
        });

        test(
          'meets the user\'s rule for the same app by the groups\' order',
          () {
            List<String> appsWhere({required bool userFirst}) => appsOf(
              CatchAll.directAll,
              own: [appGroup(1, RuleOutcome.direct, app: 'com.a.one')],
              providers: [listed(RuleOutcome.proxy)],
              overrideProviderRules: userFirst,
            );

            expect(appsWhere(userFirst: true), ['com.b.two']);
            expect(appsWhere(userFirst: false), ['com.a.one', 'com.b.two']);
          },
        );

        group('in direct-all', () {
          RuleGroupWithRules site(
            RuleOutcome outcome, {
            bool provider = false,
            RuleKind kind = RuleKind.domain,
          }) => ruleGroupWithRules(
            id: provider ? 8 : 2,
            provider: provider,
            isDefault: false,
            rules: [routingRule(20, kind, 'mine.example', outcome)],
          );

          AssembledRouting sessionOf(
            List<RuleGroupWithRules> own, {
            RuleOutcome outcome = RuleOutcome.proxy,
            List<RuleGroupWithRules> moreOfProvider = const [],
            ServerScope? scope,
            bool userFirst = true,
            Set<String> installed = const {'com.a.one', 'com.b.two'},
          }) => _assemble(
            engine: VpnEngine.mihomo,
            platform: RoutingPlatform.android,
            ownRules: own,
            providerRules: [listed(outcome), ...moreOfProvider],
            scopeOverride: scope ?? ProviderServers(provider),
            userGroupsFirst: userFirst,
            preferences: preferences(catchAll: CatchAll.directAll),
            installedApps: installed,
          );

          test(
            'gives way to the sites the user sends through the VPN or blocks',
            () {
              for (final scope in [
                ProviderServers(provider),
                EveryProviderServers({provider}),
              ]) {
                for (final outcome in [
                  RuleOutcome.proxy,
                  RuleOutcome.route,
                  RuleOutcome.reject,
                ]) {
                  for (final userFirst in [true, false]) {
                    final session = sessionOf(
                      [site(outcome)],
                      scope: scope,
                      userFirst: userFirst,
                    );

                    expect(session.splitTunnelingType, isNull);
                    expect(session.splitTunnelingApps, isEmpty);
                    expect(session.catchAll, CatchAll.directAll);
                  }
                }
              }
            },
          );

          test('gives way where the user\'s own app is not installed', () {
            final own = [
              appGroup(1, RuleOutcome.proxy, app: 'com.mine'),
              site(RuleOutcome.proxy),
            ];

            expect(sessionOf(own).splitTunnelingApps, isEmpty);
            expect(
              sessionOf(
                own,
                installed: {'com.mine', 'com.a.one', 'com.b.two'},
              ).splitTunnelingApps,
              ['com.mine', 'com.a.one', 'com.b.two'],
            );
          });

          test('stands beside rules that need no other app in the tunnel', () {
            for (final own in [
              [site(RuleOutcome.direct)],
              [site(RuleOutcome.proxy, kind: RuleKind.process)],
            ]) {
              expect(sessionOf(own).splitTunnelingApps, [
                'com.a.one',
                'com.b.two',
              ]);
            }
            expect(
              sessionOf(
                const [],
                moreOfProvider: [site(RuleOutcome.proxy, provider: true)],
              ).splitTunnelingApps,
              ['com.a.one', 'com.b.two'],
            );
          });

          test('`bypass` read first keeps the user\'s app in the tunnel', () {
            final session = sessionOf(
              [appGroup(1, RuleOutcome.proxy, app: 'com.a.one')],
              outcome: RuleOutcome.direct,
              userFirst: false,
            );

            expect(session.splitTunnelingApps, ['com.a.one']);
          });
        });

        test('is out with its group', () {
          for (final (catchAll, outcome) in [
            (CatchAll.directAll, RuleOutcome.proxy),
            (CatchAll.proxyAll, RuleOutcome.direct),
          ]) {
            final off = splitOf(
              catchAll,
              own: const [],
              providers: [listed(outcome, enabled: false)],
            );
            final amongOthers = _assemble(
              engine: VpnEngine.mihomo,
              platform: RoutingPlatform.android,
              providerRules: [listed(outcome)],
              scopeOverride: EveryProviderServers({provider, provider + 1}),
              preferences: preferences(catchAll: catchAll),
              installedApps: {'com.a.one', 'com.b.two'},
            );

            expect(off.splitTunnelingApps, isEmpty, reason: '$catchAll');
            expect(
              amongOthers.splitTunnelingApps,
              isEmpty,
              reason: '$catchAll',
            );
          }
        });
      });

      test("this app's own package is in neither list, from any rule", () {
        for (final (catchAll, outcome) in [
          (CatchAll.directAll, RuleOutcome.proxy),
          (CatchAll.proxyAll, RuleOutcome.direct),
        ]) {
          final apps = appsOf(
            catchAll,
            own: [
              appGroup(1, outcome, app: 'io.github.glitchvpn.glitch'),
              appGroup(2, outcome, app: 'io.github.glitchvpn.glitch.debug'),
              appGroup(3, outcome, app: 'com.a.one'),
            ],
          );

          expect(apps, ['com.a.one'], reason: '$catchAll');
        }
      });
    });

    test('app rules never enter a tier', () {
      final assembled = _assemble(
        engine: VpnEngine.xray,
        platform: RoutingPlatform.android,
        providerRules: [
          ruleGroupWithRules(
            provider: true,
            rules: [
              routingRule(1, RuleKind.app, 'com.my.bank', RuleOutcome.direct),
            ],
          ),
        ],
        preferences: preferences(),
      );

      expect(assembled.routing!.tiers, isEmpty);
      expect(assembled.splitTunnelingApps, ['com.my.bank']);
    });

    test('no app rule leaves split tunneling unset', () {
      final assembled = _assemble(
        engine: VpnEngine.xray,
        platform: RoutingPlatform.android,
        providerRules: [
          ruleGroupWithRules(
            provider: true,
            rules: [
              routingRule(1, RuleKind.domain, 'example.com', RuleOutcome.proxy),
            ],
          ),
        ],
        preferences: preferences(),
      );

      expect(assembled.splitTunnelingType, isNull);
      expect(assembled.splitTunnelingApps, isEmpty);
    });

    test('desktop produces no split tunneling even with app rules', () {
      final assembled = _assemble(
        engine: VpnEngine.mihomo,
        platform: RoutingPlatform.desktop,
        providerRules: [
          ruleGroupWithRules(
            provider: true,
            rules: [
              routingRule(1, RuleKind.app, 'com.my.bank', RuleOutcome.direct),
              routingRule(
                2,
                RuleKind.app,
                'com.through.vpn',
                RuleOutcome.proxy,
              ),
            ],
          ),
        ],
        preferences: preferences(catchAll: CatchAll.proxyAll),
      );

      expect(assembled.splitTunnelingType, isNull);
      expect(assembled.splitTunnelingApps, isEmpty);
    });

    group('a provider\'s bypassed apps', () {
      final bypassed = [
        ruleGroupWithRules(
          provider: true,
          rules: [
            routingRule(1, RuleKind.app, 'com.first.app', RuleOutcome.direct),
            routingRule(2, RuleKind.app, 'com.second.app', RuleOutcome.direct),
          ],
        ),
      ];

      for (final engine in VpnEngine.values) {
        test('leave the tunnel on Android under ${engine.name}', () {
          final assembled = _assemble(
            engine: engine,
            platform: RoutingPlatform.android,
            providerRules: bypassed,
            preferences: preferences(catchAll: CatchAll.proxyAll),
          );

          expect(assembled.splitTunnelingType, SplitTunnelingType.blacklist);
          expect(assembled.splitTunnelingApps, [
            'com.first.app',
            'com.second.app',
          ]);
        });

        test('are skipped on Windows under ${engine.name}', () {
          final assembled = _assemble(
            engine: engine,
            platform: RoutingPlatform.desktop,
            providerRules: bypassed,
            preferences: preferences(catchAll: CatchAll.proxyAll),
          );

          expect(assembled.splitTunnelingType, isNull);
          expect(assembled.splitTunnelingApps, isEmpty);
          expect(
            assembled.routing?.tiers.expand(
              (tier) => [...tier.block, ...tier.direct, ...tier.proxy],
            ),
            anyOf(isNull, isEmpty),
          );
        });
      }
    });

    test('the split collects across both included groups', () {
      final assembled = _assemble(
        engine: VpnEngine.mihomo,
        platform: RoutingPlatform.android,
        ownRules: [
          ruleGroupWithRules(
            id: 1,
            rules: [
              routingRule(1, RuleKind.app, 'com.user.app', RuleOutcome.direct),
            ],
          ),
        ],
        providerRules: [
          ruleGroupWithRules(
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
        ],
        userGroupsFirst: true,
        preferences: preferences(),
      );

      expect(assembled.splitTunnelingApps, [
        'com.user.app',
        'com.provider.app',
      ]);
    });

    test('app rules apply without override when there is no provider', () {
      final assembled = _assemble(
        engine: VpnEngine.mihomo,
        platform: RoutingPlatform.android,
        ownRules: [
          ruleGroupWithRules(
            id: 1,
            rules: [
              routingRule(1, RuleKind.app, 'com.user.app', RuleOutcome.direct),
            ],
          ),
        ],
        providerRules: const [],
        preferences: preferences(),
      );

      expect(assembled.splitTunnelingType, SplitTunnelingType.blacklist);
      expect(assembled.splitTunnelingApps, ['com.user.app']);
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
          in _assemble(
            engine: engine,
            platform: platform,
            providerRules: [mixed()],
            preferences: preferences(),
          ).ruleSupport)
        s.ruleId: s.support == RuleSupportState.supported,
    };

    test('android with mihomo: process has no equivalent', () {
      expect(support(VpnEngine.mihomo, RoutingPlatform.android), {
        1: true,
        2: false,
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

    test('a rule left out for its geo file is listed with that reason beside '
        'the rules the engine carries', () {
      final assembled = _assemble(
        engine: VpnEngine.xray,
        platform: RoutingPlatform.desktop,
        ownRules: [
          ruleGroupWithRules(
            rules: [
              routingRule(1, RuleKind.domain, 'a.example', RuleOutcome.proxy),
            ],
          ),
        ],
        preferences: preferences(),
        geoRuleIdsWithoutFile: {7},
      );

      expect(
        {for (final s in assembled.ruleSupport) s.ruleId: s.support},
        {1: RuleSupportState.supported, 7: RuleSupportState.geoFileMissing},
      );
    });
  });

  group('mode and kill-switches', () {
    test('mode maps from Catch All', () {
      expect(
        _assemble(
          engine: VpnEngine.xray,
          platform: RoutingPlatform.desktop,
          preferences: preferences(catchAll: CatchAll.directAll),
        ).routing!.mode,
        'direct-all',
      );
    });

    group('a whitelisted tun proxies what enters it', () {
      AssembledRouting assembleListedApp({
        required VpnEngine engine,
        required Set<String> installedApps,
        List<RoutingRule> rules = const [],
        RoutingPlatform platform = RoutingPlatform.android,
      }) => _assemble(
        engine: engine,
        platform: platform,
        ownRules: [
          ruleGroupWithRules(
            rules: [
              routingRule(1, RuleKind.app, 'com.listed', RuleOutcome.proxy),
              ...rules,
            ],
          ),
        ],
        preferences: preferences(catchAll: CatchAll.directAll),
        installedApps: installedApps,
      );

      for (final engine in [VpnEngine.xray, VpnEngine.mihomo]) {
        test('direct-all with a whitelist routes to the server on $engine', () {
          final assembled = assembleListedApp(
            engine: engine,
            installedApps: {'com.listed'},
          );

          expect(assembled.splitTunnelingType, SplitTunnelingType.whitelist);
          expect(assembled.routing!.mode, 'proxy-all');
        });
      }

      test("the user's other rules still apply to the listed app", () {
        final assembled = assembleListedApp(
          engine: VpnEngine.mihomo,
          installedApps: {'com.listed'},
          rules: [
            routingRule(2, RuleKind.domain, 'bank.example', RuleOutcome.direct),
            routingRule(3, RuleKind.domain, 'ads.example', RuleOutcome.reject),
          ],
        );

        final tier = assembled.routing!.tiers.single;
        expect(tier.direct, ['domain:bank.example']);
        expect(tier.block, ['domain:ads.example']);
      });

      test('no installed app left keeps direct-all for every app', () {
        final assembled = assembleListedApp(
          engine: VpnEngine.xray,
          installedApps: {},
        );

        expect(assembled.splitTunnelingType, isNull);
        expect(assembled.routing!.mode, 'direct-all');
      });

      test('desktop keeps the mode: its apps are process rules', () {
        final assembled = assembleListedApp(
          engine: VpnEngine.xray,
          installedApps: {'com.listed'},
          platform: RoutingPlatform.desktop,
        );

        expect(assembled.routing!.mode, 'direct-all');
      });
    });

    test('kill-switches ride VpnRouting', () {
      final routing =
          _assemble(
            engine: VpnEngine.xray,
            platform: RoutingPlatform.desktop,
            preferences: preferences(disableIpv6: true, disableUdp: true),
          ).routing!;

      expect(routing.disableIPv6, isTrue);
      expect(routing.disableUDP, isTrue);
      expect(routing.localNetworksDirect, isTrue);
    });

    // The device link reaches a peer on the LAN while a tunnel is up,
    // and depends on private ranges staying off the TUN on every engine.
    test('the LAN stays off the tunnel on every engine and platform', () {
      for (final engine in [VpnEngine.xray, VpnEngine.mihomo]) {
        for (final platform in RoutingPlatform.values) {
          final routing =
              _assemble(
                engine: engine,
                platform: platform,
                preferences: preferences(),
              ).routing!;
          expect(
            routing.localNetworksDirect,
            isTrue,
            reason: '$engine on $platform',
          );
        }
      }
    });
  });

  group('offerable rule kinds', () {
    test('Android offers app and withholds process', () {
      final kinds = offerableRuleKinds(RoutingPlatform.android);
      expect(kinds, contains(RuleKind.app));
      expect(kinds, isNot(contains(RuleKind.process)));
    });

    test('desktop offers process and withholds app', () {
      final kinds = offerableRuleKinds(RoutingPlatform.desktop);
      expect(kinds, contains(RuleKind.process));
      expect(kinds, isNot(contains(RuleKind.app)));
    });

    test('every non-platform kind is offered on both', () {
      const shared = {
        RuleKind.domain,
        RuleKind.full,
        RuleKind.keyword,
        RuleKind.regexp,
        RuleKind.ip,
        RuleKind.geosite,
        RuleKind.geoip,
      };
      expect(offerableRuleKinds(RoutingPlatform.android).toSet(), {
        ...shared,
        RuleKind.app,
      });
      expect(offerableRuleKinds(RoutingPlatform.desktop).toSet(), {
        ...shared,
        RuleKind.process,
      });
    });
  });

  group('several groups of the user\'s own', () {
    RuleGroupWithRules linked(
      int id, {
      bool enabled = true,
      String? domainStrategy,
      String? dnsServers,
      String? dnsDirectServers,
      String? geoipUrl,
      List<RoutingRule> rules = const [],
    }) => ruleGroupWithRules(
      id: id,
      isDefault: false,
      name: 'Linked $id',
      enabled: enabled,
      domainStrategy: domainStrategy,
      dnsServers: dnsServers,
      dnsDirectServers: dnsDirectServers,
      geoipUrl: geoipUrl,
      rules: rules,
    );

    AssembledRouting assemble(
      List<RuleGroupWithRules> own, {
      List<RuleGroupWithRules> providers = const [],
      AppPreferences? settings,
      VpnEngine engine = VpnEngine.xray,
    }) => _assemble(
      engine: engine,
      platform: RoutingPlatform.desktop,
      ownRules: own,
      providerRules: providers,
      preferences: settings ?? preferences(),
    );

    test('each becomes a tier, in the order they are kept', () {
      final assembled = assemble([
        ruleGroupWithRules(
          id: 1,
          rules: [
            routingRule(1, RuleKind.domain, 'a.example', RuleOutcome.proxy),
          ],
        ),
        linked(
          2,
          rules: [
            routingRule(2, RuleKind.domain, 'b.example', RuleOutcome.direct),
          ],
        ),
        linked(
          3,
          rules: [
            routingRule(3, RuleKind.domain, 'c.example', RuleOutcome.reject),
          ],
        ),
      ]);

      final tiers = assembled.routing!.tiers;
      expect(tiers[0].proxy, ['domain:a.example']);
      expect(tiers[1].direct, ['domain:b.example']);
      expect(tiers[2].block, ['domain:c.example']);
    });

    test('a linked group\'s geo address is not the file a group naming none '
        'reads', () {
      final geo = resolveGeoInputs([
        ruleGroupWithRules(
          id: 1,
          rules: [routingRule(1, RuleKind.geoip, 'ru', RuleOutcome.reject)],
        ),
        linked(
          2,
          geoipUrl: 'https://linked.example/geoip.dat',
          rules: [routingRule(2, RuleKind.geoip, 'cn', RuleOutcome.reject)],
        ),
      ]);

      expect(
        {for (final file in geo.geoip) file.url: file.tags},
        {
          builtInGeoip.url: {'ru'},
          'https://linked.example/geoip.dat': {'cn'},
        },
      );
    });
  });

  group('resolveGeoRules', () {
    const nsA = 'gaaaaaaaaaaaa_';
    const nsB = 'gbbbbbbbbbbbb_';
    final groups = [
      ruleGroupWithRules(
        rules: [
          routingRule(1, RuleKind.geoip, 'ru', RuleOutcome.direct),
          routingRule(2, RuleKind.geoip, 'de', RuleOutcome.direct),
          routingRule(3, RuleKind.geoip, '!RU', RuleOutcome.proxy),
          routingRule(4, RuleKind.geosite, 'google@ads', RuleOutcome.reject),
          routingRule(5, RuleKind.geosite, 'missing', RuleOutcome.proxy),
          routingRule(6, RuleKind.domain, 'missing', RuleOutcome.proxy),
        ],
      ),
    ];
    final inputs = resolveGeoInputs(groups);

    for (final engine in [VpnEngine.xray, VpnEngine.mihomo]) {
      test('a rule whose tag the file lacks does not reach the ${engine.name} '
          'intent and a present one does, in its file\'s namespace', () {
        final kept = resolveGeoRules(
          groups,
          inputs: inputs,
          geoipFiles: [
            GeoFileSlice(namespace: nsA, tags: {'gaaaaaaaaaaaa_ru'}),
          ],
          geositeFiles: [
            GeoFileSlice(namespace: nsA, tags: {'gaaaaaaaaaaaa_google'}),
          ],
        );
        final assembled = _assemble(
          engine: engine,
          platform: RoutingPlatform.desktop,
          ownRules: kept,
          preferences: preferences(),
        );

        final tier = assembled.routing!.tiers.single;
        expect(tier.direct, ['geoip:gaaaaaaaaaaaa_ru']);
        expect(tier.proxy, ['geoip:!gaaaaaaaaaaaa_RU', 'domain:missing']);
        expect(tier.block, ['geosite:gaaaaaaaaaaaa_google@ads']);
      });
    }

    test('keeps where a user\'s group applies, an empty set included', () {
      final scoped = [
        ruleGroupWithRules(
          id: 1,
          serverGroupIds: {7},
          rules: [routingRule(1, RuleKind.geoip, 'ru', RuleOutcome.direct)],
        ),
        ruleGroupWithRules(
          id: 2,
          serverGroupIds: const {},
          rules: [routingRule(2, RuleKind.geoip, 'ru', RuleOutcome.direct)],
        ),
        ruleGroupWithRules(
          id: 3,
          rules: [routingRule(3, RuleKind.geoip, 'ru', RuleOutcome.direct)],
        ),
      ];

      final resolved = resolveGeoRules(
        scoped,
        inputs: resolveGeoInputs(scoped),
        geoipFiles: const [],
        geositeFiles: const [],
      );

      expect(
        [for (final group in resolved) group.serverGroupIds],
        [
          {7},
          <int>{},
          null,
        ],
      );
      expect(
        [for (final group in resolved) group.group.scopedToServerGroups],
        [true, true, false],
      );
    });

    group('a rule that refuses the connect', () {
      const target = RouteTarget.server(serverId: 1, name: 'one');

      for (final provider in [false, true]) {
        test(
          'is not a ${provider ? 'provider\'s' : 'user\'s'} without its file '
          'or its category',
          () {
            final routed = ruleGroupWithRules(
              provider: provider,
              rules: [
                routingRule(1, RuleKind.geoip, 'ru', RuleOutcome.route),
                routingRule(2, RuleKind.geosite, 'missing', RuleOutcome.route),
                routingRule(3, RuleKind.geosite, 'missing', RuleOutcome.proxy),
              ],
              targets: {1: target, 2: target},
            );

            expect(
              unbuildableRules(
                resolveGeoRules(
                  [routed],
                  inputs: resolveGeoInputs([routed]),
                  geoipFiles: const [GeoFileSlice.skipped()],
                  geositeFiles: [GeoFileSlice(namespace: nsA, tags: const {})],
                ),
              ),
              isEmpty,
            );
          },
        );
      }

      test('is a stored one that makes no matcher, and so is any rule of a '
          'provider', () {
        List<int> unbuildable({required bool provider}) {
          final group = ruleGroupWithRules(
            provider: provider,
            rules: [
              routingRule(1, RuleKind.keyword, 'domain:x', RuleOutcome.route),
              routingRule(2, RuleKind.domain, 'a,b', RuleOutcome.reject),
              routingRule(3, RuleKind.app, 'com.example', RuleOutcome.proxy),
              routingRule(4, RuleKind.domain, 'a.example', RuleOutcome.proxy),
            ],
            targets: {1: target},
          );
          return [
            for (final rule in unbuildableRules([group])) rule.id,
          ];
        }

        expect(unbuildable(provider: true), [1, 2]);
        expect(unbuildable(provider: false), [1]);
      });
    });

    test('the longest code a rule may name still reaches its tier', () {
      final namespace = geoNamespaceOf('a' * 64);
      final code = 'c' * maximumGeoCodeLength;
      final group = ruleGroupWithRules(
        provider: true,
        rules: [
          routingRule(1, RuleKind.geosite, code, RuleOutcome.proxy),
          routingRule(2, RuleKind.geoip, '!$code', RuleOutcome.proxy),
        ],
      );
      GeoFileSlice slice() =>
          GeoFileSlice(namespace: namespace, tags: {'$namespace$code'});
      final resolved = resolveGeoRules(
        [group],
        inputs: resolveGeoInputs([group]),
        geoipFiles: [slice()],
        geositeFiles: [slice()],
      );

      expect(unbuildableRules(resolved), isEmpty);
      expect(
        _assemble(
          engine: VpnEngine.xray,
          platform: RoutingPlatform.desktop,
          providerRules: resolved,
          preferences: preferences(),
        ).routing!.tiers.single.proxy,
        ['geosite:$namespace$code', 'geoip:!$namespace$code'],
      );
    });

    test('with no tags built every geo rule goes and the rest stays', () {
      final kept = resolveGeoRules(
        groups,
        inputs: inputs,
        geoipFiles: [GeoFileSlice(namespace: nsA, tags: const {})],
        geositeFiles: [GeoFileSlice(namespace: nsA, tags: const {})],
      );

      expect([for (final rule in kept.single.rules) rule.id], [6]);
    });

    group('two groups with files of their own', () {
      final user = ruleGroupWithRules(
        id: 1,
        geoipUrl: 'https://user.example/geoip.dat',
        rules: [
          routingRule(1, RuleKind.geoip, 'ru', RuleOutcome.reject),
          routingRule(2, RuleKind.geoip, 'only-theirs', RuleOutcome.reject),
        ],
      );
      final provider = ruleGroupWithRules(
        id: 2,
        provider: true,
        geoipUrl: 'https://provider.example/geoip.dat',
        rules: [routingRule(3, RuleKind.geoip, 'ru', RuleOutcome.direct)],
      );
      final both = [user, provider];
      final bothInputs = resolveGeoInputs(both);

      final bothFilesBuilt = resolveGeoRules(
        both,
        inputs: bothInputs,
        geoipFiles: [
          GeoFileSlice(namespace: nsA, tags: {'gaaaaaaaaaaaa_ru'}),
          GeoFileSlice(namespace: nsB, tags: {'gbbbbbbbbbbbb_ru'}),
        ],
        geositeFiles: const [],
      );

      test('a rule is sent in the namespace of its own group\'s file', () {
        expect(bothFilesBuilt[0].rules.map((rule) => rule.value), [
          'gaaaaaaaaaaaa_ru',
        ]);
      });

      test('two groups naming one tag each get their own file\'s', () {
        expect(bothFilesBuilt[1].rules.map((rule) => rule.value), [
          'gbbbbbbbbbbbb_ru',
        ]);
      });

      test('only a rule whose group\'s file is skipped is named as without '
          'its file, a missing tag is not', () {
        final skipped = [
          GeoFileSlice(namespace: nsA, tags: const {}),
          const GeoFileSlice.skipped(),
        ];

        expect(
          geoRuleIdsWithoutFile(
            both,
            inputs: bothInputs,
            geoipFiles: skipped,
            geositeFiles: const [],
          ),
          {3},
        );
        expect(
          geoRuleIdsWithoutFile(
            both,
            inputs: bothInputs,
            geoipFiles: const [],
            geositeFiles: const [],
          ),
          {1, 2, 3},
        );
      });

      test('a rule on a code the held file lacks for now is named as without '
          'its file and left out of the session', () {
        final waiting = [
          GeoFileSlice(
            namespace: nsA,
            tags: const {},
            waiting: const {'ru', 'only-theirs'},
          ),
          GeoFileSlice(namespace: nsB, tags: const {'gbbbbbbbbbbbb_ru'}),
        ];

        expect(
          geoRuleIdsWithoutFile(
            both,
            inputs: bothInputs,
            geoipFiles: waiting,
            geositeFiles: const [],
          ),
          {1, 2},
        );
      });

      test('a rule with no value is not named as without its file', () {
        final blank = [
          ruleGroupWithRules(
            id: 1,
            rules: [routingRule(1, RuleKind.geoip, ' ', RuleOutcome.direct)],
          ),
        ];

        expect(
          geoRuleIdsWithoutFile(
            blank,
            inputs: resolveGeoInputs(blank),
            geoipFiles: const [],
            geositeFiles: const [],
          ),
          isEmpty,
        );
      });

      test('a rule of a group whose file was skipped is dropped', () {
        final kept = resolveGeoRules(
          both,
          inputs: bothInputs,
          geoipFiles: [
            GeoFileSlice(namespace: nsA, tags: {'gaaaaaaaaaaaa_ru'}),
            const GeoFileSlice.skipped(),
          ],
          geositeFiles: const [],
        );

        expect(kept[0].rules.map((rule) => rule.value), ['gaaaaaaaaaaaa_ru']);
        expect(kept[1].rules, isEmpty);
      });

      test(
        'a rule whose tag only another group\'s file carries is dropped',
        () {
          final kept = resolveGeoRules(
            both,
            inputs: bothInputs,
            geoipFiles: [
              GeoFileSlice(namespace: nsA, tags: const {}),
              GeoFileSlice(
                namespace: nsB,
                tags: {'gbbbbbbbbbbbb_ru', 'gbbbbbbbbbbbb_only-theirs'},
              ),
            ],
            geositeFiles: const [],
          );

          expect(kept[0].rules, isEmpty);
          expect(kept[1].rules.map((rule) => rule.value), ['gbbbbbbbbbbbb_ru']);
        },
      );
    });
  });

  group('resolveGeoInputs', () {
    RoutingRule geoipRule(
      int id,
      String value, [
      RuleOutcome outcome = RuleOutcome.direct,
    ]) => routingRule(id, RuleKind.geoip, value, outcome);

    test('a group\'s tags are trimmed and deduplicated', () {
      final geo = resolveGeoInputs([
        ruleGroupWithRules(
          id: 1,
          rules: [
            geoipRule(1, ' ru '),
            geoipRule(2, 'ru'),
            routingRule(3, RuleKind.geosite, 'cn', RuleOutcome.proxy),
            routingRule(4, RuleKind.domain, 'example.com', RuleOutcome.proxy),
          ],
        ),
      ]);

      expect(geo.geoip.single.tags, {'ru'});
      expect(geo.geosite.single.tags, {'cn'});
    });

    test('groups naming one file share an entry with the tags of both', () {
      final geo = resolveGeoInputs([
        ruleGroupWithRules(
          id: 1,
          geoipUrl: 'https://one/geoip.dat',
          rules: [geoipRule(1, 'ru')],
        ),
        ruleGroupWithRules(
          id: 2,
          provider: true,
          geoipUrl: 'https://one/geoip.dat',
          rules: [geoipRule(2, 'us')],
        ),
      ]);

      expect(geo.geoip, hasLength(1));
      expect(geo.geoip.single.url, 'https://one/geoip.dat');
      expect(geo.geoip.single.tags, {'ru', 'us'});
    });

    test('groups naming different files give one entry each, first read '
        'first', () {
      final user = ruleGroupWithRules(
        id: 1,
        geoipUrl: 'https://user/geoip.dat',
        rules: [geoipRule(1, 'ru', RuleOutcome.reject)],
      );
      final provider = ruleGroupWithRules(
        id: 2,
        provider: true,
        geoipUrl: 'https://provider/geoip.dat',
        rules: [geoipRule(2, 'ru')],
      );

      final mineFirst = resolveGeoInputs([user, provider]);
      final providerFirst = resolveGeoInputs([provider, user]);

      expect(
        [for (final file in mineFirst.geoip) file.url],
        ['https://user/geoip.dat', 'https://provider/geoip.dat'],
      );
      expect(
        [for (final file in providerFirst.geoip) file.url],
        ['https://provider/geoip.dat', 'https://user/geoip.dat'],
      );
    });

    test('a group naming no file reads the default group\'s, else the '
        'built-in, never a provider\'s', () {
      final userNamed = resolveGeoInputs([
        ruleGroupWithRules(
          id: 1,
          geoipUrl: 'https://user/geoip.dat',
          rules: [geoipRule(1, 'ru', RuleOutcome.reject)],
        ),
        ruleGroupWithRules(id: 2, provider: true, rules: [geoipRule(2, 'us')]),
      ]);
      expect(userNamed.geoip.single.url, 'https://user/geoip.dat');
      expect(userNamed.geoip.single.tags, {'ru', 'us'});

      final providerNamed = resolveGeoInputs([
        ruleGroupWithRules(
          id: 1,
          rules: [geoipRule(1, 'ru', RuleOutcome.reject)],
        ),
        ruleGroupWithRules(
          id: 2,
          provider: true,
          geoipUrl: 'https://provider/geoip.dat',
        ),
      ]);
      expect(providerNamed.geoip.single.url, builtInGeoip.url);
      expect(providerNamed.geoip.single.tags, {'ru'});
    });

    test('neither group naming a file falls back to the built-in pair', () {
      final geo = resolveGeoInputs([
        ruleGroupWithRules(
          id: 1,
          rules: [
            geoipRule(1, 'ru'),
            routingRule(2, RuleKind.geosite, 'cn', RuleOutcome.proxy),
          ],
        ),
        ruleGroupWithRules(id: 2, provider: true),
      ]);

      expect(geo.geoip.single.url, builtInGeoip.url);
      expect(geo.geosite.single.url, builtInGeosite.url);
    });

    test('no geo rules yield no files', () {
      final geo = resolveGeoInputs([
        ruleGroupWithRules(
          id: 1,
          rules: [
            routingRule(1, RuleKind.domain, 'example.com', RuleOutcome.proxy),
          ],
        ),
      ]);

      expect(geo.geoip, isEmpty);
      expect(geo.geosite, isEmpty);
    });

    test('a whitespace-only url is treated as absent', () {
      final geo = resolveGeoInputs([
        ruleGroupWithRules(id: 1, geoipUrl: '   ', rules: [geoipRule(1, 'ru')]),
        ruleGroupWithRules(id: 2, provider: true, geoipUrl: '  '),
      ]);

      expect(geo.geoip.single.url, builtInGeoip.url);
    });
  });
}
