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
import 'package:glitch_vpn/data/net/device_link/link_client.dart';
import 'package:glitch_vpn/data/net/device_link/link_listener.dart';

import '../../../support/results.dart';

var _computations = 0;

/// A runner whose computations take a long time on their own isolate: a
/// handshake that waits on it without computing itself leaves the caller's
/// isolate free.
Future<Result> _slowRunner<Result>(FutureOr<Result> Function() computation) {
  _computations++;
  return Isolate.run(() {
    final stopwatch = Stopwatch()..start();
    while (stopwatch.elapsed < const Duration(milliseconds: 200)) {}
    return computation();
  });
}

bool _anyAddress(InternetAddress address) => true;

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
          addressRule: _anyAddress,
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
        addressRule: _anyAddress,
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
