// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/result.dart';
import 'package:glitch/data/data_providers.dart';
import 'package:glitch/data/db/app_database.dart';
import 'package:glitch/data/db/tables.dart';
import 'package:glitch/data/live_session.dart';
import 'package:glitch/data/repositories/active_connection.dart';
import 'package:glitch/data/repositories/proxy_settings.dart';
import 'package:glitch/data/repositories/server_selection.dart';
import 'package:glitch/data/repositories/settings_repository.dart';
import 'package:glitch/data/vpn/routing_rules_service.dart'
    show RoutingPlatform;
import 'package:glitch/data/vpn/vpn_service.dart';
import 'package:glitch/features/home/application/home_notifier.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart' show VpnSessionKind;
import 'package:glitch_vpn_core/vpn_status_channel.dart';
import 'package:hand_disconnect/hand_disconnect.dart';

import '../../support/fake_vpn_service.dart';
import '../../support/provider_container.dart';

/// Holds the read a start makes of its settings, which stands for any slow
/// step of its preparation.
class _SlowPreparation extends SettingsRepository {
  _SlowPreparation(super.db);

  Completer<void>? gate;

  @override
  Future<AppPreferences> read() async {
    await gate?.future;
    return super.read();
  }
}

/// One isolate of the app's process: its own providers and its own plugin over
/// the store and the native core that all of them share.
class _Isolate {
  /// The core replays what runs once [replay] completes.
  _Isolate(AppDatabase db, {Completer<void>? replay})
    : settings = _SlowPreparation(db) {
    vpn.initializing = replay;
    container = makeContainer(
      db,
      overrides: [
        vpnServiceProvider.overrideWithValue(vpn),
        settingsRepositoryProvider.overrideWithValue(settings),
      ],
    );
    active = container.read(activeConnectionProvider);
    home = container.read(homeControllerProvider.notifier);
  }

  final vpn = FakeVpnService(platform: RoutingPlatform.android);
  final _SlowPreparation settings;
  late final ProviderContainer container;
  late final ActiveConnection active;
  late final HomeController home;

  bool get askedTheCore => vpn.elevationAllowed.isNotEmpty;
}

/// On Android the interface and a start with no interface, from the tile, the
/// boot or a restart, are two isolates over one store and one core.
void main() {
  final messenger =
      TestWidgetsFlutterBinding.ensureInitialized().defaultBinaryMessenger;

  late AppDatabase db;
  late int serverId;

  /// The process's own memory, which every isolate in it reads and writes.
  late bool disconnectedByHand;

  setUp(() async {
    disconnectedByHand = false;
    messenger.setMockMethodCallHandler(handDisconnectChannel, (call) async {
      if (call.method == 'read') return disconnectedByHand;
      disconnectedByHand = call.arguments as bool;
      return null;
    });
    addTearDown(
      () => messenger.setMockMethodCallHandler(handDisconnectChannel, null),
    );
    db = AppDatabase.inMemory();
    addTearDown(db.close);
    final seed = _Isolate(db);
    await seed.home.addConfigs('vless://uuid@a.example.com:443#A');
    serverId = (await db.select(db.servers).get()).single.id;
    seed.container.dispose();
  });

  Future<_Isolate> isolate() async {
    final opened = _Isolate(db);
    await opened.active.restored;
    return opened;
  }

  Future<ConnectedSession?> storedSession() =>
      SettingsRepository(db).readConnectedSession();

  group('a start that loses to another isolate\'s', () {
    late _Isolate winner;
    late _Isolate loser;
    late Completer<void> preparation;
    late Future<Result<void, ConnectFailure>> losing;

    setUp(() async {
      winner = await isolate();
      loser = await isolate();
      preparation = loser.settings.gate = Completer<void>();
      losing = loser.home.connectStoredSelection();
      await pumpEventQueue();
      // What VpnService makes of the plugin's BUSY.
      loser.vpn.failure = const TunnelSetupFailed();
    });

    Future<void> winnerConnects() async {
      expect(
        await winner.home.connectStoredSelection(),
        isA<Ok<void, ConnectFailure>>(),
      );
      await winner.active.recorded;
      expect((await storedSession())?.serverIds, [serverId]);
    }

    for (final reported in [VpnStatus.connecting, VpnStatus.connected]) {
      test('is given up before the core over a session that is '
          '${reported.name}, whose record stands', () async {
        await winnerConnects();
        loser.vpn.emit(reported);
        preparation.complete();

        expect(await losing, isA<Ok<void, ConnectFailure>>());
        await loser.active.recorded;

        expect(loser.askedTheCore, isFalse);
        expect((await storedSession())?.serverIds, [serverId]);
      });
    }

    test('leaves that record when its preparation fails', () async {
      final userGroup =
          await (db.select(db.ruleGroups)
            ..where((group) => group.providerId.isNull())).getSingle();
      await winnerConnects();
      loser.vpn.emit(VpnStatus.connected);
      await db
          .into(db.rules)
          .insert(
            RulesCompanion.insert(
              groupId: userGroup.id,
              kind: RuleKind.keyword,
              value: 'domain:x',
              outcome: RuleOutcome.route,
              sortIndex: const Value(0),
            ),
          );
      await (db.update(db.ruleGroups)..where(
        (group) => group.id.equals(userGroup.id),
      )).write(const RuleGroupsCompanion(enabled: Value(true)));
      preparation.complete();

      expect(
        await losing,
        isA<Err<void, ConnectFailure>>().having(
          (refused) => refused.failure,
          'failure',
          isA<RuleUnbuildable>(),
        ),
      );
      await loser.active.recorded;

      expect(loser.askedTheCore, isFalse);
      expect((await storedSession())?.serverIds, [serverId]);
    });
  });

  group('a session another isolate started', () {
    for (final (mode, kind, held) in [
      (ConnectionMode.vpn, VpnSessionKind.tunnel, HeldSession.tunnel),
      (ConnectionMode.proxy, VpnSessionKind.proxy, HeldSession.proxy),
    ]) {
      for (final reported in [VpnStatus.connecting, VpnStatus.connected]) {
        test('is known, with its server, to an interface opened while it was '
            'prepared: ${mode.name}, ${reported.name}', () async {
          final settings = SettingsRepository(db);
          await settings.setConnectionMode(mode);
          final tile = await isolate();
          await tile.home.connectStoredSelection();
          await tile.active.recorded;
          final session = await storedSession();
          await settings.setConnectedServerIds(null);

          final opened = await isolate();
          expect(opened.active.heldSession, HeldSession.unknown);
          await settings.setConnectedServerIds(
            session?.serverIds,
            selection: session?.selection,
            proxy: session?.proxy,
          );
          // Chosen meanwhile, for the next connect.
          await settings.setConnectionMode(
            mode == ConnectionMode.vpn
                ? ConnectionMode.proxy
                : ConnectionMode.vpn,
          );

          opened.vpn
            ..reportedSessionKind = kind
            ..emit(reported);
          await pumpEventQueue();

          expect(opened.active.heldSession, held);
          expect(opened.active.handedOver, [serverId]);
          expect(opened.active.selection, session?.selection);
          expect(
            opened.active.proxy?.port,
            mode == ConnectionMode.proxy ? defaultProxyPort : null,
          );
          expect(opened.container.read(handedOverServersProvider), [serverId]);
          expect((await storedSession())?.serverIds, [serverId]);
        });
      }
    }

    test('is known with its server and port when its record was stored before '
        'the core had replayed it', () async {
      final replay = Completer<void>();
      final opened = _Isolate(db, replay: replay);
      await pumpEventQueue();

      await SettingsRepository(db).setConnectedServerIds([
        serverId,
      ], proxy: const SessionProxy(mode: ConnectionMode.proxy, port: 10900));
      opened.vpn
        ..reportedSessionKind = VpnSessionKind.proxy
        ..emit(VpnStatus.connected);
      replay.complete();
      await opened.active.restored;

      expect(opened.active.heldSession, HeldSession.proxy);
      expect(opened.active.handedOver, [serverId]);
      expect(opened.active.proxy?.port, 10900);
    });

    for (final leftOver in [false, true]) {
      test(
        'is known when the core had nothing to replay between its record and '
        'its start${leftOver ? ', over the record of a killed one' : ''}',
        () async {
          final settings = SettingsRepository(db);
          final selection = SelectedServer(serverId);
          Future<void> record() =>
              settings.setConnectedServerIds([serverId], selection: selection);
          final replay = Completer<void>();
          await (leftOver ? settings.setConnectedServerIds([-1]) : record());
          final opened = _Isolate(db, replay: replay);
          await pumpEventQueue();
          if (leftOver) await record();
          replay.complete();
          await opened.active.restored;
          expect(opened.active.handedOver, isNull);
          await opened.active.recorded;
          expect(await storedSession(), isNull);

          opened.vpn
            ..reportedSessionKind = VpnSessionKind.tunnel
            ..emit(VpnStatus.connecting);
          opened.vpn.emit(VpnStatus.connected);
          await pumpEventQueue();

          expect(opened.active.handedOver, [serverId]);
          expect(opened.active.selection, selection);
          await opened.active.recorded;
          expect((await storedSession())?.serverIds, [serverId]);

          opened.vpn.emit(VpnStatus.disconnected);
          await pumpEventQueue();
          opened.vpn.emit(VpnStatus.connecting);
          await pumpEventQueue();
          expect(opened.active.handedOver, isNull);
        },
      );
    }

    test('has the login its isolate stored after the core began to '
        'connect', () async {
      final settings = SettingsRepository(db);
      await settings.setConnectionMode(ConnectionMode.proxy);
      final credentials = (await settings.read()).proxy.credentials!;
      final opened = await isolate();
      await settings.setConnectedServerIds([
        serverId,
      ], proxy: const SessionProxy(mode: ConnectionMode.proxy, port: 10900));
      opened.vpn
        ..reportedSessionKind = VpnSessionKind.proxy
        ..emit(VpnStatus.connecting);
      await pumpEventQueue();
      expect(opened.active.proxy?.port, 10900);
      expect(opened.active.proxy?.canCopyUrl, isFalse);

      await settings.setConnectedServerIds(
        [serverId],
        proxy: SessionProxy.withReportedLogin(
          mode: ConnectionMode.proxy,
          port: 10900,
          credentials: credentials,
        ),
      );
      opened.vpn.emit(VpnStatus.connected);
      await pumpEventQueue();

      expect(opened.active.handedOver, [serverId]);
      expect(opened.active.proxy?.canCopyUrl, isTrue);
      expect(opened.active.proxy?.credentials, credentials);
      expect(
        opened.container.read(runningProxyProvider)?.credentials,
        credentials,
      );
    });

    late _Isolate opened;
    late Completer<void> answer;

    Future<void> meetAProxy() async {
      opened = await isolate();
      answer = opened.vpn.sessionKindGate = Completer<void>();
      await SettingsRepository(db).setConnectedServerIds([7]);
      opened.vpn
        ..reportedSessionKind = VpnSessionKind.proxy
        ..emit(VpnStatus.connected);
      await pumpEventQueue();
      expect(opened.vpn.sessionKindReads, 1);
      expect(opened.active.heldSession, HeldSession.unknown);
    }

    test(
      'does not take the place of a start of the interface\'s own',
      () async {
        await meetAProxy();

        await opened.active.started([serverId]);
        answer.complete();
        await pumpEventQueue();

        expect(opened.active.heldSession, HeldSession.tunnel);
        expect(opened.active.handedOver, [serverId]);
        expect(opened.active.proxy, isNull);
      },
    );

    test('is not kept once it is disconnected', () async {
      await meetAProxy();

      await opened.home.disconnect();
      answer.complete();
      await pumpEventQueue();

      expect(opened.active.heldSession, HeldSession.unknown);
      expect(opened.active.handedOver, isNull);
      expect(opened.active.proxy, isNull);
      expect(await storedSession(), isNull);
    });
  });

  group('a system start that Disconnect cancelled', () {
    late _Isolate tile;

    setUp(() async {
      tile = await isolate();
      // What VpnService makes of the plugin's SYSTEM_START_CANCELLED.
      tile.vpn.failure = const StartCancelled();
    });

    Future<void> expectNothingStarted(
      Future<Result<void, ConnectFailure>> starting,
    ) async {
      expect(await starting, isA<Ok<void, ConnectFailure>>());
      await tile.active.recorded;
      expect(tile.vpn.startStandsReads, 1);
      expect(tile.askedTheCore, isFalse);
      expect(tile.active.handedOver, isNull);
    }

    test('while it prepared leaves the disconnect remembered', () async {
      final interface = await isolate();
      final preparation = tile.settings.gate = Completer<void>();
      final starting = tile.home.connectStoredSelection();
      await pumpEventQueue();

      await interface.home.disconnect();
      tile.vpn.startStands = false;
      expect(disconnectedByHand, isTrue);
      preparation.complete();

      await expectNothingStarted(starting);
      expect(tile.active.isLive, isFalse);
      expect(disconnectedByHand, isTrue);
      expect(await storedSession(), isNull);
    });

    test('before it reached Home leaves the disconnect remembered', () async {
      final interface = await isolate();
      await interface.home.disconnect();
      tile.vpn.startStands = false;

      await expectNothingStarted(tile.home.connectStoredSelection());
      expect(disconnectedByHand, isTrue);
      expect(await storedSession(), isNull);
    });

    test('leaves the record of the session connected after it', () async {
      final interface = await isolate();
      final preparation = tile.settings.gate = Completer<void>();
      final starting = tile.home.connectStoredSelection();
      await pumpEventQueue();
      await interface.home.disconnect();
      tile.vpn.startStands = false;

      expect(await interface.home.connect(), isA<Ok<void, ConnectFailure>>());
      await interface.active.recorded;
      preparation.complete();

      await expectNothingStarted(starting);
      expect(disconnectedByHand, isFalse);
      expect((await storedSession())?.serverIds, [serverId]);
    });

    test('by its own isolate while the plugin was asked leaves the disconnect '
        'remembered', () async {
      final answer = tile.vpn.startStandsGate = Completer<void>();
      final starting = tile.home.connectStoredSelection();
      await pumpEventQueue();
      expect(tile.vpn.startStandsReads, 1);

      await tile.home.disconnect();
      answer.complete();

      await expectNothingStarted(starting);
      expect(disconnectedByHand, isTrue);
    });
  });
}
