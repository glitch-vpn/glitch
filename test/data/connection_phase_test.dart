// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/result.dart';
import 'package:glitch/data/data_providers.dart';
import 'package:glitch/data/db/app_database.dart';
import 'package:glitch/data/live_session.dart';
import 'package:glitch/data/repositories/active_connection.dart';
import 'package:glitch/data/vpn/vpn_service.dart';
import 'package:glitch/features/home/application/home_notifier.dart';
import 'package:glitch_vpn_core/vpn_status_channel.dart';

import '../support/fake_vpn_service.dart';
import '../support/fixtures.dart';
import '../support/provider_container.dart';

void main() {
  late AppDatabase db;

  setUp(() => db = AppDatabase.inMemory());
  tearDown(() => db.close());

  test(
    'a session the core replayed before the home looked still reads connected',
    () async {
      final vpn =
          FakeVpnService()
            ..reportedStatus = VpnStatusUpdate.now(VpnStatus.connected);
      final container = makeContainer(
        db,
        overrides: [vpnServiceProvider.overrideWithValue(vpn)],
      );
      container.listen(connectionPhaseProvider, (_, _) {});
      await pumpEventQueue();

      expect(
        container.read(connectionPhaseProvider),
        ConnectionPhase.connected,
      );
    },
  );

  test('a new start forgets the lost tunnel, even one that ends before the '
      'core', () async {
    final vpn = FakeVpnService()..emit(VpnStatus.connected);
    final container = makeContainer(
      db,
      overrides: [vpnServiceProvider.overrideWithValue(vpn)],
    );
    container.listen(tunnelLostProvider, (_, _) {});
    vpn.loseTunnel();
    await pumpEventQueue();
    expect(container.read(tunnelLostProvider), isTrue);

    final starts = container.read(sessionStartProvider.notifier);
    starts.end(starts.begin(replaces: false));
    await pumpEventQueue();

    expect(container.read(tunnelLostProvider), isFalse);
  });

  group('a start the core has not heard of', () {
    late FakeVpnService vpn;
    late ProviderContainer container;
    late SessionStart starts;

    setUp(() {
      vpn = FakeVpnService();
      container = makeContainer(
        db,
        overrides: [
          vpnServiceProvider.overrideWithValue(vpn),
          vpnInitializationProvider.overrideWith(
            (_) => Completer<Result<void, ConnectFailure>>().future,
          ),
        ],
      );
      container.listen(connectionPhaseProvider, (_, _) {});
      starts = container.read(sessionStartProvider.notifier);
    });

    test(
      'reads Connecting from the press on, whatever the core last said',
      () async {
        for (final status in [VpnStatus.disconnected, VpnStatus.error]) {
          vpn.emit(status);
          await pumpEventQueue();
          final start = starts.begin(replaces: false);
          expect(
            container.read(connectionPhaseProvider),
            ConnectionPhase.connecting,
          );
          starts.end(start);
          expect(
            container.read(connectionPhaseProvider),
            status == VpnStatus.error
                ? ConnectionPhase.error
                : ConnectionPhase.disconnected,
          );
        }
      },
    );

    test('ends the wait for the core, which has no tunnel to report yet', () {
      expect(container.read(coreCollectingProvider), isTrue);

      final start = starts.begin(replaces: false);
      expect(container.read(coreCollectingProvider), isFalse);

      starts.end(start);
      expect(container.read(coreCollectingProvider), isTrue);
    });

    test('is not ended by the start it took over from', () {
      final older = starts.begin(replaces: false);
      starts.cancel();
      final newer = starts.begin(replaces: false);

      starts.end(older);

      expect(starts.pending, isTrue);
      expect(
        container.read(connectionPhaseProvider),
        ConnectionPhase.connecting,
      );
      starts.end(newer);
      expect(starts.pending, isFalse);
    });
  });

  test('a balancer that has not picked a server still names its provider', () {
    final provider = subscriptionProvider(2, 'Remote');
    final node = liveNode(
      live: LiveBalancedPool(4, provider: provider),
      selectedProvider: provider,
      selectedServer: null,
      balancerSelected: true,
    );

    expect(node?.balancer, isTrue);
    expect(node?.poolSize, 4);
    expect(node?.provider, provider);
  });

  test('a running pool keeps its own provider while another is selected', () {
    final running = subscriptionProvider(2, 'Remote');
    final node = liveNode(
      live: LiveBalancedPool(4, provider: running),
      selectedProvider: subscriptionProvider(3, 'Other'),
      selectedServer: null,
      balancerSelected: true,
    );

    expect(node?.poolSize, 4);
    expect(node?.provider, running);
  });
}
