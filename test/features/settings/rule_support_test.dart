// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/data/data_providers.dart' hide preferences;
import 'package:glitch/data/db/app_database.dart' show SavedServer;
import 'package:glitch/data/db/tables.dart';
import 'package:glitch/data/sources/parsed_server.dart';
import 'package:glitch/data/repositories/config_repository.dart';
import 'package:glitch/data/repositories/route_target.dart';
import 'package:glitch/data/repositories/server_selection.dart';
import 'package:glitch/data/vpn/engine_support.dart';
import 'package:glitch/data/vpn/link_verdicts.dart';
import 'package:glitch/data/vpn/routing_rules_service.dart';
import 'package:glitch/features/settings/application/routing_notifier.dart';
import 'package:glitch/features/settings/application/rule_support.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart';

import '../../support/advanced_routing_host.dart';
import '../../support/fake_vpn_service.dart';
import '../../support/fixtures.dart';
import '../../support/routing_fixtures.dart';

/// The marks on a table's rows are what a connect would make of them, so they
/// follow the engine the connect settles on and the caps it counts across every
/// group in force.
void main() {
  final carried = savedServer(1, 'carried', providerId: 1);
  final mihomoOnly = hysteriaServer(4, 'hysteria', providerId: 2);
  final providers = [
    ProviderWithServers(
      provider: subscriptionProvider(1, 'One'),
      servers: [carried],
    ),
    ProviderWithServers(
      provider: subscriptionProvider(2, 'Two'),
      servers: [mihomoOnly],
    ),
  ];

  RoutingGroupView group(int id, int position, List<RoutingRuleView> rules) =>
      routingGroup(
        id: id,
        position: position,
        isDefault: id == 1,
        label: id == 1 ? null : 'Group $id',
        rules: rules,
      );

  RoutingRuleView route(
    int id,
    String domain,
    RouteTarget target,
    int groupId,
  ) => ruleView(
    id,
    RuleKind.domain,
    domain,
    RuleOutcome.route,
    groupId: groupId,
    target: target,
  );

  Future<Map<int, RuleSupportState>> marks(
    RoutingState state, {
    ServerSelection? selection,
    EngineMode mode = EngineMode.auto,
    List<ProviderWithServers>? stored,
  }) async {
    final vpn = FakeVpnService();
    final container = ProviderContainer(
      overrides: [
        vpnServiceProvider.overrideWithValue(vpn),
        routingControllerProvider.overrideWith(
          () => StaticRoutingController(state),
        ),
        configGroupsProvider.overrideWith(
          (ref) => Stream.value(stored ?? providers),
        ),
        availableEnginesProvider.overrideWith(
          (ref) async => {VpnEngine.xray, VpnEngine.mihomo},
        ),
        preferencesProvider.overrideWith(
          (ref) => Stream.value(
            preferences(
              engineMode: mode,
              desktopAdvanced: true,
              selection: selection,
            ),
          ),
        ),
      ],
    );
    addTearDown(container.dispose);
    container.listen(ruleSupportProvider, (_, _) {});
    await container.read(routingControllerProvider.future);
    await container.read(configGroupsProvider.future);
    await container.read(preferencesProvider.future);
    await container.read(availableEnginesProvider.future);
    await container.read(linkVerdictsProvider.future);
    await Future<void>.delayed(Duration.zero);
    return container.read(ruleSupportProvider).states;
  }

  test('a server only mihomo carries is carried when the connect would move '
      'the session to mihomo for it', () async {
    final support = await marks(
      RoutingState(
        groups: [
          group(1, 0, [
            route(
              1,
              'a.example',
              const RouteTarget.server(serverId: 4, name: 'hysteria'),
              1,
            ),
          ]),
        ],
      ),
      selection: const SelectedServer(1),
    );

    expect(support[1], RuleSupportState.supported);
  });

  test('a server the pinned engine cannot carry is not carried', () async {
    final support = await marks(
      RoutingState(
        groups: [
          group(1, 0, [
            route(
              1,
              'a.example',
              const RouteTarget.server(serverId: 4, name: 'hysteria'),
              1,
            ),
          ]),
        ],
      ),
      selection: const SelectedServer(1),
      mode: EngineMode.xray,
    );

    expect(support[1], RuleSupportState.notCarried);
  });

  test('the caps are counted over every group in force, as the connect '
      'counts them', () async {
    // Eight groups of eight chains over distinct servers: 64 servers fit the
    // core's cap exactly, and one more server in any group does not.
    final many = [
      for (var i = 0; i < 70; i++) savedServer(100 + i, 's$i', providerId: 1),
    ];
    RoutingGroupView groupOf(int id, List<int> serverIds) => group(id, id, [
      for (final serverId in serverIds)
        route(
          1000 + serverId,
          'h$serverId.example',
          RouteTarget.server(serverId: serverId, name: 's'),
          id,
        ),
    ]);

    final support = await marks(
      RoutingState(
        groups: [
          groupOf(1, [for (var i = 0; i < 35; i++) 100 + i]),
          groupOf(2, [for (var i = 35; i < 70; i++) 100 + i]),
        ],
      ),
      selection: const SelectedServer(100),
      stored: [
        ProviderWithServers(
          provider: subscriptionProvider(1, 'One'),
          servers: many,
        ),
      ],
    );

    final notCarried = [
      for (final entry in support.entries)
        if (entry.value == RuleSupportState.notCarried) entry.key,
    ];
    expect(notCarried, hasLength(6), reason: '70 servers against a cap of 64');
  });

  test('a chain with a hop xray cannot dial is judged on the engine Auto '
      'settles, and the report names it', () async {
    final container = ProviderContainer(
      overrides: [
        vpnServiceProvider.overrideWithValue(
          FakeVpnService(engines: const {VpnEngine.xray}),
        ),
        routingControllerProvider.overrideWith(
          () => StaticRoutingController(
            RoutingState(
              groups: [
                group(1, 0, [
                  route(
                    1,
                    'a.example',
                    const RouteTarget.chain([
                      RouteHop(serverId: 1, label: 'carried'),
                      RouteHop(serverId: 4, label: 'hysteria'),
                    ]),
                    1,
                  ),
                ]),
              ],
            ),
          ),
        ),
        configGroupsProvider.overrideWith((ref) => Stream.value(providers)),
        availableEnginesProvider.overrideWith((ref) async => {VpnEngine.xray}),
        preferencesProvider.overrideWith(
          (ref) => Stream.value(
            preferences(
              desktopAdvanced: true,
              selection: const SelectedServer(1),
            ),
          ),
        ),
      ],
    );
    addTearDown(container.dispose);
    container.listen(ruleSupportProvider, (_, _) {});
    await container.read(routingControllerProvider.future);
    await container.read(configGroupsProvider.future);
    await container.read(preferencesProvider.future);
    await container.read(availableEnginesProvider.future);
    await container.read(linkVerdictsProvider.future);
    await Future<void>.delayed(Duration.zero);

    final report = container.read(ruleSupportProvider);
    expect(report.states[1], RuleSupportState.notCarried);
    expect(report.engines[1], VpnEngine.xray);
  });

  test('marks nothing notCarried before the core has answered', () async {
    final vpn = FakeVpnService()..linkCheckGate = Completer<void>();
    final container = ProviderContainer(
      overrides: [
        vpnServiceProvider.overrideWithValue(vpn),
        routingControllerProvider.overrideWith(
          () => StaticRoutingController(
            RoutingState(
              groups: [
                group(1, 0, [
                  route(
                    1,
                    'a.example',
                    const RouteTarget.server(serverId: 4, name: 'hysteria'),
                    1,
                  ),
                ]),
              ],
            ),
          ),
        ),
        configGroupsProvider.overrideWith((ref) => Stream.value(providers)),
        availableEnginesProvider.overrideWith(
          (ref) async => {VpnEngine.xray, VpnEngine.mihomo},
        ),
        preferencesProvider.overrideWith(
          (ref) => Stream.value(
            preferences(
              engineMode: EngineMode.xray,
              desktopAdvanced: true,
              selection: const SelectedServer(1),
            ),
          ),
        ),
      ],
    );
    addTearDown(container.dispose);
    container.listen(ruleSupportProvider, (_, _) {});
    await container.read(routingControllerProvider.future);
    await container.read(configGroupsProvider.future);
    await container.read(preferencesProvider.future);
    await container.read(availableEnginesProvider.future);
    await Future<void>.delayed(Duration.zero);

    expect(container.read(ruleSupportProvider).states, isEmpty);

    vpn.linkCheckGate!.complete();
    await container.read(linkVerdictsProvider.future);
    await Future<void>.delayed(Duration.zero);

    expect(
      container.read(ruleSupportProvider).states[1],
      RuleSupportState.notCarried,
    );
  });

  test('a provider\'s routed rule with neither its file nor its server is '
      'missing its file, not blocked', () async {
    const gone = RouteTarget.server(serverId: null, name: 'Oslo');
    RoutingRuleView routed(int id, int groupId, {bool held = false}) =>
        ruleView(
          id,
          RuleKind.geosite,
          'netflix',
          RuleOutcome.route,
          groupId: groupId,
          geoFileHeld: held,
          target: gone,
        );
    final container = ProviderContainer(
      overrides: [
        vpnServiceProvider.overrideWithValue(FakeVpnService()),
        routingControllerProvider.overrideWith(
          () => StaticRoutingController(
            RoutingState(
              groups: [
                group(1, 0, [routed(1, 1)]),
                routingGroup(
                  id: 2,
                  position: 1,
                  providerId: 1,
                  rules: [routed(2, 2), routed(3, 2, held: true)],
                ),
              ],
            ),
          ),
        ),
        configGroupsProvider.overrideWith((ref) => Stream.value(providers)),
        availableEnginesProvider.overrideWith((ref) async => {VpnEngine.xray}),
        preferencesProvider.overrideWith(
          (ref) => Stream.value(
            preferences(
              desktopAdvanced: true,
              selection: const SelectedServer(1),
            ),
          ),
        ),
      ],
    );
    addTearDown(container.dispose);
    container.listen(ruleSupportProvider, (_, _) {});
    await container.read(routingControllerProvider.future);
    await container.read(configGroupsProvider.future);
    await container.read(preferencesProvider.future);
    await container.read(availableEnginesProvider.future);
    await container.read(linkVerdictsProvider.future);
    await Future<void>.delayed(Duration.zero);

    final states = container.read(ruleSupportProvider).states;
    expect(states[1], RuleSupportState.targetMissing);
    expect(states[2], RuleSupportState.geoFileMissing);
    expect(states[3], RuleSupportState.targetMissing);
  });

  Future<RuleSupportReport> chainReport({
    required RouteTarget target,
    required List<SavedServer> servers,
    Set<VpnEngine> engines = const {VpnEngine.xray},
  }) async {
    final container = ProviderContainer(
      overrides: [
        vpnServiceProvider.overrideWithValue(FakeVpnService(engines: engines)),
        routingControllerProvider.overrideWith(
          () => StaticRoutingController(
            RoutingState(
              groups: [
                group(1, 0, [route(1, 'a.example', target, 1)]),
              ],
            ),
          ),
        ),
        configGroupsProvider.overrideWith(
          (ref) => Stream.value([
            ProviderWithServers(
              provider: subscriptionProvider(1, 'One'),
              servers: servers,
            ),
          ]),
        ),
        availableEnginesProvider.overrideWith((ref) async => engines),
        preferencesProvider.overrideWith(
          (ref) => Stream.value(
            preferences(
              desktopAdvanced: true,
              selection: const SelectedServer(1),
            ),
          ),
        ),
      ],
    );
    addTearDown(container.dispose);
    container.listen(ruleSupportProvider, (_, _) {});
    await container.read(routingControllerProvider.future);
    await container.read(configGroupsProvider.future);
    await container.read(preferencesProvider.future);
    await container.read(availableEnginesProvider.future);
    await container.read(linkVerdictsProvider.future);
    await Future<void>.delayed(Duration.zero);
    return container.read(ruleSupportProvider);
  }

  test(
    'a socks or http first hop before a vless hop is not carried on xray',
    () async {
      final pool = savedServer(1, 'pool', providerId: 1);
      final next = savedServer(2, 'next', providerId: 1);
      final hops = [
        savedServer(
          6,
          'socks',
          providerId: 1,
          protocol: ServerProtocol.socks,
        ).copyWith(rawLink: 'socks5://u:p@socks.example.com:1080#socks'),
        savedServer(
          7,
          'http',
          providerId: 1,
          protocol: ServerProtocol.http,
        ).copyWith(rawLink: 'http://u:p@http.example.com:8080#http'),
      ];
      for (final first in hops) {
        final report = await chainReport(
          target: RouteTarget.chain([
            RouteHop(serverId: first.id, label: first.name),
            const RouteHop(serverId: 2, label: 'next'),
          ]),
          servers: [pool, next, first],
        );

        expect(
          report.states[1],
          RuleSupportState.notCarried,
          reason: first.name,
        );
        expect(report.engines[1], VpnEngine.xray, reason: first.name);
      }
    },
  );

  test('a socks first hop before a vless hop runs on mihomo', () async {
    final pool = savedServer(1, 'pool', providerId: 1);
    final next = savedServer(2, 'next', providerId: 1);
    final socks = savedServer(
      6,
      'socks',
      providerId: 1,
      protocol: ServerProtocol.socks,
    ).copyWith(rawLink: 'socks5://u:p@socks.example.com:1080#socks');
    final report = await chainReport(
      target: const RouteTarget.chain([
        RouteHop(serverId: 6, label: 'socks'),
        RouteHop(serverId: 2, label: 'next'),
      ]),
      servers: [pool, next, socks],
      engines: {VpnEngine.xray, VpnEngine.mihomo},
    );

    expect(report.states[1], RuleSupportState.supported);
    expect(report.engines[1], VpnEngine.mihomo);
  });

  test('a vless first hop before a vless hop is carried on xray', () async {
    final report = await chainReport(
      target: const RouteTarget.chain([
        RouteHop(serverId: 2, label: 'first'),
        RouteHop(serverId: 3, label: 'next'),
      ]),
      servers: [
        savedServer(1, 'pool', providerId: 1),
        savedServer(2, 'first', providerId: 1),
        savedServer(3, 'next', providerId: 1),
      ],
      engines: {VpnEngine.xray, VpnEngine.mihomo},
    );

    expect(report.states[1], RuleSupportState.supported);
    expect(report.engines[1], VpnEngine.xray);
  });

  test('a stored ping does not put link verdicts back into loading', () async {
    final groups = StreamController<List<ProviderWithServers>>();
    addTearDown(groups.close);
    final container = ProviderContainer(
      overrides: [
        vpnServiceProvider.overrideWithValue(
          FakeVpnService(engines: const {VpnEngine.xray, VpnEngine.mihomo}),
        ),
        routingControllerProvider.overrideWith(
          () => StaticRoutingController(
            RoutingState(
              groups: [
                group(1, 0, [
                  route(
                    1,
                    'a.example',
                    const RouteTarget.server(serverId: 4, name: 'hysteria'),
                    1,
                  ),
                ]),
              ],
            ),
          ),
        ),
        configGroupsProvider.overrideWith((ref) => groups.stream),
        availableEnginesProvider.overrideWith(
          (ref) async => {VpnEngine.xray, VpnEngine.mihomo},
        ),
        preferencesProvider.overrideWith(
          (ref) => Stream.value(
            preferences(
              engineMode: EngineMode.xray,
              desktopAdvanced: true,
              selection: const SelectedServer(1),
            ),
          ),
        ),
      ],
    );
    addTearDown(container.dispose);
    container.listen(ruleSupportProvider, (_, _) {});
    groups.add(providers);
    await container.read(routingControllerProvider.future);
    await container.read(configGroupsProvider.future);
    await container.read(preferencesProvider.future);
    await container.read(availableEnginesProvider.future);
    await container.read(linkVerdictsProvider.future);
    await Future<void>.delayed(Duration.zero);

    final phases = <bool>[];
    container.listen(linkVerdictsProvider, (_, next) {
      phases.add(next.isLoading);
    });
    groups.add([
      ProviderWithServers(
        provider: providers.first.provider,
        servers: [carried.copyWith(lastPingMs: const Value(40))],
      ),
      ProviderWithServers(
        provider: providers.last.provider,
        servers: [mihomoOnly.copyWith(lastPingMs: const Value(55))],
      ),
    ]);
    await Future<void>.delayed(Duration.zero);
    await pumpEventQueue();

    expect(phases, isNot(contains(true)));
    expect(container.read(linkVerdictsProvider).isLoading, isFalse);
    expect(container.read(linkVerdictsProvider).hasError, isFalse);
  });

  RoutingState rulesForMarks() => RoutingState(
    groups: [
      group(1, 0, [
        route(
          1,
          'a.example',
          const RouteTarget.server(serverId: 4, name: 'hysteria'),
          1,
        ),
        ruleView(2, RuleKind.process, 'chrome.exe', RuleOutcome.direct),
      ]),
    ],
  );

  test('a reload keeps the marks from the verdicts already in hand', () async {
    final groups = StreamController<List<ProviderWithServers>>();
    addTearDown(groups.close);
    final vpn = FakeVpnService(
      engines: const {VpnEngine.xray, VpnEngine.mihomo},
    );
    final container = ProviderContainer(
      overrides: [
        vpnServiceProvider.overrideWithValue(vpn),
        routingControllerProvider.overrideWith(
          () => StaticRoutingController(rulesForMarks()),
        ),
        configGroupsProvider.overrideWith((ref) => groups.stream),
        availableEnginesProvider.overrideWith(
          (ref) async => {VpnEngine.xray, VpnEngine.mihomo},
        ),
        preferencesProvider.overrideWith(
          (ref) => Stream.value(
            preferences(
              engineMode: EngineMode.xray,
              desktopAdvanced: true,
              selection: const SelectedServer(1),
            ),
          ),
        ),
      ],
    );
    addTearDown(container.dispose);
    container.listen(ruleSupportProvider, (_, _) {});
    groups.add(providers);
    await container.read(linkVerdictsProvider.future);
    await Future<void>.delayed(Duration.zero);
    expect(
      container.read(ruleSupportProvider).states[1],
      RuleSupportState.notCarried,
    );
    expect(
      container.read(ruleSupportProvider).states[2],
      RuleSupportState.notCarried,
    );

    vpn.linkCheckGate = Completer<void>();
    groups.add([
      ProviderWithServers(
        provider: providers.first.provider,
        servers: [carried, savedServer(9, 'extra', providerId: 1)],
      ),
      providers.last,
    ]);
    await Future<void>.delayed(Duration.zero);
    await pumpEventQueue();

    expect(container.read(linkVerdictsProvider).isLoading, isTrue);
    expect(
      container.read(ruleSupportProvider).states[1],
      RuleSupportState.notCarried,
    );
    expect(
      container.read(ruleSupportProvider).states[2],
      RuleSupportState.notCarried,
    );
  });

  test(
    'a failed check leaves a route unmarked and keeps a mark that does not depend on a link',
    () async {
      final vpn = FakeVpnService(
        engines: const {VpnEngine.xray, VpnEngine.mihomo},
      )..linkCheckFailed = true;
      final container = ProviderContainer(
        retry: (_, _) => null,
        overrides: [
          vpnServiceProvider.overrideWithValue(vpn),
          routingControllerProvider.overrideWith(
            () => StaticRoutingController(rulesForMarks()),
          ),
          configGroupsProvider.overrideWith((ref) => Stream.value(providers)),
          availableEnginesProvider.overrideWith(
            (ref) async => {VpnEngine.xray, VpnEngine.mihomo},
          ),
          preferencesProvider.overrideWith(
            (ref) => Stream.value(
              preferences(
                engineMode: EngineMode.xray,
                desktopAdvanced: true,
                selection: const SelectedServer(1),
              ),
            ),
          ),
        ],
      );
      addTearDown(container.dispose);
      container.listen(ruleSupportProvider, (_, _) {});
      await expectLater(
        container.read(linkVerdictsProvider.future),
        throwsA(isA<LinkCheckRefused>()),
      );

      expect(
        container.read(ruleSupportProvider).states.containsKey(1),
        isFalse,
      );
      expect(
        container.read(ruleSupportProvider).states[2],
        RuleSupportState.notCarried,
      );

      vpn.linkCheckFailed = false;
      await vpn.ensureLinkVerdicts([carried.rawLink, mihomoOnly.rawLink]);
      await pumpEventQueue();
      await container.read(linkVerdictsProvider.future);
      expect(
        container.read(ruleSupportProvider).states[1],
        RuleSupportState.notCarried,
      );
      expect(
        container.read(ruleSupportProvider).states[2],
        RuleSupportState.notCarried,
      );
    },
  );
}
