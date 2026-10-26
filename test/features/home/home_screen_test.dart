// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/layout/shell_mode.dart';
import 'package:glitch_vpn/core/ui/connect_button.dart';
import 'package:glitch_vpn/core/ui/glitch_options_menu.dart';
import 'package:glitch_vpn/core/theme/glitch_tokens.dart';
import 'package:glitch_vpn/core/ui/connection_info_panel.dart';
import 'package:glitch_vpn/core/ui/failure_reporter.dart';
import 'package:glitch_vpn/core/ui/glitch_toast.dart';
import 'package:glitch_vpn/core/ui/glitch_button.dart';
import 'package:glitch_vpn/core/ui/select_server_button.dart';
import 'package:glitch_vpn/core/ui/glitch_dialog.dart';
import 'package:glitch_vpn/core/result.dart';
import 'package:glitch_vpn/data/data_providers.dart';
import 'package:glitch_vpn/data/db/app_database.dart';
import 'package:glitch_vpn/data/db/tables.dart';
import 'package:glitch_vpn/data/repositories/active_connection.dart';
import 'package:glitch_vpn/data/repositories/config_repository.dart';
import 'package:glitch_vpn/data/repositories/repository_failure.dart';
import 'package:glitch_vpn/data/repositories/settings_repository.dart';
import 'package:glitch_vpn/data/repositories/store_failure.dart';
import 'package:glitch_vpn/data/sources/parse_failure.dart';
import 'package:glitch_vpn/data/sources/parsed_server.dart';
import 'package:glitch_vpn/data/sources/routing_merge_plan.dart';
import 'package:glitch_vpn/data/sources/routing_profile.dart';
import 'package:glitch_vpn/data/vpn/vpn_service.dart';
import 'package:glitch_vpn/features/home/application/home_notifier.dart';
import 'package:glitch_vpn/features/home/presentation/add_config_stepper.dart';
import 'package:glitch_vpn/features/home/presentation/home_screen.dart';
import 'package:glitch_vpn/i18n/translations.g.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart' show VpnEngine;
import 'package:glitch_vpn_core/vpn_status_channel.dart';

import '../../support/fake_vpn_service.dart';
import '../../support/fixtures.dart';
import '../../support/home_harness.dart';
import '../../support/pump_screen.dart';

final _labels = AppLocale.en.translations;

/// Tall enough for the connect section and the whole list at once, which the
/// phone's frame is not.
final _tallMobile = Size(ShellMode.mobile.frame.width, 1400);

Future<void> _pumpHome(
  WidgetTester tester, {
  required List<SavedServer> servers,
  FakeVpnService? vpn,
  Size? size,
}) => pumpHome(
  tester,
  root: const HomeScreen(),
  overrides: homeOverrides(
    vpn: vpn ?? FakeVpnService(),
    groups: [ProviderWithServers(provider: manualProvider, servers: servers)],
  ),
  size: size,
);

Future<void> _pumpFailure(
  WidgetTester tester,
  Result<void, ConnectFailure> result,
) async {
  await pumpScreen(
    tester,
    Builder(
      builder:
          (context) => TextButton(
            onPressed: () => connectFailureReporter(context)(result),
            child: const Text('connect'),
          ),
    ),
    settle: false,
    tickersEnabled: true,
  );

  await tester.tap(find.text('connect'));
  await pumpFrames(tester);
}

/// The kebab has to reach the real repository for the refusal to be worth
/// testing, but the list itself stays on the stubbed stream: drift's query
/// streams outlive the widget tree and trip the harness on a pending timer.
/// That the row survives is asserted against the database the list reads from.
({AppDatabase db, ActiveConnection active, ConfigRepository repository})
_liveStore() {
  final db = inMemoryStore();
  final active = ActiveConnection(FakeVpnService(), SettingsRepository(db));
  return (db: db, active: active, repository: ConfigRepository(db, active));
}

/// The repository reads a payload on a worker isolate, which the test clock
/// never completes, so the call runs in real time.
Future<AddConfigsResult> _addConfigs(
  WidgetTester tester,
  ConfigRepository repository,
  String blob, {
  int? providerId,
}) async =>
    (await tester.runAsync(
      () => repository.addConfigs(blob, providerId: providerId),
    ))!;

Future<void> _pumpLiveHome(
  WidgetTester tester, {
  required AppDatabase db,
  required ActiveConnection active,
  required ConfigProvider provider,
  required List<SavedServer> servers,
  FakeVpnService? vpn,
}) => pumpHome(
  tester,
  root: const HomeScreen(),
  overrides: homeOverrides(
    db: db,
    active: active,
    vpn: vpn ?? FakeVpnService(),
    groups: [ProviderWithServers(provider: provider, servers: servers)],
  ),
  size: _tallMobile,
);

/// Opens the provider choice from the home screen.
Future<void> _openProviders(WidgetTester tester) async {
  await tester.tap(find.byType(SelectServerButton));
  await pumpFrames(tester);
}

/// Opens the servers of the group of own configs, the way the user does: the
/// provider choice, then its row.
Future<void> _openOwnServers(WidgetTester tester) async {
  await _openProviders(tester);
  // The home's button names the same provider, so the panel's row is the last.
  await tester.tap(find.text(_labels.serverSelection.myOwnServers).last);
  await pumpFrames(tester);
}

/// Picks the server named [name] in the open list, which closes the panel.
Future<void> _pickServer(WidgetTester tester, String name) async {
  await tester.tap(find.text(name));
  await pumpFrames(tester);
}

SelectedServerLabel _buttonLabel(WidgetTester tester) =>
    tester.widget<ConnectButton>(find.byType(ConnectButton)).selectedServer!;

String? _infoValue(WidgetTester tester, String label) =>
    tester
        .widget<ConnectionInfoPanel>(find.byType(ConnectionInfoPanel))
        .entries
        .where((entry) => entry.label == label)
        .map(
          (entry) => switch (entry) {
            ConnectionInfoValue(:final value) => value,
            ConnectionInfoName(:final value) => value,
            ConnectionInfoCountry(:final value) => value,
            ConnectionInfoProtocol(:final protocol) => protocol.label,
          },
        )
        .firstOrNull;

/// Chooses Delete from a row's menu and the verb of the dialog it opens.
Future<void> _chooseDelete(WidgetTester tester, Finder menu) async {
  await tester.tap(menu);
  await pumpFrames(tester);
  await tester.tap(find.text(_labels.home.delete));
  await pumpFrames(tester);
  await tester.tap(
    find
        .descendant(
          of: find.byType(GlitchDialog),
          matching: find.byType(GlitchButton),
        )
        .last,
  );
  await pumpFrames(tester);
}

void main() {
  setUpAll(loadAppFonts);

  testWidgets('connect with servers but none picked asks for one', (
    tester,
  ) async {
    final vpn = FakeVpnService(failure: const NothingSelected());
    await _pumpHome(tester, servers: [savedServer(1, 'A')], vpn: vpn);

    await tester.tap(find.byType(ConnectButton));
    await pumpFrames(tester);

    expect(vpn.connected, isNull);
    expect(find.byType(GlitchToast), findsOneWidget);
    expect(find.text(_labels.connectionInfo.notSelected), findsWidgets);
    expect(find.text(_labels.connectFailure.nothingSelected), findsNothing);
    expect(find.byType(AddConfigStepperBody), findsNothing);
  });

  testWidgets('a connection that cannot start says why', (tester) async {
    await _pumpFailure(
      tester,
      const Err(
        NoEngineCarriesGroup(
          protocols: {ServerProtocol.vless, ServerProtocol.amneziaWg},
          available: {VpnEngine.xray, VpnEngine.awg},
        ),
      ),
    );

    expect(
      find.text(
        _labels.connectFailure.noEngineCarriesGroup(
          protocols:
              '${ServerProtocol.vless.label}, '
              '${ServerProtocol.amneziaWg.label}',
          engines: '${VpnEngine.xray.name}, ${VpnEngine.awg.name}',
        ),
      ),
      findsOneWidget,
    );
    expect(
      tester.widget<GlitchToast>(find.byType(GlitchToast)).type,
      GlitchToastType.error,
    );
  });

  testWidgets('an empty selection says so in its own words', (tester) async {
    await _pumpFailure(tester, const Err(NothingSelected()));

    expect(find.text(_labels.connectFailure.nothingSelected), findsOneWidget);
    expect(find.text(_labels.connectionInfo.notSelected), findsNothing);
  });

  testWidgets('a connection that started says nothing', (tester) async {
    await _pumpFailure(tester, const Ok(null));

    expect(find.byType(GlitchToast), findsNothing);
  });

  testWidgets('connect with nothing saved still offers to add a config', (
    tester,
  ) async {
    await _pumpHome(tester, servers: []);

    await tester.tap(find.byType(ConnectButton));
    await pumpFrames(tester);

    expect(find.byType(AddConfigStepperBody), findsOneWidget);
    expect(find.byType(GlitchToast), findsNothing);
  });

  testWidgets('an empty home offers one way in and no status', (tester) async {
    await _pumpHome(tester, servers: []);

    expect(find.text(_labels.home.empty.title), findsOneWidget);
    expect(find.text(_labels.home.empty.description), findsOneWidget);
    expect(find.byType(ConnectionInfoPanel), findsNothing);
    expect(
      tester.widget<ConnectButton>(find.byType(ConnectButton)).dimmed,
      true,
    );

    await tester.tap(find.text(_labels.home.empty.action));
    await pumpFrames(tester);

    expect(find.byType(AddConfigStepperBody), findsOneWidget);
  });

  testWidgets(
    'a panel closed while its add is running leaves the home screen',
    (tester) async {
      final store = _liveStore();
      await _pumpLiveHome(
        tester,
        db: store.db,
        active: store.active,
        provider: manualProvider,
        servers: [],
      );
      await tester.tap(find.byType(ConnectButton));
      await pumpFrames(tester);

      await tester.enterText(
        find.byType(TextField),
        'vless://uuid@a.example.com:443#A',
      );
      // The text is read on a worker isolate, in real time.
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 200)),
      );
      await tester.pump();
      await tester.tap(find.text(_labels.addConfig.submit));
      await tester.binding.handlePopRoute();
      // The add finishes in real time, somewhere in the panel's exit.
      for (var frame = 0; frame < 10; frame++) {
        await tester.pump(const Duration(milliseconds: 25));
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 25)),
        );
      }
      await pumpFrames(tester);

      expect(find.byType(AddConfigStepperBody), findsNothing);
      expect(find.byType(ConnectButton), findsOneWidget);
    },
  );

  testWidgets('deleting the connected server is refused and the row stays', (
    tester,
  ) async {
    final store = _liveStore();
    final server =
        (await _addConfigs(
          tester,
          store.repository,
          'vless://uuid@a.example.com:443#A',
        )).added.single;
    await store.active.started([server.id]);

    await _pumpLiveHome(
      tester,
      db: store.db,
      active: store.active,
      provider: manualProvider,
      servers: [server],
    );
    await _openOwnServers(tester);

    await _chooseDelete(tester, find.byType(GlitchOptionsMenu).last);

    expect(
      find.text(_labels.providerGroup.serverConnected(name: 'A')),
      findsOneWidget,
    );
    expect(
      tester.widget<GlitchToast>(find.byType(GlitchToast)).type,
      GlitchToastType.error,
    );
    expect(find.text('A'), findsOneWidget);
    expect(await store.db.select(store.db.servers).get(), hasLength(1));
  });

  testWidgets('deleting the group holding it is refused and the group stays', (
    tester,
  ) async {
    final store = _liveStore();
    final group = await store.db
        .into(store.db.providers)
        .insertReturning(
          ProvidersCompanion.insert(
            name: 'Remote',
            kind: ProviderKind.subscription,
          ),
        );
    final server =
        (await _addConfigs(
          tester,
          store.repository,
          'vless://uuid@a.example.com:443#A',
          providerId: group.id,
        )).added.single;
    await store.active.started([server.id]);

    await _pumpLiveHome(
      tester,
      db: store.db,
      active: store.active,
      provider: group,
      servers: [server],
    );
    await _openProviders(tester);

    await _chooseDelete(tester, find.byType(GlitchOptionsMenu).first);

    expect(
      find.text(_labels.providerGroup.groupConnected(name: 'Remote')),
      findsOneWidget,
    );
    expect(
      tester.widget<GlitchToast>(find.byType(GlitchToast)).type,
      GlitchToastType.error,
    );
    expect(find.text('Remote'), findsOneWidget);
    expect(await store.db.select(store.db.providers).get(), hasLength(2));
  });

  group('the group menu', () {
    Future<void> openGroupMenu(
      WidgetTester tester,
      ConfigProvider provider,
    ) async {
      await pumpHome(
        tester,
        root: const HomeScreen(),
        overrides: homeOverrides(
          vpn: FakeVpnService(),
          groups: [
            ProviderWithServers(
              provider: provider,
              servers: [savedServer(1, 'A')],
            ),
          ],
        ),
        size: _tallMobile,
      );
      await _openProviders(tester);
      await tester.tap(find.byType(GlitchOptionsMenu).first);
      await pumpFrames(tester);
    }

    testWidgets('offers rename on the group of own configs', (tester) async {
      await openGroupMenu(tester, manualProvider);

      expect(find.text(_labels.home.rename), findsOneWidget);
    });

    testWidgets('leaves the name of a subscription to its provider', (
      tester,
    ) async {
      await openGroupMenu(
        tester,
        manualProvider.copyWith(
          kind: ProviderKind.subscription,
          deletable: true,
        ),
      );

      expect(find.text(_labels.home.rename), findsNothing);
    });
  });

  group('deleting a disconnected server', () {
    Future<({AppDatabase db, SavedServer server})> deleteTheOnlyServer(
      WidgetTester tester,
    ) async {
      final store = _liveStore();
      final server =
          (await _addConfigs(
            tester,
            store.repository,
            'vless://uuid@a.example.com:443#A',
          )).added.single;

      await _pumpLiveHome(
        tester,
        db: store.db,
        active: store.active,
        provider: manualProvider,
        servers: [server],
      );
      await _openOwnServers(tester);

      await _chooseDelete(tester, find.byType(GlitchOptionsMenu).last);
      return (db: store.db, server: server);
    }

    testWidgets(
      'takes the row at once and counts down to keeping it that way',
      (tester) async {
        final deleted = await deleteTheOnlyServer(tester);

        expect(await deleted.db.select(deleted.db.servers).get(), isEmpty);
        expect(
          tester.widget<GlitchToast>(find.byType(GlitchToast)).type,
          GlitchToastType.success,
        );
        expect(find.text(_labels.home.deleteServer.title), findsOneWidget);
        expect(
          find.text(
            _labels.home.deleteServer.countdown(
              n: 5,
              name: deleted.server.name,
            ),
          ),
          findsOneWidget,
        );
      },
    );

    testWidgets('brings the row back untouched when the undo is taken', (
      tester,
    ) async {
      final deleted = await deleteTheOnlyServer(tester);

      await tester.tap(find.text(_labels.home.deleteServer.undo));
      await pumpFrames(tester);

      expect(await deleted.db.select(deleted.db.servers).get(), [
        deleted.server,
      ]);
      expect(find.byType(GlitchToast), findsNothing);
    });

    testWidgets('leaves the row deleted when the countdown runs out', (
      tester,
    ) async {
      final deleted = await deleteTheOnlyServer(tester);

      await tester.pump(GlitchToast.actionDuration);
      await tester.pump();

      expect(find.byType(GlitchToast), findsNothing);
      expect(await deleted.db.select(deleted.db.servers).get(), isEmpty);
    });
  });

  testWidgets('a declined VPN permission reaches the user', (tester) async {
    final store = _liveStore();
    final server =
        (await _addConfigs(
          tester,
          store.repository,
          'vless://uuid@a.example.com:443#A',
        )).added.single;

    await _pumpLiveHome(
      tester,
      db: store.db,
      active: store.active,
      provider: manualProvider,
      servers: [server],
      vpn: FakeVpnService(failure: const VpnPermissionDenied()),
    );

    await _openOwnServers(tester);
    await _pickServer(tester, 'A');

    await tester.tap(find.byType(ConnectButton));
    await pumpFrames(tester);

    expect(find.text(_labels.connectFailure.permissionDenied), findsOneWidget);
    expect(
      tester.widget<GlitchToast>(find.byType(GlitchToast)).type,
      GlitchToastType.error,
    );
  });

  testWidgets('a list that cannot be read says which store failed', (
    tester,
  ) async {
    await pumpScreen(
      tester,
      const HomeScreen(),
      overrides: [
        appDatabaseProvider.overrideWithValue(inMemoryStore()),
        vpnServiceProvider.overrideWithValue(FakeVpnService()),
        configGroupsProvider.overrideWith(
          (ref) => Stream.error(const StoreKeyUnavailable()),
        ),
      ],
      settle: false,
      tickersEnabled: true,
    );
    await pumpFrames(tester);

    expect(find.text(_labels.storeFailure.keyUnavailable), findsOneWidget);
    expect(find.text(_labels.storeFailure.unreadable), findsNothing);
  });

  /// The toast lives in the root overlay and outlives the row that raised it,
  /// so a reporter looked up inside the action would find nothing by then.
  testWidgets('an undo that cannot put the row back says so', (tester) async {
    final store = _liveStore();
    final server =
        (await _addConfigs(
          tester,
          store.repository,
          'vless://uuid@a.example.com:443#A',
        )).added.single;

    await _pumpLiveHome(
      tester,
      db: store.db,
      active: store.active,
      provider: manualProvider,
      servers: [server],
    );
    await _openOwnServers(tester);
    await _chooseDelete(tester, find.byType(GlitchOptionsMenu).last);

    await store.db.customStatement('DELETE FROM providers');

    await tester.tap(find.text(_labels.home.deleteServer.undo));
    await pumpFrames(tester);

    expect(
      find.text(_labels.providerGroup.serverGroupMissing(name: 'A')),
      findsOneWidget,
    );
    expect(
      tester.widget<GlitchToast>(find.byType(GlitchToast)).type,
      GlitchToastType.error,
    );
  });

  group('the addresses traffic leaves by', () {
    Future<FakeVpnService> connectedPanel(WidgetTester tester) async {
      final vpn = FakeVpnService();
      await _pumpHome(
        tester,
        servers: [savedServer(1, 'A')],
        vpn: vpn,
        size: _tallMobile,
      );

      vpn.emit(VpnStatus.connected);
      await pumpFrames(tester);

      await tester.tap(find.byType(ConnectionInfoPanel));
      await pumpFrames(tester);
      return vpn;
    }

    testWidgets('read as unknown until the core reports them', (tester) async {
      await connectedPanel(tester);

      expect(
        find.text(_labels.connectionInfo.address.pending),
        findsNWidgets(2),
      );
    });

    testWidgets('replace the placeholders once they land', (tester) async {
      final vpn = await connectedPanel(tester);

      vpn.emitExternalIp(ipv4: '203.0.113.7', ipv6: '2001:db8::1');
      await pumpFrames(tester);

      expect(find.text('203.0.113.7'), findsOneWidget);
      expect(find.text('2001:db8::1'), findsOneWidget);
      expect(find.text(_labels.connectionInfo.address.pending), findsNothing);
    });

    testWidgets('never borrow the address the client dials in to', (
      tester,
    ) async {
      final vpn = await connectedPanel(tester);

      vpn.emitExternalIp(ipv4Error: 'unsupported', ipv6Error: 'unsupported');
      await pumpFrames(tester);

      expect(find.text('A.example.com'), findsNothing);
      expect(find.text(savedServer(1, 'A').host), findsNothing);
      expect(
        find.text(_labels.connectionInfo.address.unsupported),
        findsNWidgets(2),
      );
    });

    testWidgets('say which reason each absent one has', (tester) async {
      final vpn = await connectedPanel(tester);

      vpn.emitExternalIp(
        ipv4Error: 'Get "https://api.ipify.org": dial tcp: no route',
        ipv6Error: 'disabled',
      );
      await pumpFrames(tester);

      expect(find.text(_labels.connectionInfo.address.failed), findsOneWidget);
      expect(
        find.text(_labels.connectionInfo.address.disabled),
        findsOneWidget,
      );
      expect(find.textContaining('ipify'), findsNothing);
    });
  });

  group('what a live tunnel is named after', () {
    late List<SavedServer> servers;

    Future<FakeVpnService> connectedThroughA(WidgetTester tester) async {
      final store = _liveStore();
      final vpn = FakeVpnService();
      servers =
          (await _addConfigs(
            tester,
            store.repository,
            'vless://uuid@A.example.com:443#A\n'
            'vless://uuid@B.example.com:443#B',
          )).added;

      await _pumpLiveHome(
        tester,
        db: store.db,
        active: store.active,
        provider: manualProvider,
        servers: servers,
        vpn: vpn,
      );
      await _openOwnServers(tester);
      await _pickServer(tester, 'A');
      await tester.tap(find.byType(ConnectButton));
      await pumpFrames(tester);

      vpn.emit(VpnStatus.connected);
      await pumpFrames(tester);
      return vpn;
    }

    testWidgets('is the selection until the session’s first report', (
      tester,
    ) async {
      await connectedThroughA(tester);

      expect(_buttonLabel(tester).name, 'A');
      expect(_infoValue(tester, _labels.connectionInfo.serverName), 'A');
    });

    /// A balancer moves its own pick mid-session, so the panel would otherwise
    /// name an exit node the tunnel has already left.
    testWidgets('follows the pick the core moves to', (tester) async {
      final vpn = await connectedThroughA(tester);
      await _openOwnServers(tester);
      await tester.tap(find.text(_labels.serverSelection.auto.title));
      await pumpFrames(tester);
      vpn.emit(VpnStatus.connected);
      await pumpFrames(tester);

      // The core's remark differs from the row's name, so only the saved row
      // reads as 'B'; the host is spelled as the link wrote it.
      final picked = liveServer('core-B', host: 'B.example.com', index: 1);
      vpn.emitSelection(
        reportedPool(servers: [liveServer('A'), picked], selected: picked),
      );
      await pumpFrames(tester);

      expect(_buttonLabel(tester).name, 'B');
      expect(_infoValue(tester, _labels.connectionInfo.serverName), 'B');
    });

    testWidgets('is the pool when the strategy picks per connection', (
      tester,
    ) async {
      final vpn = await connectedThroughA(tester);

      vpn.emitSelection(
        reportedPool(servers: [liveServer('A'), liveServer('B')]),
      );
      await pumpFrames(tester);

      expect(_buttonLabel(tester).balancer, isTrue);
      expect(
        _infoValue(tester, _labels.connectionInfo.serverName),
        _labels.connectionInfo.live.balancing(count: 2),
      );
    });

    testWidgets('is the node a tap moved the tunnel onto', (tester) async {
      final vpn = await connectedThroughA(tester);

      await _openOwnServers(tester);
      await _pickServer(tester, 'B');

      expect(vpn.disconnects, 1);
      expect(vpn.connected!.single.rawLink, servers.last.rawLink);
    });
  });

  testWidgets('picking the balancer labels the button and drops the server', (
    tester,
  ) async {
    await _pumpHome(
      tester,
      servers: [savedServer(1, 'A'), savedServer(2, 'B')],
      size: _tallMobile,
    );

    await _openOwnServers(tester);
    await _pickServer(tester, 'A');
    expect(
      tester
          .widget<ConnectButton>(find.byType(ConnectButton))
          .selectedServer!
          .name,
      'A',
    );

    await _openOwnServers(tester);
    await tester.tap(find.text(_labels.serverSelection.auto.title));
    await pumpFrames(tester);

    final label =
        tester
            .widget<ConnectButton>(find.byType(ConnectButton))
            .selectedServer!;
    expect(label.balancer, isTrue);
    expect(label.name, _labels.home.balancer);
  });

  testWidgets(
    'refreshing a subscription names each refused entry and a refused profile',
    (tester) async {
      final provider = manualProvider.copyWith(
        id: 2,
        name: 'Remote',
        kind: ProviderKind.subscription,
      );
      await pumpHome(
        tester,
        root: const HomeScreen(),
        overrides: [
          ...homeOverrides(
            vpn: FakeVpnService(),
            groups: [
              ProviderWithServers(
                provider: provider,
                servers: [savedServer(1, 'A', providerId: 2)],
              ),
            ],
            subscriptions: {
              2: subscriptionWithProvider(
                providerId: 2,
                providerName: 'Remote',
              ),
            },
          ),
          homeControllerProvider.overrideWith(_RefusingRefreshController.new),
        ],
        size: _tallMobile,
      );

      await _openProviders(tester);
      await tester.tap(find.text('Remote'));
      await pumpFrames(tester);
      final icons = tester.element(find.byType(HomeScreen)).tokens.icons;
      await tester.tap(find.byIcon(icons.refresh));
      await pumpFrames(tester);

      final expectedEntry = _labels.addConfig.rejectedEntry(
        entry: 'ssr://…',
        reason: _labels.configImport.unsupportedScheme(scheme: 'ssr'),
      );
      final expectedProfile = _labels.routingLink.refused.profile;
      final expectedCount = _labels.addConfig.rejected(count: 2);
      final secondEntry = _labels.addConfig.rejectedEntry(
        entry: 'vless://…',
        reason: _labels.configImport.unsupportedScheme(scheme: 'vless'),
      );
      expect(
        find.text(
          '$expectedCount · $expectedProfile · $expectedEntry · $secondEntry',
        ),
        findsOneWidget,
      );
      expect(
        tester.widget<GlitchToast>(find.byType(GlitchToast)).type,
        GlitchToastType.warning,
      );
    },
  );

  group('the select-server button', () {
    testWidgets('says no server is chosen and opens the provider choice', (
      tester,
    ) async {
      await _pumpHome(tester, servers: [savedServer(1, 'A')]);

      expect(find.text(_labels.connectionInfo.notSelected), findsWidgets);
      expect(find.text(_labels.serverSelection.change), findsNothing);

      await _openProviders(tester);
      expect(find.text(_labels.serverSelection.chooseProvider), findsOneWidget);
    });

    testWidgets('names the server picked and its provider', (tester) async {
      await _pumpHome(
        tester,
        servers: [savedServer(1, 'Amsterdam 1', countryCode: 'nl')],
        size: _tallMobile,
      );

      await _openOwnServers(tester);
      await _pickServer(tester, 'Amsterdam 1');

      final button = find.byType(SelectServerButton);
      expect(
        find.descendant(of: button, matching: find.text('Amsterdam 1')),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: button,
          matching: find.text(_labels.serverSelection.myOwnServers),
        ),
        findsOneWidget,
      );
    });

    testWidgets('ends in Change on the simple desktop', (tester) async {
      await pumpHome(
        tester,
        root: const HomeScreen(),
        overrides: homeOverrides(
          vpn: FakeVpnService(),
          groups: [
            ProviderWithServers(
              provider: manualProvider,
              servers: [savedServer(1, 'A')],
            ),
          ],
        ),
        mode: ShellMode.desktopSimple,
      );

      await tester.tap(find.text(_labels.serverSelection.change));
      await pumpFrames(tester);
      expect(find.text(_labels.serverSelection.chooseProvider), findsOneWidget);
    });
  });
}

class _RefusingRefreshController extends HomeController {
  @override
  Future<Result<RefreshRefusals, RepositoryFailure>> refreshSubscription(
    int providerId,
  ) async => const Ok(
    RefreshRefusals(
      refused: [
        UnsupportedScheme('ssr://…', 'ssr'),
        UnsupportedScheme('vless://…', 'vless'),
      ],
      profileRefused: RoutingLinkProfileRefused(RoutingProfileEmpty()),
    ),
  );
}
