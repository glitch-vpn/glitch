// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:drift/drift.dart' show Value;
import 'package:fake_async/fake_async.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/app/app_container.dart';
import 'package:glitch/core/result.dart';
import 'package:glitch/data/connect_cause.dart';
import 'package:glitch/data/data_providers.dart';
import 'package:glitch/data/db/app_database.dart';
import 'package:glitch/data/db/tables.dart' show ConnectionMode, ProviderKind;
import 'package:glitch/data/live_session.dart';
import 'package:glitch/data/repositories/server_selection.dart';
import 'package:glitch/data/repositories/settings_repository.dart';
import 'package:glitch/data/vpn/service_resume.dart';
import 'package:glitch/data/vpn/session_records.dart' show EngineRefusalKind;
import 'package:glitch/data/vpn/vpn_service.dart';
import 'package:glitch/data/vpn/windows_service_presence.dart';
import 'package:glitch/features/home/application/home_notifier.dart';
import 'package:glitch/features/home/application/link_lost.dart';
import 'package:glitch_vpn_core/vpn_status_channel.dart';

import '../../support/fake_vpn_service.dart';
import '../../support/fixtures.dart';

class _Presence implements WindowsServicePresenceSource {
  var running = false;
  var fails = false;
  var silent = false;
  var asked = 0;

  @override
  Future<WindowsServicePresence> read() async {
    asked++;
    if (silent) return Completer<WindowsServicePresence>().future;
    if (fails) throw StateError('no answer');
    return running
        ? WindowsServicePresence.running
        : WindowsServicePresence.stopped;
  }

  @override
  Future<bool> ensureRunning() async => false;

  @override
  Future<bool> enableDisabled() async => false;

  @override
  Future<bool?> blockHolds() async => false;
}

class _SelectionRead extends SettingsRepository {
  _SelectionRead(super.db);

  Completer<void>? gate;

  @override
  Future<ServerSelection?> readSelection() async {
    await gate?.future;
    return super.readSelection();
  }
}

/// The app with the first of two servers connected through the service.
class _Session {
  _Session(this.async, AppDatabase db) : settings = _SelectionRead(db) {
    container = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        settingsRepositoryProvider.overrideWith((_) => settings),
        appVersionProvider.overrideWithValue('0.0.0-test'),
        vpnServiceProvider.overrideWithValue(vpn),
        windowsServicePresenceProvider.overrideWithValue(presence),
        unattendedConnectProvider.overrideWith(
          (ref) => () async {
            if (attemptThrows) throw StateError('nothing to connect with');
            if (attemptFailure case final failure?) return Err(failure);
            if (attemptGate case final gate?) {
              await gate.future;
              return const Ok(null);
            }
            return connectHomeUnattended(ref)();
          },
        ),
      ],
    );
    container.listen(connectionPhaseProvider, (_, _) {});
    container.listen(linkLostProvider, (_, _) {});
    container.listen(standingConnectFailureProvider, (previous, failure) {
      if (previous == null && failure != null) told.add(failure);
    });
    unawaited(home.selectServer(1));
    pass();
    unawaited(home.connect());
    pass();
    expect(phase, ConnectionPhase.connected);
    vpn.elevationAllowed.clear();
  }

  final FakeAsync async;
  final _SelectionRead settings;
  final vpn = FakeVpnService()..reportsSteps = true;
  final presence = _Presence();

  /// Each reason as it comes to stand, which the tray says with the window away.
  final told = <ConnectFailure>[];
  var attemptThrows = false;
  ConnectFailure? attemptFailure;

  /// Holds an attempt in its preparation, which a cancel ends with nothing
  /// started.
  Completer<void>? attemptGate;
  late final ProviderContainer container;

  HomeController get home => container.read(homeControllerProvider.notifier);
  ConnectionPhase get phase => container.read(connectionPhaseProvider);
  bool get linkLost => container.read(linkLostProvider);
  ConnectFailure? get standing =>
      container.read(standingConnectFailureProvider);
  ServiceResumeState get resume => container.read(serviceResumeProvider);

  /// The connects asked of the core since the session came up, each with
  /// whether it was let raise the administrator prompt.
  List<bool> get connects => vpn.elevationAllowed;
  List<String>? get connectedNames =>
      vpn.connected?.map((server) => server.name).toList();

  void pass([Duration time = const Duration(milliseconds: 20)]) =>
      async.elapse(time);

  void lose() {
    vpn.emit(VpnStatus.error, reason: 'service stopped');
    pass();
  }

  /// What Retry on the store's failure card rebuilds: the repositories, and
  /// the home with them.
  void openStoreAgain() {
    container.invalidate(configRepositoryProvider);
    container.invalidate(settingsRepositoryProvider);
    expect(container.read(homeControllerProvider).selection, isNull);
    pass();
  }

  /// Loses the session, brings the service back and stops with the attempt
  /// inside the core.
  Completer<void> loseAndHoldTheAttempt() {
    final gate = vpn.connectGate = Completer<void>();
    lose();
    presence.running = true;
    pass(const Duration(seconds: 1));
    expect(connects, [false]);
    return gate;
  }
}

void main() {
  late AppDatabase db;
  late int providerId;

  setUp(() async {
    db = AppDatabase.inMemory();
    final seeding = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        appVersionProvider.overrideWithValue('0.0.0-test'),
        vpnServiceProvider.overrideWithValue(FakeVpnService()),
      ],
    );
    await seeding
        .read(configRepositoryProvider)
        .addConfigs(
          'vless://uuid@a.example.com:443#A\nvless://uuid@b.example.com:443#B',
        );
    seeding.dispose();
    providerId = (await db.select(db.servers).get()).first.providerId;
  });

  tearDown(() async {
    debugDefaultTargetPlatformOverride = null;
    await db.close();
  });

  void sessionTest(
    String description,
    void Function(_Session session) body, {
    TargetPlatform platform = TargetPlatform.windows,
  }) => test(description, () {
    debugDefaultTargetPlatformOverride = platform;
    fakeAsync((async) {
      final session = _Session(async, db);
      // The store closes only once nothing of the session reads it.
      try {
        body(session);
      } finally {
        session.container.dispose();
        async.flushTimers();
      }
    });
  });

  final tunnelLost = isA<EngineRefused>().having(
    (refusal) => refusal.kind,
    'kind',
    EngineRefusalKind.tunnelLost,
  );

  /// Every order a lost tunnel meets the rest in, with the server that is up in
  /// the end, or why none is: null for a person who disconnected.
  group('a lost tunnel:', () {
    void lose(_Session session, [Duration after = Duration.zero]) {
      session.vpn.loseTunnel();
      session.pass(after + const Duration(milliseconds: 20));
    }

    void disconnect(_Session session) {
      unawaited(session.home.disconnect());
      session.pass();
    }

    /// Loses the tunnel with [start] in the core, which then answers [answer].
    void loseUnder(
      _Session session,
      void Function() start,
      ConnectFailure answer, {
      void Function()? meanwhile,
    }) {
      session.vpn.swapFailure = answer;
      final gate = session.vpn.refusalGate = Completer<void>();
      start();
      session.pass();
      expect(session.connects, hasLength(1));
      lose(session);
      meanwhile?.call();
      gate.complete();
    }

    void reconnect(_Session session) => unawaited(session.home.reconnect());
    void pick(_Session session) => unawaited(session.home.selectServer(2));

    final orders = <
      (String, void Function(_Session), {String? up, Object? told})
    >[
      ('once', lose, up: 'A', told: null),
      (
        'twice within a minute',
        (session) {
          lose(session, const Duration(seconds: 59));
          lose(session);
        },
        up: null,
        told: tunnelLost,
      ),
      (
        'again after a minute',
        (session) {
          lose(session, const Duration(seconds: 61));
          lose(session);
        },
        up: 'A',
        told: null,
      ),
      (
        'heard twice at once',
        (session) {
          session.vpn
            ..loseTunnel()
            ..loseTunnel();
        },
        up: 'A',
        told: null,
      ),
      (
        'its reason heard after a Connect',
        (session) {
          session.vpn.emit(VpnStatus.error, reason: lostTunnelReason);
          unawaited(session.home.connect());
          session.pass();
          session.vpn.tellTunnelLost();
        },
        up: 'A',
        told: null,
      ),
      (
        'again as the attempt comes up',
        (session) {
          final gate = session.vpn.connectGate = Completer<void>();
          lose(session);
          session.vpn
            ..reportsSteps = false
            ..emit(VpnStatus.connected)
            ..loseTunnel();
          gate.complete();
        },
        up: null,
        told: tunnelLost,
      ),
      for (final (answered, answer) in [
        ('refused', const ReplaceRefused()),
        ('left with no session', const SwitchSessionEnded()),
      ]) ...[
        (
          'under a reconnect $answered',
          (session) => loseUnder(session, () => reconnect(session), answer),
          up: 'A',
          told: null,
        ),
        (
          'under a pick $answered',
          (session) => loseUnder(session, () => pick(session), answer),
          up: 'B',
          told: null,
        ),
        (
          'under a reconnect of the app $answered',
          (session) => loseUnder(
            session,
            () => unawaited(session.home.reconnectForChange()),
            answer,
          ),
          up: 'A',
          told: null,
        ),
      ],
      (
        'under a pick that fails by itself',
        (session) =>
            loseUnder(session, () => pick(session), const TunnelSetupFailed()),
        up: null,
        told: isA<TunnelSetupFailed>(),
      ),
      (
        'under a reconnect, a pick meanwhile',
        (session) => loseUnder(
          session,
          () => reconnect(session),
          const ReplaceRefused(),
          meanwhile: () => pick(session),
        ),
        up: 'B',
        told: null,
      ),
      (
        'a pick while the attempt prepares',
        (session) {
          final gate = session.vpn.startStandsGate = Completer<void>();
          lose(session);
          pick(session);
          session.pass();
          gate.complete();
        },
        up: 'B',
        told: null,
      ),
      (
        'a pick while the core holds the attempt',
        (session) {
          final gate = session.vpn.connectGate = Completer<void>();
          lose(session);
          pick(session);
          session.pass();
          gate.complete();
        },
        up: 'B',
        told: null,
      ),
      (
        'a pick meanwhile that fails by itself',
        (session) {
          final gate = session.vpn.startStandsGate = Completer<void>();
          lose(session);
          pick(session);
          session.pass();
          session.vpn.failure = const TunnelSetupFailed();
          gate.complete();
        },
        up: null,
        told: isA<TunnelSetupFailed>(),
      ),
      (
        'under a change to a proxy that the Kill switch blocks',
        (session) {
          unawaited(session.settings.setConnectionMode(ConnectionMode.proxy));
          session.pass();
          session.vpn.refusalBeforeHandover = const KillSwitchBlocksProxy();
          final gate =
              session.vpn.refusalBeforeHandoverGate = Completer<void>();
          reconnect(session);
          session.pass();
          lose(session);
          gate.complete();
        },
        up: null,
        told: isA<KillSwitchBlocksProxy>(),
      ),
      (
        'with a proxy mode stored',
        (session) {
          unawaited(session.settings.setConnectionMode(ConnectionMode.proxy));
          session.pass();
          lose(session);
        },
        up: null,
        told: tunnelLost,
      ),
      (
        'with nothing left to connect',
        (session) {
          session.attemptFailure = const NothingSelected();
          lose(session);
        },
        up: null,
        told: tunnelLost,
      ),
      (
        'the attempt fails',
        (session) {
          session.vpn.failure = const TunnelSetupFailed();
          lose(session);
        },
        up: null,
        told: isA<TunnelSetupFailed>(),
      ),
      (
        'the attempt throws',
        (session) {
          session.attemptThrows = true;
          lose(session);
        },
        up: null,
        told: isA<TunnelSetupFailed>(),
      ),
      (
        'the attempt needs an administrator',
        (session) {
          session.vpn.failure = const ServiceNotRunning();
          session.vpn.reportsSteps = false;
          lose(session);
        },
        up: null,
        told: isA<ServiceNotRunning>(),
      ),
      (
        'the service goes too',
        (session) {
          session.vpn.connectGate = Completer<void>();
          lose(session);
          session.vpn
            ..reportsSteps = false
            ..failure = const ServiceNotRunning()
            ..emit(VpnStatus.error, reason: 'service stopped')
            ..connectGate!.complete();
          session.pass();
          session.vpn
            ..reportsSteps = true
            ..failure = null;
          session.presence.running = true;
        },
        up: 'A',
        told: null,
      ),
      (
        'as Disconnect is under way',
        (session) {
          final gate = session.vpn.stopGate = Completer<void>();
          disconnect(session);
          lose(session);
          gate.complete();
        },
        up: null,
        told: null,
      ),
      (
        'just after a Disconnect',
        (session) {
          disconnect(session);
          lose(session);
        },
        up: null,
        told: null,
      ),
      (
        'Disconnect before its reason',
        (session) {
          session.vpn.emit(VpnStatus.error, reason: lostTunnelReason);
          disconnect(session);
          session.vpn.tellTunnelLost();
        },
        up: null,
        told: null,
      ),
      (
        'Disconnect while the attempt prepares',
        (session) {
          final gate = session.vpn.startStandsGate = Completer<void>();
          lose(session);
          disconnect(session);
          gate.complete();
        },
        up: null,
        told: null,
      ),
      (
        'Disconnect while the core holds the attempt',
        (session) {
          final gate = session.vpn.connectGate = Completer<void>();
          lose(session);
          disconnect(session);
          gate.complete();
        },
        up: null,
        told: null,
      ),
      (
        'under a reconnect, Disconnect meanwhile',
        (session) => loseUnder(
          session,
          () => reconnect(session),
          const ReplaceRefused(),
          meanwhile: () => disconnect(session),
        ),
        up: null,
        told: null,
      ),
      (
        'after Disconnect ended an attempt that never answers',
        (session) {
          session.attemptGate = Completer<void>();
          lose(session, const Duration(minutes: 2));
          expect(session.linkLost, isFalse, reason: 'not Reconnecting');
          disconnect(session);
          expect(session.phase, ConnectionPhase.disconnected);
          session.attemptGate = null;
          unawaited(session.home.connect());
          session.pass();
          lose(session);
        },
        up: 'A',
        told: null,
      ),
      (
        'the attempt answers with nothing after a minute',
        (session) {
          session.vpn.startStands = false;
          final gate = session.vpn.startStandsGate = Completer<void>();
          lose(session, const Duration(minutes: 1));
          expect(session.linkLost, isFalse, reason: 'not Reconnecting');
          expect(session.phase, ConnectionPhase.connecting);
          expect(session.told, isEmpty);
          gate.complete();
          session.pass();
          session.vpn.startStands = true;
        },
        up: null,
        told: tunnelLost,
      ),
      (
        'under a start that never ends, then Disconnect',
        (session) {
          session.vpn
            ..swapFailure = const ReplaceRefused()
            ..refusalGate = Completer<void>();
          reconnect(session);
          session.pass();
          lose(session, const Duration(minutes: 2));
          expect(session.linkLost, isFalse, reason: 'not Reconnecting');
          expect(session.told, isEmpty);
          disconnect(session);
        },
        up: null,
        told: null,
      ),
    ];

    for (final (order, happen, :up, :told) in orders) {
      sessionTest(order, (session) {
        happen(session);
        session.pass(const Duration(seconds: 50));

        final off = up == null && told == null;
        expect(
          session.phase,
          up != null
              ? ConnectionPhase.connected
              : off
              ? ConnectionPhase.disconnected
              : ConnectionPhase.error,
        );
        if (up != null) expect(session.connectedNames, [up]);
        expect(session.standing, told);
        expect(session.told, [if (told != null) told]);
        expect(session.resume, ServiceResumeState.none);
        expect(session.linkLost, isFalse);

        if (told == null) return;
        unawaited(session.settings.setConnectionMode(ConnectionMode.vpn));
        session.pass();
        session
          ..attemptFailure = null
          ..attemptThrows = false;
        session.vpn
          ..failure = null
          ..refusalBeforeHandover = null
          ..reportsSteps = true;
        unawaited(session.home.connect());
        session.pass();
        expect(session.phase, ConnectionPhase.connected, reason: 'one press');
      });
    }

    sessionTest('as the app quits', (session) {
      unawaited(session.vpn.stopForQuit(Future.value(const Ok(null))));
      session.pass();
      lose(session, const Duration(minutes: 1));

      expect(session.connects, isEmpty);
      expect(session.told, isEmpty);
    });

    sessionTest('of another copy of the app is left to that copy', (session) {
      unawaited(session.home.takenByAnotherVpn());
      session.pass();
      session.vpn.emit(VpnStatus.connected);
      session.pass();
      lose(session, const Duration(minutes: 1));

      expect(session.connects, isEmpty);
      expect(session.standing, tunnelLost);
    });
  });

  sessionTest('a session lost with its service reads Reconnecting at once', (
    session,
  ) {
    session.lose();

    expect(session.phase, ConnectionPhase.connecting);
    expect(session.linkLost, isTrue);
    expect(session.told, isEmpty);
    expect(session.connects, isEmpty);
  });

  sessionTest('a tunnel taken away is brought back at once, untold', (session) {
    session.vpn.connectGate = Completer<void>();
    session.vpn.loseTunnel();
    session.pass();

    expect(session.connects, [false]);
    expect(session.phase, ConnectionPhase.connecting);
    expect(session.linkLost, isTrue);
    expect(session.standing, isNull);

    session.vpn.connectGate!.complete();
    session.pass();

    expect(session.phase, ConnectionPhase.connected);
    expect(session.connectedNames, ['A']);
    expect(session.resume, ServiceResumeState.none);
    expect(session.standing, isNull);
  });

  final losses = <String, void Function(_Session)>{
    'tunnel': (session) => session.vpn.loseTunnel(),
    'service': (session) {
      session.presence.running = true;
      session.vpn.emit(VpnStatus.error, reason: 'service stopped');
    },
  };
  for (final MapEntry(key: lost, value: lose) in losses.entries) {
    sessionTest('a $lost lost while Disconnect is under way stays down', (
      session,
    ) {
      final gate = session.vpn.stopGate = Completer<void>();
      unawaited(session.home.disconnect());
      session.pass();
      lose(session);
      session.pass();
      gate.complete();
      session.pass(const Duration(minutes: 1));

      expect(session.connects, isEmpty);
      expect(session.vpn.disconnects, 1);
      expect(session.resume, ServiceResumeState.none);
    });

    sessionTest('a $lost lost just after a Disconnect stays down', (session) {
      unawaited(session.home.disconnect());
      session.pass();
      expect(session.phase, ConnectionPhase.disconnected);
      lose(session);
      session.pass(const Duration(minutes: 1));

      expect(session.connects, isEmpty);
      expect(session.resume, ServiceResumeState.none);
    });

    sessionTest('a $lost lost while the app ends the session stays down', (
      session,
    ) {
      final gate = session.vpn.stopGate = Completer<void>();
      unawaited(session.home.takenByAnotherVpn());
      session.pass();
      lose(session);
      session.pass();
      gate.complete();
      session.pass(const Duration(minutes: 1));

      expect(session.connects, isEmpty);
    });

    sessionTest('a $lost that another copy of the app was using is left to '
        'that copy', (session) {
      unawaited(session.home.takenByAnotherVpn());
      session.pass();
      session.vpn.emit(VpnStatus.connected);
      session.pass();
      lose(session);
      session.pass(const Duration(minutes: 1));

      expect(session.connects, isEmpty);
    });
  }

  sessionTest('a tunnel of a session read back from its record is brought '
      'back', (session) {
    session.openStoreAgain();
    session.vpn.loseTunnel();
    session.pass();

    expect(session.connects, [false]);
    expect(session.phase, ConnectionPhase.connected);
  });

  sessionTest('the service coming back does not start a proxy', (session) {
    unawaited(
      session.container
          .read(settingsRepositoryProvider)
          .setConnectionMode(ConnectionMode.proxy),
    );
    session.pass();
    session.lose();
    session.presence.running = true;
    session.pass(const Duration(seconds: 2));

    expect(session.connects, isEmpty);
    expect(session.resume, ServiceResumeState.none);
  });

  sessionTest('a mode change while resume restores the pick starts nothing', (
    session,
  ) {
    final read = session.settings.gate = Completer<void>();
    session.container.invalidate(homeControllerProvider);
    expect(session.container.read(homeControllerProvider).selection, isNull);
    session.lose();
    session.presence.running = true;
    session.pass(const Duration(seconds: 1));
    expect(
      session.container.read(sessionStartProvider.notifier).pending,
      isTrue,
    );
    expect(session.connects, isEmpty);

    unawaited(session.settings.setConnectionMode(ConnectionMode.proxy));
    session.pass();
    read.complete();
    session.pass();

    expect(session.connects, isEmpty);
    expect(session.resume, ServiceResumeState.none);
    expect(session.told, isEmpty);
  });

  sessionTest(
    'the service back connects the same server once, with no prompt',
    (session) {
      session.lose();
      session.pass(const Duration(seconds: 7));
      expect(session.connects, isEmpty);

      session.presence.running = true;
      session.pass(const Duration(seconds: 1));

      expect(session.connects, [false]);
      expect(session.connectedNames, ['A']);
      expect(session.phase, ConnectionPhase.connected);
      expect(session.linkLost, isFalse);
      session.pass(const Duration(minutes: 2));
      expect(session.connects, hasLength(1));
      expect(session.told, isEmpty);

      session.lose();
      session.pass(const Duration(seconds: 1));
      expect(session.connects, [false, false]);
    },
  );

  sessionTest('a slow attempt is the only one', (session) {
    final gate = session.loseAndHoldTheAttempt();
    session.pass(const Duration(seconds: 20));
    expect(session.connects, hasLength(1));
    expect(session.phase, ConnectionPhase.connecting);

    gate.complete();
    session.pass();
    expect(session.phase, ConnectionPhase.connected);
  });

  for (final (how, failure) in [
    ('before the start returned', const ServiceNotRunning()),
    ('as the start returned', null),
  ]) {
    sessionTest('a service gone again $how is waited for again', (session) {
      final gate = session.loseAndHoldTheAttempt();
      session.vpn.reportsSteps = false;
      session.presence.running = false;
      session.vpn.failure = failure;
      session.lose();
      gate.complete();
      session.pass(const Duration(seconds: 5));
      expect(session.phase, ConnectionPhase.connecting);
      expect(session.told, isEmpty);
      expect(session.connects, hasLength(1));

      session.vpn
        ..failure = null
        ..reportsSteps = true;
      session.presence.running = true;
      session.pass(const Duration(seconds: 1));
      expect(session.connects, [false, false]);
      expect(session.phase, ConnectionPhase.connected);
    });
  }

  sessionTest('a joined subscription keeps the resume after a failed attempt', (
    session,
  ) {
    final gate = session.loseAndHoldTheAttempt();
    session.vpn.reportsSteps = false;
    session.presence.running = false;
    session.vpn.failure = const ServiceNotRunning();
    session.lose();
    gate.complete();
    session.pass();
    final twins = <int>[];
    Future<void> join() async {
      final first = (await db.select(db.servers).get()).first;
      for (final name in ['Original', 'Copy']) {
        final id = await db
            .into(db.providers)
            .insert(
              ProvidersCompanion.insert(
                name: name,
                kind: ProviderKind.subscription,
              ),
            );
        await db
            .into(db.subscriptions)
            .insert(
              SubscriptionsCompanion.insert(
                providerId: Value(id),
                url: 'https://panel.example/key',
              ),
            );
        twins.add(
          await db
              .into(db.servers)
              .insert(
                first
                    .toCompanion(false)
                    .copyWith(id: const Value.absent(), providerId: Value(id)),
              ),
        );
      }
      await session.home.selectServer(twins.last);
      await session.container.read(configRepositoryProvider).joinSameAddress();
    }

    unawaited(join());
    session.pass();
    expect(
      session.container.read(homeControllerProvider).selection,
      SelectedServer(twins.first),
    );
    session.vpn
      ..failure = null
      ..reportsSteps = true;
    session.presence.running = true;
    session.pass(const Duration(seconds: 1));
    expect(session.connects, [false, false]);
    expect(session.connectedNames, ['A']);
  });

  sessionTest('a question that is never answered does not hold the wait', (
    session,
  ) {
    session.presence.silent = true;
    session.lose();
    session.pass(const Duration(seconds: 44));
    expect(session.told, isEmpty);
    session.pass(const Duration(seconds: 4));
    expect(session.told, [isA<ServiceNotRunning>()]);
    expect(session.phase, ConnectionPhase.error);

    session.presence
      ..silent = false
      ..running = true;
    session.pass(const Duration(seconds: 7));
    expect(session.phase, ConnectionPhase.connected);
  });

  sessionTest('a disconnected attempt that has not returned holds up neither '
      'the next connect nor the next wait', (session) {
    final stalled = session.attemptGate = Completer<void>();
    session.lose();
    session.presence.running = true;
    session.pass(const Duration(seconds: 1));
    unawaited(session.home.disconnect());
    session.pass();
    expect(session.phase, ConnectionPhase.disconnected);

    session.attemptGate = null;
    unawaited(session.home.connect());
    session.pass();
    expect(session.connects, [true]);
    expect(session.phase, ConnectionPhase.connected);

    session.lose();
    expect(session.linkLost, isTrue);
    stalled.complete();
    session.pass(const Duration(seconds: 1));
    expect(session.connects, [true, false]);
    expect(session.phase, ConnectionPhase.connected);
    expect(session.resume, ServiceResumeState.none);
  });

  for (final fails in [false, true]) {
    sessionTest('a service ${fails ? 'nothing is known of' : 'away'} for 45 '
        'seconds is told once, and connects when it returns', (session) {
      session.presence.fails = fails;
      session.lose();
      session.pass(const Duration(seconds: 44));
      expect(session.told, isEmpty);
      expect(session.phase, ConnectionPhase.connecting);

      session.pass(const Duration(seconds: 2));
      expect(session.told, [isA<ServiceNotRunning>()]);
      expect(session.phase, ConnectionPhase.error);
      expect(session.linkLost, isFalse);

      final asked = session.presence.asked;
      session.pass(const Duration(minutes: 1));
      expect(session.presence.asked - asked, 12);
      expect(session.told, hasLength(1));

      session.presence
        ..fails = false
        ..running = true;
      session.pass(const Duration(seconds: 5));
      expect(session.connects, [false]);
      expect(session.phase, ConnectionPhase.connected);
      expect(session.told, hasLength(1));
    });
  }

  for (final (ended, end) in [
    ('Disconnect', (HomeController home) => home.disconnect()),
    ('another VPN', (HomeController home) => home.takenByAnotherVpn()),
  ]) {
    sessionTest('$ended while it waits leaves it disconnected', (session) {
      session.lose();
      unawaited(end(session.home));
      // Before the core has reported the stop.
      expect(session.resume, ServiceResumeState.none);
      session.pass();
      expect(session.phase, ConnectionPhase.disconnected);

      session.presence.running = true;
      session.pass(const Duration(minutes: 2));
      expect(session.connects, isEmpty);
      expect(session.told, isEmpty);
    });

    sessionTest('$ended while the attempt prepares starts nothing', (session) {
      final gate = session.vpn.linkCheckGate = Completer<void>();
      session.lose();
      unawaited(session.home.selectAllProviders());
      session.presence.running = true;
      session.pass(const Duration(seconds: 1));
      expect(session.vpn.checkedLinkBatches, isNotEmpty);

      unawaited(end(session.home));
      session.pass();
      gate.complete();
      session.pass(const Duration(minutes: 2));

      expect(session.connects, isEmpty);
      expect(session.phase, ConnectionPhase.disconnected);
      expect(session.told, isEmpty);
    });
  }

  sessionTest('a Disconnect in an attempt that loses the service again holds', (
    session,
  ) {
    final gate = session.loseAndHoldTheAttempt();
    session.vpn
      ..reportsSteps = false
      ..failure = const ServiceNotRunning()
      ..stopGate = Completer<void>();
    unawaited(session.home.disconnect());
    session.lose();
    gate.complete();
    session.pass(const Duration(minutes: 1));

    expect(session.resume, ServiceResumeState.none);
    expect(session.connects, hasLength(1));
    expect(session.told, isEmpty);
  });

  for (final (pressed, press) in [
    ('Connect', (HomeController home) => home.connect()),
    ('a reconnect', (HomeController home) => home.reconnect()),
  ]) {
    sessionTest('$pressed takes the place of the resume', (session) {
      session.lose();
      final gate = session.vpn.connectGate = Completer<void>();
      unawaited(press(session.home));
      session.pass();
      expect(session.connects, [true]);
      expect(session.phase, ConnectionPhase.connecting);
      expect(session.linkLost, isFalse);
      gate.complete();

      session.presence.running = true;
      session.pass(const Duration(minutes: 2));
      expect(session.connects, [true]);
      expect(session.phase, ConnectionPhase.connected);
    });

    sessionTest('$pressed takes over from an attempt that still prepares', (
      session,
    ) {
      final gate = session.vpn.linkCheckGate = Completer<void>();
      session.lose();
      unawaited(session.home.selectAllProviders());
      session.presence.running = true;
      session.pass(const Duration(seconds: 1));
      expect(session.vpn.checkedLinkBatches, isNotEmpty);

      unawaited(press(session.home));
      session.pass();
      gate.complete();
      session.pass();

      expect(session.connects, [true]);
      expect(session.phase, ConnectionPhase.connected);
    });
  }

  sessionTest('Connect waits for the attempt under way and keeps its session', (
    session,
  ) {
    // The core has not said connecting yet.
    session.vpn.reportsSteps = false;
    final gate = session.loseAndHoldTheAttempt();
    Result<void, ConnectFailure>? answer;
    unawaited(session.home.connect().then((result) => answer = result));
    session.pass(const Duration(seconds: 3));
    expect(session.connects, hasLength(1));

    session.vpn.emit(VpnStatus.connected);
    gate.complete();
    session.pass();
    expect(answer, isA<Ok<void, ConnectFailure>>());
    expect(session.connects, hasLength(1));
    expect(session.phase, ConnectionPhase.connected);
  });

  sessionTest(
    'the session Connect kept is guarded until it drops, then freed',
    (session) {
      session.vpn.reportsSteps = false;
      final gate = session.loseAndHoldTheAttempt();
      unawaited(session.home.connect());
      session.pass(const Duration(seconds: 3));

      session.vpn.emit(VpnStatus.connected);
      gate.complete();
      session.pass();
      final active = session.container.read(activeConnectionProvider);
      expect(active.handedOver, isNotNull);

      session.vpn.emit(VpnStatus.disconnected);
      session.pass();
      expect(active.handedOver, isNull);
    },
  );

  sessionTest('a server picked while it waits is the one connected', (session) {
    session.lose();
    unawaited(session.home.selectServer(2));
    session.pass();
    expect(session.phase, ConnectionPhase.connecting);

    session.presence.running = true;
    session.pass(const Duration(seconds: 1));
    expect(session.connects, [false]);
    expect(session.connectedNames, ['B']);
  });

  group('the server of the lost session gone meanwhile connects nothing', () {
    void expectEnded(_Session session) {
      session.presence.running = true;
      session.pass(const Duration(minutes: 1));
      expect(session.connects, isEmpty);
      expect(session.phase, ConnectionPhase.disconnected);
      expect(session.told, isEmpty);
    }

    sessionTest('deleted', (session) {
      session.lose();
      unawaited(session.home.deleteServer(1));
      session.pass();
      expect(
        session.container.read(homeControllerProvider).selection,
        isA<SelectedAllProviders>(),
      );
      expectEnded(session);
    });

    sessionTest('deleted with no other left', (session) {
      session.lose();
      unawaited(
        session.home.deleteServer(2).then((_) => session.home.deleteServer(1)),
      );
      session.pass();
      expectEnded(session);
    });

    sessionTest('dropped by a refresh, the choice moved to its group', (
      session,
    ) {
      session.lose();
      unawaited(
        session.container.read(configRepositoryProvider).refreshServers(
          providerId,
          [parsedServer('vless://uuid@b.example.com:443#B')],
          isConnected: (_) => false,
        ),
      );
      session.pass();
      expect(
        session.container.read(homeControllerProvider).selection,
        isA<SelectedBalancer>(),
      );
      expectEnded(session);
    });

    sessionTest('when the store is opened again', (session) {
      session.lose();
      unawaited(
        (db.delete(db.servers)..where((server) => server.id.equals(1))).go(),
      );
      session.pass();
      session.openStoreAgain();
      expectEnded(session);
    });
  });

  sessionTest('opening the store again leaves it waiting', (session) {
    session.lose();
    session.openStoreAgain();
    session.pass(const Duration(seconds: 3));
    expect(session.phase, ConnectionPhase.connecting);

    session.presence.running = true;
    session.pass(const Duration(seconds: 1));
    expect(session.connects, [false]);
    expect(session.connectedNames, ['A']);
  });

  group('a failure of the attempt ends it', () {
    void expectEndedTelling(_Session session, Object told) {
      session.presence.running = true;
      session.pass(const Duration(minutes: 2));
      expect(session.told, told);
      expect(session.resume, ServiceResumeState.none);
      expect(session.connects.length, lessThan(2));
    }

    sessionTest('told once', (session) {
      session.lose();
      session.vpn.failure = const TunnelSetupFailed();
      expectEndedTelling(session, [isA<TunnelSetupFailed>()]);
      expect(session.phase, ConnectionPhase.error);
    });

    sessionTest('told once when it throws', (session) {
      session.lose();
      session.attemptThrows = true;
      expectEndedTelling(session, [isA<TunnelSetupFailed>()]);
    });

    sessionTest('left to the status that told the refusal', (session) {
      final gate = session.loseAndHoldTheAttempt();
      session.vpn
        ..reportsSteps = false
        ..failure = const CoreRefusedStart()
        ..emit(VpnStatus.error, reason: 'invalid config')
        ..emitEngineRefused(
          EngineRefused(
            kind: EngineRefusalKind.invalidConfig,
            detail: session.vpn.recordRedactor.text('invalid config'),
          ),
        );
      gate.complete();
      expectEndedTelling(session, [isA<EngineRefused>()]);
    });

    for (final up in [VpnStatus.connecting, VpnStatus.connected]) {
      sessionTest('not told when the core is busy with a session that is '
          '${up.name}', (session) {
        final gate = session.loseAndHoldTheAttempt();
        session.vpn
          ..reportsSteps = false
          // What VpnService makes of the core's BUSY.
          ..failure = const TunnelSetupFailed()
          ..emit(up);
        gate.complete();
        expectEndedTelling(session, isEmpty);
        expect(session.phase.name, up.name);
      });
    }
  });

  sessionTest('a session the core picks up again needs no attempt', (session) {
    session.lose();
    session.vpn.emit(VpnStatus.connected);
    session.pass();
    expect(session.resume, ServiceResumeState.none);
    session.presence.running = true;
    session.pass(const Duration(minutes: 1));

    expect(session.connects, isEmpty);
    expect(session.phase, ConnectionPhase.connected);
    expect(session.linkLost, isFalse);
  });

  sessionTest('a service stopped by the app quitting is not waited for', (
    session,
  ) {
    unawaited(session.vpn.stopForQuit(Future.value(const Ok(null))));
    session.pass();
    session.lose();

    expect(session.resume, ServiceResumeState.none);
    session.pass(const Duration(seconds: 10));
  });

  sessionTest('a container gone in an attempt leaves nothing running', (
    session,
  ) {
    final gate = session.loseAndHoldTheAttempt();
    session.container.dispose();
    gate.complete();
    session.pass(const Duration(minutes: 2));
    expect(session.async.pendingTimers, isEmpty);
  });

  sessionTest('nothing is waited for off Windows', (session) {
    session.lose();
    session.presence.running = true;
    session.pass(const Duration(minutes: 2));

    expect(session.phase, ConnectionPhase.error);
    expect(session.linkLost, isFalse);
    expect(session.presence.asked, 0);
    expect(session.connects, isEmpty);
    expect(session.told, isEmpty);
  }, platform: TargetPlatform.android);
}
