// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:math';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/result.dart';
import 'package:glitch_vpn/data/net/device_link/link_channel.dart';
import 'package:glitch_vpn/data/net/device_link/link_client.dart';
import 'package:glitch_vpn/data/net/device_link/link_failure.dart';
import 'package:glitch_vpn/data/net/device_link/link_listener.dart';

import '../../../support/link_addresses.dart';
import '../../../support/results.dart';

var _computations = 0;

/// A runner whose computations take a long time on their own isolate: a
/// handshake that waits on it without computing itself leaves the caller's
/// isolate free.
Future<Computed> _slowRunner<Computed>(
  FutureOr<Computed> Function() computation,
) {
  _computations++;
  return Isolate.run(() {
    final stopwatch = Stopwatch()..start();
    while (stopwatch.elapsed < const Duration(milliseconds: 200)) {}
    return computation();
  });
}

var _lateComputations = 0;
var _lateComputationNumber = 0;

/// Delays one computation, counted from the first of a test, past the
/// connection deadline.
Future<Computed> _lateRunner<Computed>(
  FutureOr<Computed> Function() computation,
) async {
  if (++_lateComputations == _lateComputationNumber) {
    await Future<void>.delayed(const Duration(milliseconds: 1500));
  }
  return Isolate.run(computation);
}

void main() {
  test(
    'the main isolate stays free while a handshake and a transfer run',
    () async {
      _computations = 0;
      final listener = valueOf(
        await LinkListener.receive(
          address: InternetAddress.loopbackIPv4,
          ownName: 'Test lounge TV',
          lifetime: const Duration(minutes: 1),
          shareDeadline: const Duration(seconds: 30),
          tagDeadline: const Duration(seconds: 30),
          connectionDeadline: const Duration(seconds: 60),
          code: 'K7QM2X',
          random: Random(1),
          addressRule: anyLinkAddress,
          compute: _slowRunner,
        ),
      );
      final worst = _WorstGap(const Duration(milliseconds: 20));
      final payload = Uint8List.fromList(utf8.encode('{"servers":[]}'));
      final sent = await openLinkToSend(
        address: listener.address,
        port: listener.port,
        code: listener.code,
        ownName: 'Test handset',
        queueDeadline: const Duration(seconds: 30),
        connectionDeadline: const Duration(seconds: 60),
        random: Random(2),
        addressRule: anyLinkAddress,
        ownAddresses: noOwnAddresses,
        compute: _slowRunner,
      ).then((opened) => valueOf(opened).send(payload));
      worst.stop();

      valueOf(sent);
      expect(valueOf(await listener.outcome).payload, payload);
      // Both ends ran the exchange and the ciphers through the runner, at least
      // twelve computations of 200 ms between them; none held the main isolate.
      expect(_computations, greaterThanOrEqualTo(12));
      expect(worst.gap, lessThan(const Duration(milliseconds: 120)));
      await listener.close();
    },
    timeout: const Timeout(Duration(seconds: 90)),
  );

  test(
    'a proof checked after the connection deadline does not stretch the lifetime',
    () async {
      _lateComputations = 0;
      _lateComputationNumber = 4;
      final listener = valueOf(
        await LinkListener.receive(
          address: InternetAddress.loopbackIPv4,
          ownName: 'Test lounge TV',
          lifetime: const Duration(seconds: 3),
          connectionDeadline: const Duration(seconds: 1),
          maximumPausedTime: const Duration(seconds: 20),
          code: 'K7QM2X',
          random: Random(1),
          addressRule: anyLinkAddress,
          compute: _lateRunner,
        ),
      );
      final stopwatch = Stopwatch()..start();
      unawaited(
        openLinkToSend(
          address: listener.address,
          port: listener.port,
          code: listener.code,
          ownName: 'Test handset',
          connectionDeadline: const Duration(seconds: 30),
          random: Random(2),
          addressRule: anyLinkAddress,
          ownAddresses: noOwnAddresses,
        ),
      );
      final outcome = await listener.outcome.timeout(
        const Duration(seconds: 8),
      );
      expect(outcome, isA<Err<LinkSent, LinkFailure>>());
      expect(stopwatch.elapsed, lessThan(const Duration(seconds: 5)));
      await listener.close();
    },
    timeout: const Timeout(Duration(seconds: 30)),
  );

  // A listener's computations: the generator, its share, the shared key, the
  // proof's check, its own tag, the name sealed, the peer's name opened.
  test(
    'a listener whose deadline lands on its last computation keeps no session',
    () async {
      _lateComputations = 0;
      _lateComputationNumber = 7;
      final before = LinkSession.openSessions;
      final listener = valueOf(
        await LinkListener.receive(
          address: InternetAddress.loopbackIPv4,
          ownName: 'Test lounge TV',
          connectionDeadline: const Duration(seconds: 1),
          code: 'K7QM2X',
          random: Random(1),
          addressRule: anyLinkAddress,
          compute: _lateRunner,
        ),
      );
      final opened = await openLinkToSend(
        address: listener.address,
        port: listener.port,
        code: listener.code,
        ownName: 'Test handset',
        random: Random(2),
        addressRule: anyLinkAddress,
        ownAddresses: noOwnAddresses,
      );
      if (opened case Ok(:final value)) await value.close();
      await Future<void>.delayed(const Duration(seconds: 3));
      await listener.close();
      expect(LinkSession.openSessions, before);
    },
    timeout: const Timeout(Duration(seconds: 30)),
  );

  // A client's computations: the generator, its share, the shared key, its
  // tag, the listener's tag checked, its name sealed, the listener's opened.
  test(
    'a client whose deadline lands on its last computation keeps no session',
    () async {
      _lateComputations = 0;
      _lateComputationNumber = 7;
      final before = LinkSession.openSessions;
      final listener = valueOf(
        await LinkListener.receive(
          address: InternetAddress.loopbackIPv4,
          ownName: 'Test lounge TV',
          code: 'K7QM2X',
          random: Random(1),
          addressRule: anyLinkAddress,
        ),
      );
      final opened = await openLinkToSend(
        address: listener.address,
        port: listener.port,
        code: listener.code,
        ownName: 'Test handset',
        queueDeadline: const Duration(milliseconds: 500),
        connectionDeadline: const Duration(milliseconds: 500),
        random: Random(2),
        addressRule: anyLinkAddress,
        ownAddresses: noOwnAddresses,
        compute: _lateRunner,
      );
      expect(opened, isA<Err<LinkSendConnection, LinkFailure>>());
      await Future<void>.delayed(const Duration(seconds: 3));
      await listener.close();
      expect(LinkSession.openSessions, before);
    },
    timeout: const Timeout(Duration(seconds: 30)),
  );
}

/// The longest time between two ticks of a periodic timer on this isolate.
final class _WorstGap {
  _WorstGap(Duration period) {
    _timer = Timer.periodic(period, (_) {
      final now = _stopwatch.elapsed;
      final gap = now - _last;
      _last = now;
      if (gap > this.gap) this.gap = gap;
    });
  }

  final _stopwatch = Stopwatch()..start();
  late final Timer _timer;
  var _last = Duration.zero;
  var gap = Duration.zero;

  void stop() => _timer.cancel();
}
