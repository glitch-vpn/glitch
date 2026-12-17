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
import 'package:glitch/data/vpn/vpn_service.dart';
import 'package:glitch_vpn_core/vpn_status_channel.dart';

import '../support/fake_vpn_service.dart';
import '../support/provider_container.dart';

void main() {
  late AppDatabase db;

  setUp(() => db = AppDatabase.inMemory());
  tearDown(() => db.close());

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
}
