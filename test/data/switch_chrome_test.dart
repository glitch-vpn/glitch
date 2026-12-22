// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/result.dart';
import 'package:glitch/data/data_providers.dart';
import 'package:glitch/data/db/app_database.dart';
import 'package:glitch/data/live_session.dart';
import 'package:glitch/data/repositories/config_repository.dart';
import 'package:glitch/data/vpn/vpn_service.dart';
import 'package:glitch/features/connection_info/application/connection_info.dart';
import 'package:glitch_vpn_core/vpn_stats_channel.dart';
import 'package:glitch_vpn_core/vpn_session_change_channel.dart';
import 'package:glitch_vpn_core/vpn_status_channel.dart';

import '../support/fake_vpn_service.dart';
import '../support/fixtures.dart';
import '../support/provider_container.dart';

void main() {
  late AppDatabase db;

  setUp(() => db = AppDatabase.inMemory());
  tearDown(() => db.close());

  group('reports across a standing swap', () {
    late FakeVpnService vpn;
    late ProviderContainer container;

    setUp(() {
      vpn = FakeVpnService()..emit(VpnStatus.connected);
      container = makeContainer(
        db,
        overrides: [vpnServiceProvider.overrideWithValue(vpn)],
      );
    });

    void reportServer(String name, String host) {
      final server = liveServer(name, host: host);
      vpn.emitSelection(reportedPool(servers: [server], selected: server));
    }

    for (final openedDuringSwitch in [false, true]) {
      test('a successful swap clears the old server, '
          'opened during switch: $openedDuringSwitch', () async {
        if (!openedDuringSwitch) {
          container.read(reportedSelectionControllerProvider);
        }
        reportServer('Old', 'old.example');
        vpn.emitSwitching();
        await pumpEventQueue();
        expect(
          container.read(reportedSelectionControllerProvider)?.selected?.host,
          'old.example',
        );

        vpn.reportedSelection = null;
        vpn.emitSwitched();
        await pumpEventQueue();
        expect(container.read(reportedSelectionControllerProvider), isNull);
      });
    }

    for (final replayed in [false, true]) {
      test(
        'a confirmed swap keeps only current reports, replay: $replayed',
        () async {
          container.read(reportedSelectionControllerProvider);
          container.read(externalAddressesControllerProvider);
          container.read(reportedStatsProvider);
          reportServer('Old', 'old.example');
          vpn.emitExternalIp(ipv4: '203.0.113.5', ipv4Country: 'GB');
          vpn.emitStats(VpnStats.now(90, 40, 30000, linkUp: true));
          vpn.emitSwitching();
          await pumpEventQueue();
          expect(container.read(reportedStatsProvider)?.durationMs, 30000);

          reportServer('New', 'new.example');
          if (replayed) {
            vpn.emitExternalIp(ipv4: '203.0.113.9', ipv4Country: 'CH');
            vpn.emitStats(VpnStats.now(3, 2, 600));
          } else {
            vpn.reportedExternalIp = null;
          }
          vpn.emitSwitched(replayed: replayed);
          await pumpEventQueue();

          expect(
            container.read(reportedSelectionControllerProvider)?.selected?.host,
            'new.example',
          );
          final addresses = container.read(externalAddressesControllerProvider);
          final stats = container.read(reportedStatsProvider);
          if (replayed) {
            expect(addresses.country, 'ch');
            expect(stats?.durationMs, 600);
            expect(stats?.downloadBytes, 3);
            expect(stats?.uploadBytes, 2);
            expect(stats?.linkUp, isNull);
          } else {
            expect(addresses, ExternalAddresses.pending);
            expect(stats, isNull);
          }
        },
      );
    }

    test('a session a refused replace leaves up keeps its reports', () async {
      container.read(reportedSelectionControllerProvider);
      container.read(externalAddressesControllerProvider);
      reportServer('Old', 'old.example');
      vpn.emitExternalIp(ipv4: '203.0.113.5', ipv4Country: 'GB');
      await pumpEventQueue();

      vpn.emit(VpnStatus.connecting);
      await pumpEventQueue();
      expect(
        container.read(externalAddressesControllerProvider),
        ExternalAddresses.pending,
      );
      vpn.emit(VpnStatus.connected);
      await pumpEventQueue();

      expect(
        container.read(reportedSelectionControllerProvider)?.selected?.host,
        'old.example',
      );
      expect(container.read(externalAddressesControllerProvider).country, 'gb');
    });

    for (final reason in [
      VpnSessionChangeReason.superseded,
      VpnSessionChangeReason.restore,
      VpnSessionChangeReason.interface,
    ]) {
      test(
        '${reason.name} leaves the exit address alone until a start failure',
        () async {
          final addresses = externalAddressesControllerProvider;
          container.read(addresses);
          vpn.emitExternalIp(ipv4: '203.0.113.5', ipv4Country: 'GB');
          await pumpEventQueue();
          final reported = container.read(addresses);
          expect(reported.country, 'gb');

          vpn.reportedExternalIp = null;
          vpn.emitSwitchFailure(reason);
          await pumpEventQueue();
          expect(container.read(addresses), same(reported));

          vpn.emitSwitchFailure(VpnSessionChangeReason.start);
          await pumpEventQueue();
          expect(container.read(addresses), ExternalAddresses.pending);
        },
      );
    }

    test('a restored session keeps its reports and counters', () async {
      container.read(reportedSelectionControllerProvider);
      container.read(externalAddressesControllerProvider);
      container.read(reportedStatsProvider);
      reportServer('Old', 'old.example');
      vpn.emitExternalIp(ipv4: '203.0.113.5', ipv4Country: 'GB');
      vpn.emitStats(VpnStats.now(90, 40, 30000, linkUp: true));
      vpn.emitSwitching();
      vpn.emitSwitchFailure(VpnSessionChangeReason.start);
      await pumpEventQueue();

      expect(container.read(reportedStatsProvider)?.durationMs, 30000);
      expect(container.read(externalAddressesControllerProvider).country, 'gb');
      expect(
        container.read(reportedSelectionControllerProvider)?.selected?.host,
        'old.example',
      );
    });
  });

  void report(
    FakeAsync clock,
    FakeVpnService vpn,
    VpnStatus status, {
    String? switching,
  }) {
    vpn.emit(status, switching: switching);
    clock.flushMicrotasks();
  }

  ProviderContainer open(FakeVpnService vpn) {
    final container = makeContainer(
      db,
      overrides: [
        vpnServiceProvider.overrideWithValue(vpn),
        vpnInitializationProvider.overrideWith(
          (_) => Completer<Result<void, ConnectFailure>>().future,
        ),
      ],
    );
    container.listen(statusPhaseProvider, (_, _) {});
    container.listen(connectControlPhaseProvider, (_, _) {});
    return container;
  }

  test('a standing change waits before the word, then keeps it', () {
    fakeAsync((clock) {
      final vpn = FakeVpnService();
      final container = open(vpn);
      clock.flushMicrotasks();
      report(clock, vpn, VpnStatus.connected);
      final starts = container.read(sessionStartProvider.notifier);

      expect(container.read(reportedConnectedProvider), isTrue);
      final generation = starts.begin(replaces: true);
      expect(
        container.read(connectionPhaseProvider),
        ConnectionPhase.switching,
      );
      expect(container.read(statusPhaseProvider), ConnectionPhase.connected);
      expect(
        container.read(connectControlPhaseProvider),
        ConnectionPhase.connected,
      );

      clock.elapse(const Duration(milliseconds: 399));
      expect(container.read(statusPhaseProvider), ConnectionPhase.connected);

      report(clock, vpn, VpnStatus.connected, switching: 'xray');
      clock.elapse(const Duration(milliseconds: 1));
      expect(container.read(statusPhaseProvider), ConnectionPhase.switching);
      expect(
        container.read(connectControlPhaseProvider),
        ConnectionPhase.switching,
      );

      starts.end(generation);
      report(clock, vpn, VpnStatus.connected);
      expect(
        container.read(connectionPhaseProvider),
        ConnectionPhase.connected,
      );
      expect(container.read(statusPhaseProvider), ConnectionPhase.switching);

      clock.elapse(const Duration(milliseconds: 399));
      expect(container.read(statusPhaseProvider), ConnectionPhase.switching);
      clock.elapse(const Duration(milliseconds: 1));
      expect(container.read(statusPhaseProvider), ConnectionPhase.connected);
    });
  });

  test('a change that ends before the word does not keep it', () {
    fakeAsync((clock) {
      final vpn = FakeVpnService();
      final container = open(vpn);
      clock.flushMicrotasks();
      report(clock, vpn, VpnStatus.connected);
      final starts = container.read(sessionStartProvider.notifier);

      final generation = starts.begin(replaces: true);
      clock.elapse(const Duration(milliseconds: 100));
      starts.end(generation);

      expect(container.read(statusPhaseProvider), ConnectionPhase.connected);
      clock.elapse(switchQuiet);
      expect(container.read(statusPhaseProvider), ConnectionPhase.connected);
    });
  });

  test('a fallback says Switching at once and the look is Connecting', () {
    fakeAsync((clock) {
      final vpn = FakeVpnService();
      final container = open(vpn);
      clock.flushMicrotasks();
      final starts = container.read(sessionStartProvider.notifier);

      report(clock, vpn, VpnStatus.connecting);
      starts.begin(replaces: true);

      expect(
        container.read(connectionPhaseProvider),
        ConnectionPhase.switching,
      );
      expect(container.read(statusPhaseProvider), ConnectionPhase.switching);
      expect(
        container.read(connectControlPhaseProvider),
        ConnectionPhase.connecting,
      );
      clock.elapse(switchQuiet);
    });
  });

  test('a report of a change, with no pick, is the same phase', () {
    fakeAsync((clock) {
      final vpn = FakeVpnService();
      final container = open(vpn);
      clock.flushMicrotasks();

      report(clock, vpn, VpnStatus.connected, switching: 'mihomo');

      expect(
        container.read(connectionPhaseProvider),
        ConnectionPhase.switching,
      );
      expect(container.read(statusPhaseProvider), ConnectionPhase.connected);
      clock.elapse(switchQuiet);
      expect(container.read(statusPhaseProvider), ConnectionPhase.switching);

      report(clock, vpn, VpnStatus.connected);
      expect(container.read(statusPhaseProvider), ConnectionPhase.switching);
      clock.elapse(switchQuiet);
      expect(container.read(statusPhaseProvider), ConnectionPhase.connected);
    });
  });

  test('a cancel reads Not connected while the stop is its own phase', () {
    fakeAsync((clock) {
      final vpn = FakeVpnService();
      final container = open(vpn);
      clock.flushMicrotasks();
      report(clock, vpn, VpnStatus.connected);
      final starts = container.read(sessionStartProvider.notifier);

      starts.begin(replaces: true);
      clock.elapse(switchQuiet);
      expect(container.read(statusPhaseProvider), ConnectionPhase.switching);

      starts.stop();
      expect(
        container.read(connectionPhaseProvider),
        ConnectionPhase.disconnecting,
      );
      expect(container.read(statusPhaseProvider), ConnectionPhase.disconnected);
      expect(
        container.read(connectControlPhaseProvider),
        ConnectionPhase.disconnected,
      );
      clock.elapse(switchQuiet);
    });
  });

  test('a cancelled change cannot show Switching on the next connect', () {
    fakeAsync((clock) {
      final vpn = FakeVpnService();
      final container = open(vpn);
      clock.flushMicrotasks();
      report(clock, vpn, VpnStatus.connected);
      final starts = container.read(sessionStartProvider.notifier);
      starts.begin(replaces: true);
      clock.elapse(switchQuiet);
      expect(container.read(statusPhaseProvider), ConnectionPhase.switching);

      final stop = starts.stop();
      report(clock, vpn, VpnStatus.disconnecting);
      report(clock, vpn, VpnStatus.disconnected);
      starts.end(stop);
      final fresh = starts.begin(replaces: false);
      report(clock, vpn, VpnStatus.connecting);
      report(clock, vpn, VpnStatus.connected);
      starts.end(fresh);
      expect(container.read(statusPhaseProvider), ConnectionPhase.connected);

      starts.begin(replaces: true);
      expect(container.read(statusPhaseProvider), ConnectionPhase.connected);
      clock.elapse(switchQuiet);
      expect(container.read(statusPhaseProvider), ConnectionPhase.switching);
    });
  });

  test(
    'a queued Connect ignores the previous change until the stop reports',
    () {
      fakeAsync((clock) {
        final vpn = FakeVpnService();
        final container = open(vpn);
        clock.flushMicrotasks();
        final starts = container.read(sessionStartProvider.notifier);
        starts.begin(replaces: true);
        report(clock, vpn, VpnStatus.connected, switching: 'xray');
        clock.elapse(switchQuiet);
        expect(container.read(statusPhaseProvider), ConnectionPhase.switching);

        starts.stop();
        expect(
          container.read(statusPhaseProvider),
          ConnectionPhase.disconnected,
        );
        starts.begin(replaces: false);
        clock.elapse(switchQuiet);
        expect(container.read(statusPhaseProvider), ConnectionPhase.connecting);
      });
    },
  );

  test('Info names the carried server until it displays Switching', () {
    fakeAsync((clock) {
      final vpn = FakeVpnService();
      final container = open(vpn);
      clock.flushMicrotasks();
      report(clock, vpn, VpnStatus.connected);
      final carried = liveServer('Carried', host: 'old.example');
      vpn.emitSelection(reportedPool(servers: [carried], selected: carried));
      clock.flushMicrotasks();
      final info = connectionInfoProvider(
        ConnectionSelection(server: savedServer(2, 'Target')),
      );
      container.listen(info, (_, _) {});
      expect(container.read(info).node?.name, 'Carried');

      container.read(sessionStartProvider.notifier).begin(replaces: true);

      expect(container.read(info).phase, ConnectionPhase.connected);
      expect(container.read(info).node?.name, 'Carried');
      clock.elapse(switchQuiet);
      expect(container.read(info).phase, ConnectionPhase.switching);
      expect(container.read(info).node?.name, 'Target');
    });
  });

  test(
    'Info keeps the carried row when two servers share an endpoint',
    () async {
      final vpn = FakeVpnService()..emit(VpnStatus.connected);
      final carried = savedServer(
        1,
        'Carried',
      ).copyWith(host: 'shared.example');
      final target = savedServer(2, 'Target').copyWith(host: carried.host);
      final container = makeContainer(
        db,
        overrides: [
          vpnServiceProvider.overrideWithValue(vpn),
          configGroupsProvider.overrideWith(
            (_) => Stream.value([
              ProviderWithServers(
                provider: manualProvider,
                servers: [carried, target],
              ),
            ]),
          ),
        ],
      );
      final active = container.read(activeConnectionProvider);
      await active.restored;
      await active.started([carried.id]);
      active.settled();
      container.listen(configGroupsProvider, (_, _) {});
      await container.read(configGroupsProvider.future);
      final report = liveServer('Carried', host: carried.host);
      vpn.emitSelection(reportedPool(servers: [report], selected: report));
      final info = connectionInfoProvider(ConnectionSelection(server: target));
      container.listen(info, (_, _) {});
      await pumpEventQueue();
      expect(container.read(info).node?.name, carried.name);

      container.read(sessionStartProvider.notifier).begin(replaces: true);
      final handedOver = active.started([target.id]);
      addTearDown(() => handedOver);

      expect(container.read(info).phase, ConnectionPhase.connected);
      expect(container.read(info).node?.name, carried.name);
    },
  );
}
