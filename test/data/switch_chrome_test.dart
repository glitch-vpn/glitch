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
import 'package:glitch_vpn_core/glitch_vpn_core.dart';
import 'package:glitch_vpn_core/vpn_ip_channel.dart';
import 'package:glitch_vpn_core/vpn_server_channel.dart';
import 'package:glitch_vpn_core/vpn_status_channel.dart';

import '../support/fake_vpn_service.dart';
import '../support/fixtures.dart';
import '../support/provider_container.dart';

void main() {
  late AppDatabase db;

  setUp(() => db = AppDatabase.inMemory());
  tearDown(() => db.close());

  group('reports across a standing swap', () {
    const oldReport = '{"engine":"xray","servers":[{"host":"old.example"}]}';
    const newReport = '{"engine":"xray","servers":[{"host":"new.example"}]}';

    Future<void> change(String phase) => GlitchVpnCore.debugOnCoreEvent(
      510,
      '{"phase":"$phase","engine":"xray","from":"xray"}',
    );

    setUp(() {
      GlitchVpnCore.debugResetInitialization();
      VpnServerChannel.instance.reset();
      VpnIpChannel.instance.reset();
      VpnStatusChannel.instance.emit(VpnStatus.connected);
    });

    tearDown(() {
      VpnServerChannel.instance.reset();
      VpnIpChannel.instance.reset();
      VpnStatusChannel.instance.emit(VpnStatus.disconnected);
    });

    test(
      'a successful swap clears the old server until the new report',
      () async {
        final container = makeContainer(db);
        VpnServerSelection? read() =>
            container.read(reportedSelectionControllerProvider);
        expect(read(), isNull);
        await GlitchVpnCore.debugOnCoreEvent(302, oldReport);
        expect(read()?.servers.single.host, 'old.example');

        await change('switching');
        await change('switched');
        expect(read(), isNull);
        await GlitchVpnCore.debugOnCoreEvent(302, newReport);
        expect(read()?.servers.single.host, 'new.example');
      },
    );

    test('a server reported before the swap answer is retained', () async {
      final container = makeContainer(db);
      container.read(reportedSelectionControllerProvider);
      await GlitchVpnCore.debugOnCoreEvent(302, oldReport);
      await change('switching');
      await GlitchVpnCore.debugOnCoreEvent(302, newReport);
      await change('switched');

      expect(
        container
            .read(reportedSelectionControllerProvider)
            ?.servers
            .single
            .host,
        'new.example',
      );
    });

    test('a view first opened during a swap clears the old server', () async {
      final vpn = FakeVpnService();
      final container = makeContainer(
        db,
        overrides: [vpnServiceProvider.overrideWithValue(vpn)],
      );
      await container.read(vpnInitializationProvider.future);
      final oldServer = liveServer('Old', host: 'old.example');
      vpn.emitSelection(
        reportedPool(servers: [oldServer], selected: oldServer),
      );
      await pumpEventQueue();
      await change('switching');

      VpnServerSelection? read() =>
          container.read(reportedSelectionControllerProvider);
      expect(read()?.selected?.host, 'old.example');
      await change('switched');
      expect(read(), isNull);
    });

    test('a successful swap clears the exit addresses', () async {
      final container = makeContainer(db);
      ExternalAddresses read() =>
          container.read(externalAddressesControllerProvider);
      expect(read(), ExternalAddresses.pending);
      await GlitchVpnCore.debugOnCoreEvent(303, '{"ipv4":"203.0.113.5"}');
      expect(read().ipv4, isA<ExternalAddressReported>());

      await change('switching');
      await change('switched');
      expect(read(), ExternalAddresses.pending);
      await GlitchVpnCore.debugOnCoreEvent(303, '{"ipv4":"203.0.113.9"}');
      expect(read().ipv4, isA<ExternalAddressReported>());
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
