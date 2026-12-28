// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart' show ProviderScope;
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/ui/choice_rows.dart';
import 'package:glitch/core/ui/connect_button.dart';
import 'package:glitch/core/ui/glitch_options_menu.dart';
import 'package:glitch/core/ui/connection_status.dart';
import 'package:glitch/core/ui/select_server_button.dart';
import 'package:glitch/core/ui/selection_server_button.dart';
import 'package:glitch/core/ui/failure_reporter.dart';
import 'package:glitch/core/ui/glitch_field.dart';
import 'package:glitch/core/ui/glitch_loader.dart';
import 'package:glitch/core/ui/glitch_toast.dart';
import 'package:glitch/core/ui/keyboard_focus.dart';
import 'package:glitch/core/ui/glitch_button.dart';
import 'package:glitch/core/ui/glitch_dialog.dart';
import 'package:glitch/core/result.dart';
import 'package:glitch/core/utils/untrusted_input.dart'
    show maximumDisplayedText;
import 'package:glitch/data/data_providers.dart';
import 'package:glitch/data/db/app_database.dart';
import 'package:glitch/data/db/tables.dart';
import 'package:glitch/data/live_session.dart';
import 'package:glitch/data/net/fetch_leave.dart';
import 'package:glitch/data/repositories/active_connection.dart';
import 'package:glitch/data/repositories/config_repository.dart';
import 'package:glitch/data/repositories/repository_failure.dart';
import 'package:glitch/data/repositories/server_selection.dart';
import 'package:glitch/data/repositories/settings_repository.dart';
import 'package:glitch/data/repositories/store_failure.dart';
import 'package:glitch/data/sources/parse_failure.dart';
import 'package:glitch/data/sources/routing_link_import.dart';
import 'package:glitch/data/sources/routing_profile.dart';
import 'package:glitch/data/vpn/vpn_service.dart';
import 'package:glitch/data/vpn/windows_kill_switch.dart';
import 'package:glitch/features/home/application/home_notifier.dart';
import 'package:glitch/features/home/application/subscription_details.dart';
import 'package:glitch/features/home/presentation/add_config_stepper.dart';
import 'package:glitch/features/home/presentation/home_screen.dart';
import 'package:glitch/features/home/presentation/server_actions.dart';
import 'package:glitch/features/home/presentation/play_status_head.dart';
import 'package:glitch/i18n/translations.g.dart';
import 'package:glitch_vpn_core/vpn_stats_channel.dart';
import 'package:glitch_vpn_core/vpn_status_channel.dart';

import '../../support/copy_button.dart';
import '../../support/fake_vpn_service.dart';
import '../../support/fake_windows_kill_switch.dart';
import '../../support/field_ring.dart';
import '../../support/fixtures.dart';
import '../../support/home_harness.dart';
import '../../support/pump_screen.dart';

final _labels = AppLocale.en.translations;

class _RestoringSelection extends SettingsRepository {
  _RestoringSelection(super.db);

  final ready = Completer<void>();

  @override
  Future<ServerSelection?> readSelection() async {
    await ready.future;
    return super.readSelection();
  }
}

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
_liveStore({FakeVpnService? vpn}) {
  final db = inMemoryStore();
  final active = ActiveConnection(
    vpn ?? FakeVpnService(),
    SettingsRepository(db),
  );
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
  List<Override> overrides = const [],
}) => pumpHome(
  tester,
  root: const HomeScreen(),
  overrides: [
    ...homeOverrides(
      db: db,
      active: active,
      vpn: vpn ?? FakeVpnService(),
      groups: [ProviderWithServers(provider: provider, servers: servers)],
    ),
    ...overrides,
  ],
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

SelectServerButton _selectButton(WidgetTester tester) =>
    tester.widget<SelectServerButton>(find.byType(SelectServerButton));

ConnectionStatus _status(WidgetTester tester) =>
    tester.widget<ConnectionStatus>(find.byType(ConnectionStatus));

/// Chooses Delete from a row's menu and the verb of the dialog it opens.
/// Opens [menu] by a tap on its ⋮, or by a long press where the row has no ⋮,
/// as an own server's row on the phone.
Future<void> _chooseDelete(
  WidgetTester tester,
  Finder menu, {
  bool longPress = false,
}) async {
  await (longPress ? tester.longPress(menu) : tester.tap(menu));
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

  testWidgets('connect with servers but none picked opens the selection', (
    tester,
  ) async {
    final vpn = FakeVpnService(failure: const NothingSelected());
    await _pumpHome(tester, servers: [savedServer(1, 'A')], vpn: vpn);

    await tester.tap(find.byType(ConnectButton));
    await pumpFrames(tester);

    expect(vpn.connected, isNull);
    expect(find.byType(GlitchToast), findsNothing);
    expect(find.text(_labels.serverSelection.chooseProvider), findsOneWidget);
    expect(find.byType(AddConfigStepperBody), findsNothing);
  });

  testWidgets('a press while restoring the saved selection connects it', (
    tester,
  ) async {
    final store = _liveStore();
    final settings = _RestoringSelection(store.db);
    final servers =
        (await _addConfigs(
          tester,
          store.repository,
          'vless://uuid@a.example.com:443#A',
        )).added;
    await tester.runAsync(
      () => settings.setSelection(SelectedServer(servers.single.id)),
    );
    final vpn = FakeVpnService();
    await pumpHome(
      tester,
      root: const HomeScreen(),
      mode: ShellMode.desktopSimple,
      overrides: [
        ...homeOverrides(
          db: store.db,
          active: store.active,
          vpn: vpn,
          groups: [
            ProviderWithServers(provider: manualProvider, servers: servers),
          ],
        ),
        settingsRepositoryProvider.overrideWithValue(settings),
      ],
    );

    await tester.tap(find.byType(ConnectButton));
    await pumpFrames(tester);
    expect(_status(tester).status, _labels.connectionInfo.state.connecting);
    expect(find.text(_labels.serverSelection.chooseProvider), findsNothing);

    settings.ready.complete();
    await pumpFrames(tester);
    expect(vpn.connected?.single.rawLink, servers.single.rawLink);
  });

  testWidgets('a connection that cannot start says why', (tester) async {
    await _pumpFailure(tester, const Err(NoEngineCarriesGroup()));

    expect(
      find.text(_labels.connectFailure.serverNotSupported),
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

  testWidgets('the add stepper opens with its field focused and no ring', (
    tester,
  ) async {
    GlitchFocusVisibility.instance.reset();
    await _pumpHome(tester, servers: []);

    await tester.tap(find.byType(ConnectButton));
    await pumpFrames(tester);

    final editor = tester.widget<EditableText>(find.byType(EditableText));
    expect(editor.focusNode.hasFocus, isTrue);
    expect(find.byType(GlitchField), findsOneWidget);
    expect(fieldRingOpacity(tester), 0);
  });

  testWidgets('an empty home offers one way in', (tester) async {
    await _pumpHome(tester, servers: []);

    expect(find.text(_labels.home.empty.title), findsOneWidget);
    expect(find.text(_labels.home.empty.description), findsOneWidget);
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

  testWidgets('deleting the connected server disconnects and deletes it', (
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

    final vpn = FakeVpnService();
    await _pumpLiveHome(
      tester,
      db: store.db,
      active: store.active,
      provider: manualProvider,
      servers: [server],
      vpn: vpn,
    );
    await _openOwnServers(tester);

    await _chooseDelete(tester, find.text('A'), longPress: true);

    expect(vpn.disconnects, 1);
    expect(await store.db.select(store.db.servers).get(), isEmpty);
  });

  for (final (title, mode, killSwitch) in [
    (
      'under the Windows kill switch says the internet will be blocked',
      ConnectionMode.vpn,
      true,
    ),
    (
      'in a proxy session says the proxy disconnects',
      ConnectionMode.proxy,
      false,
    ),
  ]) {
    testWidgets(
      'the question about the server in use $title',
      (tester) async {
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
          overrides: [
            statusModeProvider.overrideWithValue(mode),
            windowsKillSwitchProvider.overrideWith(
              () =>
                  FakeWindowsKillSwitch(WindowsKillSwitchState(on: killSwitch)),
            ),
          ],
        );
        await _openOwnServers(tester);
        await tester.longPress(find.text('A'));
        await pumpFrames(tester);
        await tester.tap(find.text(_labels.home.delete));
        await pumpFrames(tester);

        final words = _labels.home.confirmDelete;
        expect(
          find.text(
            killSwitch
                ? words.serverInUseKillSwitchBody
                : words.serverInUseProxyBody,
          ),
          findsOneWidget,
        );
      },
      variant: TargetPlatformVariant.only(TargetPlatform.windows),
    );
  }

  testWidgets('deleting the group holding it disconnects and deletes it', (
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

    final vpn = FakeVpnService();
    await _pumpLiveHome(
      tester,
      db: store.db,
      active: store.active,
      provider: group,
      servers: [server],
      vpn: vpn,
    );
    await _openProviders(tester);

    await _chooseDelete(tester, find.byType(GlitchOptionsMenu).first);

    expect(vpn.disconnects, 1);
    expect(await store.db.select(store.db.providers).get(), hasLength(1));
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

      await _chooseDelete(tester, find.text('A'), longPress: true);
      return (db: store.db, server: server);
    }

    testWidgets('takes the row at once and offers to keep it that way', (
      tester,
    ) async {
      final deleted = await deleteTheOnlyServer(tester);

      expect(await deleted.db.select(deleted.db.servers).get(), isEmpty);
      expect(
        tester.widget<GlitchToast>(find.byType(GlitchToast)).type,
        GlitchToastType.success,
      );
      expect(find.text(_labels.home.deleteServer.message), findsOneWidget);
    });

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
    expect(find.byType(GlitchToast), findsNothing);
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
      connectLook: ConnectLookChoice.glitchDog,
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
    await _chooseDelete(tester, find.text('A'), longPress: true);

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

  group('the status under the mascot (K9)', () {
    testWidgets('says «Not connected» with no location before a session', (
      tester,
    ) async {
      await _pumpHome(tester, servers: [savedServer(1, 'A')]);

      final status = _status(tester);
      expect(status.status, _labels.home.status.notConnected);
      expect(status.location, isNull);
      expect(status.isError, isFalse);
    });

    testWidgets('names each phase in the connection-info words', (
      tester,
    ) async {
      final vpn = FakeVpnService();
      await _pumpHome(tester, servers: [savedServer(1, 'A')], vpn: vpn);
      final words = _labels.connectionInfo.state;

      for (final (status, word) in [
        (VpnStatus.connecting, words.connecting),
        (VpnStatus.connected, words.connected),
        (VpnStatus.disconnecting, words.disconnecting),
        (VpnStatus.error, words.error),
        (VpnStatus.disconnected, _labels.home.status.notConnected),
      ]) {
        vpn.emit(status);
        await pumpFrames(tester);
        expect(_status(tester).status, word);
        expect(_status(tester).isError, status == VpnStatus.error);
      }
    });

    testWidgets('adds the session’s timer and traffic on the phone', (
      tester,
    ) async {
      final vpn = FakeVpnService();
      await _pumpHome(tester, servers: [savedServer(1, 'A')], vpn: vpn);
      expect(_status(tester).session, isNull);

      vpn.emit(VpnStatus.connected);
      await pumpFrames(tester);
      vpn.emitStats(VpnStats.now(4404019, 439398, 23 * 60000 + 58000));
      await pumpFrames(tester);

      final session = _status(tester).session!;
      expect(session.duration, '23m 58s');
      expect(session.downloaded, '4.2 MB');
      expect(session.uploaded, '429 KB');
    });

    testWidgets('draws no connection-info rows of its own', (tester) async {
      await _pumpHome(tester, servers: [savedServer(1, 'A')]);

      expect(find.text(_labels.connectionInfo.ipv4), findsNothing);
      expect(find.text(_labels.connectionInfo.provider), findsNothing);
    });
  });

  group('the start, before the core has answered (K9 collecting, SM9)', () {
    final mascot = find.byType(ConnectButton);
    final loader = find.byType(GlitchLoader);

    for (final (name, root) in [
      ('with the mascot', const HomeScreen()),
      ('with Play', const PlayStatusHead()),
    ]) {
      testWidgets('passes Reduce motion to the collecting dots $name', (
        tester,
      ) async {
        await pumpHome(
          tester,
          root: root,
          reduceMotion: true,
          overrides: [
            ...homeOverrides(
              vpn: FakeVpnService(),
              groups: [
                ProviderWithServers(
                  provider: manualProvider,
                  servers: [savedServer(1, 'A')],
                ),
              ],
            ),
            homeCollectingProvider.overrideWithValue(true),
          ],
        );

        expect(
          tester.widget<CollectingDots>(find.byType(CollectingDots)).still,
          isTrue,
        );
      });
    }

    for (final mode in [ShellMode.mobile, ShellMode.desktopSimple]) {
      testWidgets('rests the mascot dimmed with the line «Collecting '
          'information» on ${mode.name}, then reads the state without moving '
          'it', (tester) async {
        final initializing = Completer<void>();
        final vpn = FakeVpnService()..initializing = initializing;
        await pumpHome(
          tester,
          root: const HomeScreen(),
          overrides: homeOverrides(
            vpn: vpn,
            groups: [
              ProviderWithServers(
                provider: manualProvider,
                servers: [savedServer(1, 'A')],
              ),
            ],
          ),
          mode: mode,
        );

        expect(_status(tester).collecting, isTrue);
        expect(_status(tester).status, _labels.home.status.collecting);
        expect(_status(tester).location, isNull);
        expect(tester.widget<ConnectButton>(mascot).dimmed, isTrue);
        expect(tester.widget<ConnectButton>(mascot).onPressed, isNull);
        expect(loader, findsNothing);
        final resting = tester.getRect(mascot);

        initializing.complete();
        await pumpFrames(tester);

        expect(_status(tester).collecting, isFalse);
        expect(_status(tester).status, _labels.home.status.notConnected);
        expect(tester.widget<ConnectButton>(mascot).dimmed, isFalse);
        expect(tester.widget<ConnectButton>(mascot).onPressed, isNotNull);
        expect(tester.getRect(mascot), resting);
      });
    }

    testWidgets('ends on the first status of the core without waiting for '
        'initialize', (tester) async {
      final vpn = FakeVpnService()..initializing = Completer<void>();
      await _pumpHome(tester, servers: [savedServer(1, 'A')], vpn: vpn);
      expect(_status(tester).collecting, isTrue);

      vpn.emit(VpnStatus.connected);
      await pumpFrames(tester);

      expect(_status(tester).collecting, isFalse);
      expect(_status(tester).status, _labels.connectionInfo.state.connected);
    });

    testWidgets('draws no loader and no mascot on the phone while the saved '
        'servers are read', (tester) async {
      await pumpHome(
        tester,
        root: const HomeScreen(),
        overrides: homeOverrides(
          vpn: FakeVpnService(),
          groupsStream: const Stream.empty(),
        ),
      );

      expect(loader, findsNothing);
      expect(mascot, findsNothing);
    });

    testWidgets('cycles through all four steps of the collecting dots', (
      tester,
    ) async {
      Future<int> shownDots() async {
        final dots = tester.widget<Text>(
          find.descendant(
            of: find.byType(ConnectionStatus),
            matching: find.byWidgetPredicate(
              (widget) =>
                  widget is Text &&
                  widget.textSpan is TextSpan &&
                  (widget.textSpan! as TextSpan).children?.length == 3,
            ),
          ),
        );
        return (dots.textSpan! as TextSpan).children!
            .where((span) => span.style?.color != Colors.transparent)
            .length;
      }

      final vpn = FakeVpnService()..initializing = Completer<void>();
      await _pumpHome(tester, servers: [savedServer(1, 'A')], vpn: vpn);

      final seen = <int>{};
      for (var step = 0; step < 8; step++) {
        seen.add(await shownDots());
        await tester.pump(const Duration(milliseconds: 300));
      }
      expect(seen, {0, 1, 2, 3});
    });
  });

  group('what a live tunnel is named after', () {
    late List<SavedServer> servers;

    Future<FakeVpnService> connectedThroughA(WidgetTester tester) async {
      final vpn = FakeVpnService();
      final store = _liveStore(vpn: vpn);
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

      expect(_status(tester).location, 'A');
    });

    testWidgets('the selector shows Auto while the session changes to Auto', (
      tester,
    ) async {
      final vpn = await connectedThroughA(tester);
      final picked = liveServer('A');
      vpn.emitSelection(reportedPool(servers: [picked], selected: picked));
      await pumpFrames(tester);
      final gate = vpn.connectGate = Completer<void>();

      await _openOwnServers(tester);
      await tester.tap(find.text(_labels.serverSelection.auto.title));
      await pumpFrames(tester);
      final button = tester.widget<SelectionServerButton>(
        find.byType(SelectionServerButton),
      );
      gate.complete();
      await pumpFrames(tester);
      await tester.pump(switchQuiet);

      expect(button.balancer, isTrue);
      expect(button.server, isNull);
    });

    testWidgets('drops the flag and divider from an unsaved live name', (
      tester,
    ) async {
      final vpn = await connectedThroughA(tester);
      final picked = liveServer('🇳🇱 | Amsterdam', host: 'other.example.com');
      vpn.emitSelection(reportedPool(servers: [picked], selected: picked));
      await pumpFrames(tester);

      expect(_status(tester).location, 'Amsterdam');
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

      expect(_status(tester).location, 'B');
    });

    testWidgets('is the pool when the strategy picks per connection', (
      tester,
    ) async {
      final vpn = await connectedThroughA(tester);

      vpn.emitSelection(
        reportedPool(servers: [liveServer('A'), liveServer('B')]),
      );
      await pumpFrames(tester);

      expect(_status(tester).location, _labels.home.balancer);
    });

    testWidgets('is the node a tap moved the tunnel onto', (tester) async {
      final vpn = await connectedThroughA(tester);

      await _openOwnServers(tester);
      await _pickServer(tester, 'B');

      expect(vpn.disconnects, 0);
      expect(vpn.connected!.single.rawLink, servers.last.rawLink);
    });

    testWidgets('is the one a double tap picked, and it stays up', (
      tester,
    ) async {
      final vpn = await connectedThroughA(tester);
      final connectCentre = tester.getCenter(find.byType(ConnectButton));

      await _openOwnServers(tester);
      await tester.tap(find.text('B'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      await tester.tapAt(connectCentre);
      await pumpFrames(tester);

      // The second tap lands where the sheet uncovered Connect.
      expect(vpn.disconnects, 0);
      expect(vpn.connected!.single.rawLink, servers.last.rawLink);
    });
  });

  testWidgets(
    'picking the balancer names the button after it and drops the server',
    (tester) async {
      await _pumpHome(
        tester,
        servers: [savedServer(1, 'A'), savedServer(2, 'B')],
        size: _tallMobile,
      );

      await _openOwnServers(tester);
      await _pickServer(tester, 'A');
      expect(_selectButton(tester).title, 'A');

      await _openOwnServers(tester);
      await tester.tap(find.text(_labels.serverSelection.auto.title));
      await pumpFrames(tester);

      final button = _selectButton(tester);
      expect(button.autoPicked, isTrue);
      expect(button.title, _labels.serverSelection.auto.title);
    },
  );

  testWidgets(
    'picking Favourites\' Auto names the button after the pool, not a provider',
    (tester) async {
      await _pumpHome(
        tester,
        servers: [
          savedServer(1, 'A').copyWith(favourite: true),
          savedServer(2, 'B').copyWith(favourite: true),
          savedServer(3, 'C'),
        ],
        size: _tallMobile,
      );

      await _openProviders(tester);
      await tester.tap(find.text(_labels.serverSelection.favourites));
      await pumpFrames(tester);
      await tester.tap(find.byType(AutoChoiceRow));
      await pumpFrames(tester);

      final button = _selectButton(tester);
      expect(button.autoPicked, isTrue);
      expect(button.title, _labels.serverSelection.auto.title);
      expect(button.provider, _labels.serverSelection.favourites);
    },
  );

  testWidgets(
    'Update all separates a timeout from another provider’s bad entry',
    (tester) async {
      await pumpHome(
        tester,
        root: const SizedBox(key: ValueKey('target')),
        overrides: homeOverrides(vpn: FakeVpnService()),
      );
      toastRefusals(
        Navigator.of(tester.element(find.byKey(const ValueKey('target')))),
        const {
          1: RefreshRefusals(fetchFailed: true),
          2: RefreshRefusals(refused: [UnsupportedScheme('#', '')]),
        },
        container: ProviderScope.containerOf(
          tester.element(find.byKey(const ValueKey('target'))),
        ),
        subscriptions: {
          1: subscriptionWithProvider(providerId: 1, providerName: 'Alpha'),
          2: subscriptionWithProvider(providerId: 2, providerName: 'Beta'),
        },
      );
      await pumpFrames(tester);
      expect(
        find.text(
          [
            'Alpha',
            _labels.serverSelection.updateAllFailed(n: 1),
            'Beta',
            _labels.addConfig.rejected(count: 1),
          ].join('\n'),
        ),
        findsOneWidget,
      );
    },
  );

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
          ruleGroupsProvider.overrideWith((ref) => Stream.value(const [])),
          homeControllerProvider.overrideWith(_RefusingRefreshController.new),
        ],
        size: _tallMobile,
      );

      await _openProviders(tester);
      await tester.tap(find.byType(GlitchOptionsMenu).first);
      await pumpFrames(tester);
      await tester.tap(find.text(_labels.serverSelection.details));
      await pumpFrames(tester);
      await tester.tap(findIconButton(_labels.accessibility.update));
      await pumpFrames(tester);

      final expectedEntry = _labels.addConfig.rejectedEntry(
        entry: 'ssr://…',
        reason: _labels.configImport.unsupportedScheme(scheme: 'ssr'),
      );
      final expectedProfile = _labels.routingLink.refused.profile;
      final expectedCount = _labels.addConfig.rejected(count: 9);
      final spacedEntry = _labels.addConfig.rejectedEntry(
        entry: 'Berlin 2',
        reason: _labels.configImport.unsupportedScheme(scheme: 'ssr'),
      );
      final longEntry = _labels.addConfig.rejectedEntry(
        entry: 'a${'b' * (maximumDisplayedText - 2)}…',
        reason: _labels.configImport.unsupportedScheme(scheme: 'ssr'),
      );
      expect(
        find.text(
          [
            'Remote',
            expectedCount,
            expectedProfile,
            expectedEntry,
            spacedEntry,
            longEntry,
          ].join('\n'),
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
    int providerId, {
    FetchLeave? letThrough,
  }) async => Ok(
    RefreshRefusals(
      refused: [
        const UnsupportedScheme('<unrecognised input>', ''),
        const UnsupportedScheme('<empty>', ''),
        const UnsupportedScheme('<JSON config>', 'json'),
        const UnsupportedScheme('ssr://…', 'ssr'),
        const UnsupportedScheme('Berlin\n\u202e2', 'ssr'),
        UnsupportedScheme('a\u200b${'b' * maximumDisplayedText}', 'ssr'),
        const UnsupportedScheme('Berlin\n\u202e2', 'ssr'),
        const UnsupportedScheme('Berlin\n\u202e2', 'ssr'),
        const UnsupportedScheme('Berlin\n\u202e2', 'ssr'),
      ],
      routingRefused: const RoutingLinkProfileRefused(RoutingProfileEmpty()),
    ),
  );
}
