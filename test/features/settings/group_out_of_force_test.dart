// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/data/data_providers.dart' hide preferences;
import 'package:glitch/data/db/tables.dart';
import 'package:glitch/data/repositories/config_repository.dart';
import 'package:glitch/data/repositories/server_group.dart';
import 'package:glitch/data/repositories/server_selection.dart';
import 'package:glitch/data/sources/parsed_server.dart' show ServerProtocol;
import 'package:glitch/data/vpn/engine_support.dart' show EngineMode;
import 'package:glitch/data/vpn/link_verdicts.dart';
import 'package:glitch/data/vpn/routing_plan.dart';
import 'package:glitch/data/vpn/session_routing.dart';
import 'package:glitch/features/settings/application/routing_notifier.dart';
import 'package:glitch/features/settings/application/routing_reconnect.dart';
import 'package:glitch/features/settings/presentation/standard_dns_section.dart';
import 'package:glitch/features/settings/presentation/standard_routing_body.dart';
import 'package:glitch/i18n/translations.g.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart' show VpnEngine;
import 'package:glitch_vpn_core/vpn_status_channel.dart';

import '../../support/advanced_routing_host.dart';
import '../../support/fake_vpn_service.dart';
import '../../support/fixtures.dart';
import '../../support/home_harness.dart' show inMemoryStore;
import '../../support/lazy_list_rows.dart' show tabKey;
import '../../support/pump_screen.dart';
import '../../support/standard_routing_host.dart';

const _provider = 42;

final _rule = routingRule(
  7,
  RuleKind.domain,
  'bank.example',
  RuleOutcome.direct,
  groupId: 2,
);

List<ProviderWithServers> _sources({
  bool ownServer = true,
  bool ownFavourite = false,
  bool providerServers = true,
  ServerProtocol protocol = ServerProtocol.vless,
}) => [
  if (ownServer)
    ProviderWithServers(
      provider: manualProvider,
      servers: [
        savedServer(
          11,
          'Home',
          providerId: manualProvider.id,
        ).copyWith(favourite: ownFavourite),
      ],
    ),
  ProviderWithServers(
    provider: subscriptionProvider(_provider, 'Example VPN'),
    servers: [
      if (providerServers) ...[
        savedServer(
          101,
          'Amsterdam',
          providerId: _provider,
          protocol: protocol,
          favourite: true,
        ),
        savedServer(
          102,
          'Frankfurt',
          providerId: _provider,
          protocol: protocol,
        ),
      ],
    ],
  ),
];

const _ownAuto = SelectedBalancer(ProviderGroupKey(_provider));

void main() {
  setUpAll(loadAppFonts);

  final labels = AppLocale.en.buildSync().settings.routing;
  final why = labels.outOfForce;
  late List<ServerSelection> picked;

  Future<void> pick(
    BuildContext context,
    WidgetRef ref,
    ServerSelection selection, {
    VoidCallback? onPicked,
  }) async {
    picked.add(selection);
    onPicked?.call();
  }

  setUp(() => picked = []);

  Future<void> pressByKeyboard(WidgetTester tester, Finder label) async {
    final link = Focus.of(tester.element(label));
    for (var presses = 0; presses < 40 && !link.hasPrimaryFocus; presses++) {
      await tabKey(tester);
    }
    expect(link.hasPrimaryFocus, isTrue);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await pumpFrames(tester);
  }

  Future<void> pumpStandard(
    WidgetTester tester, {
    required ServerSelection? selection,
    List<ProviderWithServers>? sources,
    bool enabled = true,
    StandardDns standardDns = StandardDns.automatic,
    String providerDns = 'https://dns.example.com/dns-query',
    EngineMode engineMode = EngineMode.auto,
    ShellMode mode = ShellMode.mobile,
    FakeVpnService? vpn,
    bool linksChecked = true,
  }) async {
    final groups = [
      ruleGroupWithRules(),
      ruleGroupWithRules(
        id: 2,
        provider: true,
        providerId: _provider,
        name: 'Example VPN',
        position: 1,
        enabled: enabled,
        dnsServers: '["$providerDns"]',
        rules: [_rule],
      ),
    ];
    await pumpScreen(
      tester,
      Scaffold(
        body: SingleChildScrollView(
          child: StandardRoutingBody(onOpenMode: () {}),
        ),
      ),
      mode: mode,
      overrides: [
        ...standardRoutingOverrides(groups: groups),
        routingGroupsOverride(groups),
        preferencesProvider.overrideWith(
          (ref) => Stream.value(
            preferences(
              selection: selection,
              standardDns: standardDns,
              engineMode: engineMode,
            ),
          ),
        ),
        configGroupsProvider.overrideWith(
          (ref) => Stream.value(sources ?? _sources()),
        ),
        vpnServiceProvider.overrideWithValue(vpn ?? FakeVpnService()),
        availableEnginesProvider.overrideWith(
          (ref) async => VpnEngine.values.toSet(),
        ),
        appDatabaseProvider.overrideWithValue(inMemoryStore()),
        serverPickProvider.overrideWithValue(pick),
        if (!linksChecked)
          linkVerdictsProvider.overrideWith((ref) async => LinkVerdicts.empty),
      ],
      // Riverpod pauses what a widget watches while its tickers are muted.
      tickersEnabled: true,
    );
    await pumpFrames(tester);
  }

  void expectInForce() {
    expect(find.text(labels.ownServers), findsOneWidget);
    expect(find.text(why.everyProviderAuto), findsNothing);
    expect(find.text(why.chosenServers), findsNothing);
    expect(find.text(why.providerAuto), findsNothing);
  }

  group('Standard', () {
    testWidgets('a server of the user\'s own under Auto across all puts the '
        'provider\'s rules out, and one press picks its Auto', (tester) async {
      await pumpStandard(tester, selection: const SelectedAllProviders());

      expect(find.text(why.everyProviderAuto), findsOneWidget);
      expect(find.text(labels.ownServers), findsNothing);

      await tester.tap(find.text(why.providerAuto));
      await pumpFrames(tester);
      expect(picked, [_ownAuto]);
    });

    for (final (name, selection, sources) in [
      (
        'Favourites with a server of the user\'s own',
        const SelectedBalancer(GroupKey.favourites),
        _sources(ownFavourite: true),
      ),
      (
        'My servers\' Auto',
        SelectedBalancer(ProviderGroupKey(manualProvider.id)),
        _sources(),
      ),
      ('a server of the user\'s own', const SelectedServer(11), _sources()),
    ]) {
      testWidgets('$name says the rules are out for the chosen servers', (
        tester,
      ) async {
        await pumpStandard(tester, selection: selection, sources: sources);

        expect(find.text(why.chosenServers), findsOneWidget);
        expect(find.text(why.everyProviderAuto), findsNothing);
        expect(find.text(why.providerAuto), findsOneWidget);
      });
    }

    for (final (name, sources, linksChecked) in [
      ('with no servers', _sources(providerServers: false), true),
      (
        'whose servers the chosen engine cannot run',
        _sources(protocol: ServerProtocol.hysteria2),
        true,
      ),
      ('whose servers the core has not checked', _sources(), false),
    ]) {
      testWidgets('a provider $name is offered no Auto', (tester) async {
        await pumpStandard(
          tester,
          selection: const SelectedAllProviders(),
          engineMode: EngineMode.xray,
          sources: sources,
          linksChecked: linksChecked,
        );

        expect(find.text(why.everyProviderAuto), findsOneWidget);
        expect(find.text(why.providerAuto), findsNothing);
      });
    }

    testWidgets('on the desktop Tab reaches the link and Enter presses it', (
      tester,
    ) async {
      await pumpStandard(
        tester,
        selection: const SelectedAllProviders(),
        mode: ShellMode.desktopSimple,
      );
      await pressByKeyboard(tester, find.text(why.providerAuto));
      expect(picked, [_ownAuto]);
    });

    for (final (name, selection, sources) in [
      ('the provider\'s own Auto', _ownAuto, _sources()),
      ('a server of the provider', const SelectedServer(101), _sources()),
      (
        'Auto across all over that provider alone',
        const SelectedAllProviders(),
        _sources(ownServer: false),
      ),
      (
        'Favourites of that provider alone',
        const SelectedBalancer(GroupKey.favourites),
        _sources(),
      ),
      ('nothing chosen', null, _sources()),
    ]) {
      testWidgets('$name shows nothing of it', (tester) async {
        await pumpStandard(tester, selection: selection, sources: sources);
        expectInForce();
      });
    }

    testWidgets('a group switched off shows nothing of it', (tester) async {
      await pumpStandard(
        tester,
        selection: const SelectedAllProviders(),
        enabled: false,
      );
      expectInForce();
    });

    testWidgets('a session started before the second source keeps the rules '
        'in force, until it starts again', (tester) async {
      final vpn = FakeVpnService()..emit(VpnStatus.connected);
      await pumpStandard(
        tester,
        selection: const SelectedAllProviders(),
        vpn: vpn,
      );
      final active = ProviderScope.containerOf(
        tester.element(find.byType(StandardRoutingBody)),
      ).read(activeConnectionProvider);

      Future<void> start(Set<int> pooled) async {
        await tester.runAsync(
          () => active.started(
            [101, 102],
            selection: const SelectedAllProviders(),
            routing: SessionRouting(
              scope: EveryProviderServers(pooled),
              digest: '$pooled',
            ),
          ),
        );
        await pumpFrames(tester);
      }

      await start({_provider});
      expectInForce();

      await start({manualProvider.id, _provider});
      expect(find.text(why.everyProviderAuto), findsOneWidget);
    });
  });

  group('Standard\'s DNS', () {
    final dns = labels.dnsServer;

    const across = SelectedAllProviders();
    final refused = AppLocale.en.buildSync().routingLink.refused.resolvers;

    Future<void> expectSaid(
      WidgetTester tester, {
      required bool instead,
      required String? reason,
    }) async {
      Finder inSection(String text) => find.descendant(
        of: find.byType(StandardDnsSection),
        matching: find.text(text),
      );
      expect(
        inSection(dns.outOfForce.instead),
        instead ? findsOneWidget : findsNothing,
      );
      for (final words in [
        dns.outOfForce.everyProviderAuto,
        dns.outOfForce.chosenServers,
        refused,
        labels.dns.dotNote,
      ]) {
        expect(
          inSection(words),
          words == reason ? findsOneWidget : findsNothing,
          reason: words,
        );
      }
    }

    for (final (name, selection, sources) in [
      ('Auto over that provider alone', across, _sources(ownServer: false)),
      ('its own Auto', _ownAuto, _sources()),
    ]) {
      testWidgets('Provider is asked under $name', (tester) async {
        await pumpStandard(
          tester,
          selection: selection,
          standardDns: StandardDns.provider,
          sources: sources,
        );
        await expectSaid(tester, instead: false, reason: null);
      });
    }

    for (final (selection, reason) in [
      (across, dns.outOfForce.everyProviderAuto),
      (const SelectedServer(11), dns.outOfForce.chosenServers),
    ]) {
      testWidgets('Provider says $reason', (tester) async {
        await pumpStandard(
          tester,
          selection: selection,
          standardDns: StandardDns.provider,
        );
        await expectSaid(tester, instead: true, reason: reason);
      });
    }

    group('with no engine named', () {
      for (final (name, resolver, selection, mode, instead, reason) in [
        (
          'a resolver an engine may read says nothing',
          'udp://9.9.9.9',
          _ownAuto,
          EngineMode.auto,
          false,
          null,
        ),
        (
          'a resolver no engine reads is stood in for',
          'h3://dns.example.com',
          _ownAuto,
          EngineMode.auto,
          true,
          null,
        ),
        (
          'a resolver the pinned Xray does not read is stood in for',
          'udp://9.9.9.9',
          _ownAuto,
          EngineMode.xray,
          true,
          null,
        ),
        (
          'DoT on the pinned Xray is named',
          'tls://dns.example.com',
          _ownAuto,
          EngineMode.xray,
          true,
          labels.dns.dotNote,
        ),
        (
          'a refused address is named',
          '10.0.0.1',
          _ownAuto,
          EngineMode.auto,
          true,
          refused,
        ),
        (
          'the servers chosen are named',
          'udp://9.9.9.9',
          across,
          EngineMode.auto,
          true,
          dns.outOfForce.everyProviderAuto,
        ),
      ]) {
        testWidgets(name, (tester) async {
          await pumpStandard(
            tester,
            selection: selection,
            standardDns: StandardDns.provider,
            providerDns: resolver,
            sources: _sources(protocol: ServerProtocol.hysteria2),
            engineMode: mode,
            linksChecked: false,
          );
          await expectSaid(tester, instead: instead, reason: reason);
        });
      }

      testWidgets('a group switched off is stood in for', (tester) async {
        await pumpStandard(
          tester,
          selection: _ownAuto,
          standardDns: StandardDns.provider,
          enabled: false,
          linksChecked: false,
        );
        await expectSaid(tester, instead: true, reason: null);
      });
    });

    testWidgets('another choice says nothing of it', (tester) async {
      await pumpStandard(tester, selection: across);
      await expectSaid(tester, instead: false, reason: null);
    });

    testWidgets('a server that only Mihomo reads is asked where the servers '
        'run on Mihomo', (tester) async {
      await pumpStandard(
        tester,
        selection: _ownAuto,
        standardDns: StandardDns.provider,
        providerDns: 'udp://9.9.9.9',
        sources: _sources(protocol: ServerProtocol.hysteria2),
      );
      await expectSaid(tester, instead: false, reason: null);
    });

    for (final selection in [_ownAuto, across]) {
      testWidgets('a group switched off does not blame the servers of '
          '$selection', (tester) async {
        await pumpStandard(
          tester,
          selection: selection,
          standardDns: StandardDns.provider,
          enabled: false,
        );
        await expectSaid(tester, instead: true, reason: null);
      });
    }

    for (final (server, reason) in [
      ('10.0.0.1', refused),
      ('tls://dns.example.com', labels.dns.dotNote),
    ]) {
      testWidgets('$server on Xray says $reason', (tester) async {
        await pumpStandard(
          tester,
          selection: _ownAuto,
          standardDns: StandardDns.provider,
          providerDns: server,
        );
        await expectSaid(tester, instead: true, reason: reason);
      });
    }
  });

  group('Advanced', () {
    Future<void> pumpAdvanced(
      WidgetTester tester, {
      required ServerSelection selection,
      ShellMode mode = ShellMode.desktopAdvanced,
      Set<int>? ownGroupServers,
    }) async {
      await pumpScreen(
        tester,
        framed(advancedRoutingPage()),
        mode: mode,
        size: mode == ShellMode.mobile ? const Size(390, 2600) : null,
        overrides: [
          ...advancedRoutingOverrides(
            repository: recordingRuleRepository(),
            selection: selection,
            providers: _sources(),
            state: RoutingState(
              groups: [
                routingGroup(id: 1, position: 0, isDefault: true, rules: []),
                routingGroup(
                  id: 3,
                  position: 1,
                  providerId: _provider,
                  label: 'Example VPN',
                  rules: [RoutingRuleView(rule: _rule)],
                ),
                if (ownGroupServers != null)
                  routingGroup(
                    id: 2,
                    position: 2,
                    label: 'Work',
                    serverGroupIds: ownGroupServers,
                    rules: [],
                  ),
              ],
            ),
          ),
          serverPickProvider.overrideWithValue(pick),
        ],
        // As in [pumpStandard].
        tickersEnabled: true,
      );
      await pumpFrames(tester, frames: 12);
    }

    for (final mode in [ShellMode.desktopAdvanced, ShellMode.mobile]) {
      testWidgets('the row says why and picks the provider\'s Auto, $mode', (
        tester,
      ) async {
        await pumpAdvanced(
          tester,
          selection: const SelectedAllProviders(),
          mode: mode,
        );
        expect(find.text(why.everyProviderAuto), findsOneWidget);

        await tester.tap(find.text(why.providerAuto));
        await pumpFrames(tester);
        expect(picked, [_ownAuto]);
      });
    }

    testWidgets('the provider\'s own Auto shows nothing of it', (tester) async {
      await pumpAdvanced(tester, selection: _ownAuto);
      expect(find.text(why.everyProviderAuto), findsNothing);
      expect(find.text(why.providerAuto), findsNothing);
    });

    testWidgets('a group of the user\'s own says it with no Auto to offer', (
      tester,
    ) async {
      await pumpAdvanced(
        tester,
        selection: SelectedBalancer(ProviderGroupKey(manualProvider.id)),
        ownGroupServers: {ownServersId, _provider},
      );
      expect(find.text(why.chosenServers), findsNWidgets(2));
      expect(find.text(why.providerAuto), findsOneWidget);
      expect(find.textContaining(', Example VPN'), findsOneWidget);
    });

    testWidgets('a group applied to no servers says only that', (tester) async {
      await pumpAdvanced(
        tester,
        selection: SelectedBalancer(ProviderGroupKey(manualProvider.id)),
        ownGroupServers: const {},
      );
      expect(find.text(why.chosenServers), findsOneWidget);
      expect(find.text(labels.scope.none), findsOneWidget);
    });

    testWidgets('on the desktop Tab reaches the link and Enter presses it', (
      tester,
    ) async {
      await pumpAdvanced(tester, selection: const SelectedAllProviders());
      await pressByKeyboard(tester, find.text(why.providerAuto));
      expect(picked, [_ownAuto]);
    });

    testWidgets('What applies goes back to the home\'s choice with its link', (
      tester,
    ) async {
      final servers = AppLocale.en.translations.serverSelection;
      await pumpAdvanced(tester, selection: _ownAuto);
      await tester.tap(find.text(labels.preview.action));
      await pumpFrames(tester, frames: 12);
      expect(find.text(why.providerAuto), findsNothing);

      await tester.tap(find.text(servers.change));
      await pumpFrames(tester, frames: 12);
      await tester.tap(find.text(servers.auto.title));
      await pumpFrames(tester, frames: 12);
      expect(find.text(why.everyProviderAuto), findsOneWidget);

      await tester.tap(find.text(why.providerAuto));
      await pumpFrames(tester, frames: 12);
      expect(picked, [_ownAuto]);
      expect(find.text(why.everyProviderAuto), findsNothing);
    });

    testWidgets('What applies names the group it leaves out, and its link is '
        'the home\'s pick', (tester) async {
      await pumpAdvanced(tester, selection: const SelectedAllProviders());
      await tester.tap(find.text(labels.preview.action));
      await pumpFrames(tester, frames: 12);

      expect(find.text(why.everyProviderAuto), findsNWidgets(2));
      await tester.tap(find.text(why.providerAuto).last);
      await pumpFrames(tester);
      expect(picked, [_ownAuto]);
    });
  });
}
