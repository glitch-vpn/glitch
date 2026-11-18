// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/result.dart';
import 'package:glitch_vpn/data/net/device_link/cpace.dart';
import 'package:glitch_vpn/data/net/device_link/link_channel.dart';
import 'package:glitch_vpn/data/net/device_link/link_client.dart';
import 'package:glitch_vpn/data/net/device_link/link_code.dart';
import 'package:glitch_vpn/data/net/device_link/link_failure.dart';
import 'package:glitch_vpn/data/net/device_link/link_listener.dart';
import 'package:glitch_vpn/data/sources/payload_limit.dart';

final _loopback = InternetAddress.loopbackIPv4;

Uint8List _bytes(String text) => Uint8List.fromList(utf8.encode(text));

Future<LinkListener> _listen(
  LinkDirection direction, {
  Uint8List? outgoing,
  Duration lifetime = const Duration(seconds: 30),
  Duration connectionDeadline = const Duration(seconds: 5),
  String? code,
}) => LinkListener.bind(
  address: _loopback,
  direction: direction,
  outgoing: outgoing,
  lifetime: lifetime,
  connectionDeadline: connectionDeadline,
  code: code ?? 'K7QM2X',
  random: Random(1),
);

Future<Result<Uint8List?, LinkFailure>> _exchange(
  LinkListener listener, {
  String? code,
  LinkDirection? direction,
  Uint8List? payload,
  Duration connectionDeadline = const Duration(seconds: 5),
}) => exchangeWithListener(
  address: listener.address,
  port: listener.port,
  code: code ?? listener.code,
  direction: direction ?? listener.direction,
  payload: payload,
  connectionDeadline: connectionDeadline,
  random: Random(2),
);

T _failure<T extends LinkFailure>(Result<Uint8List?, LinkFailure> result) {
  expect(result, isA<Err<Uint8List?, LinkFailure>>());
  return (result as Err<Uint8List?, LinkFailure>).failure as T;
}

Uint8List _payload(Result<Uint8List?, LinkFailure> result) {
  expect(result, isA<Ok<Uint8List?, LinkFailure>>());
  return (result as Ok<Uint8List?, LinkFailure>).value!;
}

/// A hand-driven client for what [exchangeWithListener] never does: it proves
/// the code, then lets the test write whatever it likes after.
Future<({Socket socket, LinkSession session, LinkWire wire})> _provenPeer(
  LinkListener listener,
) async {
  final socket = await Socket.connect(listener.address, listener.port);
  final wire = LinkWire(socket);
  final generator = calculateGenerator(
    passwordRelatedString: listener.code.codeUnits,
    channelIdentifier: channelIdentifierFor(listener.direction),
    sessionId: const [],
  );
  final scalar = sampleScalar(Random(3));
  final share = await publicShare(scalar: scalar, generator: generator);
  wire.write(share);
  final responderShare = await wire.read(shareBytes);
  final session =
      (await LinkSession.derive(
        ownScalar: scalar,
        peerShare: responderShare,
        initiatorShare: share,
        responderShare: responderShare,
      ))!;
  wire.write(await session.tag('initiator'));
  expect((await wire.read(1)).single, 0);
  await wire.read(tagBytes);
  return (socket: socket, session: session, wire: wire);
}

void main() {
  group('the code', () {
    test('has six symbols from the alphabet without look-alikes', () {
      final code = generateLinkCode(Random(7));
      expect(code, hasLength(linkCodeLength));
      expect(RegExp(r'^[0-9A-HJKMNP-TV-Z]{6}$').hasMatch(code), isTrue);
    });

    test('reads case, the hyphen and look-alikes', () {
      expect(normalizeLinkCode('k7q-m2x'), 'K7QM2X');
      expect(normalizeLinkCode(' K7Q M2X '), 'K7QM2X');
      expect(normalizeLinkCode('O1L-0IL'), '011011');
    });

    test('refuses what is not a code', () {
      expect(normalizeLinkCode('K7QM2'), isNull);
      expect(normalizeLinkCode('K7QM2XX'), isNull);
      expect(normalizeLinkCode('K7QM2U'), isNull);
      expect(normalizeLinkCode(''), isNull);
    });

    test('is shown in two halves', () {
      expect(displayLinkCode('K7QM2X'), 'K7Q-M2X');
    });
  });

  group('one payload each way', () {
    test('a config goes to the listener', () async {
      final listener = await _listen(LinkDirection.toListener);
      final sent = await _exchange(
        listener,
        code: 'k7q-m2x',
        payload: _bytes('vless://made-up@example.invalid:443#one'),
      );
      expect(sent, isA<Ok<Uint8List?, LinkFailure>>());
      expect(
        utf8.decode(_payload(await listener.outcome)),
        'vless://made-up@example.invalid:443#one',
      );
    });

    test('a report comes from the listener', () async {
      final listener = await _listen(
        LinkDirection.fromListener,
        outgoing: _bytes('report body'),
      );
      final received = await _exchange(listener);
      expect(utf8.decode(_payload(received)), 'report body');
      expect(await listener.outcome, isA<Ok<Uint8List?, LinkFailure>>());
    });

    test('an empty payload is a payload', () async {
      final listener = await _listen(LinkDirection.toListener);
      await _exchange(listener, payload: Uint8List(0));
      expect(_payload(await listener.outcome), isEmpty);
    });

    test(
      'a payload of the ceiling passes',
      () async {
        final listener = await _listen(LinkDirection.toListener);
        final big = Uint8List(maximumPayloadBytes);
        await _exchange(listener, payload: big);
        expect(
          _payload(await listener.outcome),
          hasLength(maximumPayloadBytes),
        );
      },
      timeout: const Timeout(Duration(seconds: 120)),
    );

    test('the listener is closed after its one transfer', () async {
      final listener = await _listen(LinkDirection.toListener);
      await _exchange(listener, payload: _bytes('a'));
      await listener.outcome;
      final again = await _exchange(listener, payload: _bytes('b'));
      expect(_failure<LinkPeerNotReached>(again), isA<LinkPeerNotReached>());
    });
  });

  group('the code is tried online and three times', () {
    test('a wrong code is told with the tries left', () async {
      final listener = await _listen(LinkDirection.toListener);
      for (final left in [2, 1]) {
        final result = await _exchange(
          listener,
          code: 'AAAAAA',
          payload: _bytes('x'),
        );
        expect(_failure<LinkWrongCode>(result).triesLeft, left);
      }
      await listener.close();
    });

    test('the third failure closes the listener', () async {
      final listener = await _listen(LinkDirection.toListener);
      LinkWrongCode? last;
      for (var attempt = 0; attempt < 3; attempt++) {
        last = _failure<LinkWrongCode>(
          await _exchange(listener, code: 'AAAAAA', payload: _bytes('x')),
        );
      }
      expect(last!.triesLeft, 0);
      expect(
        _failure<LinkAttemptsExhausted>(await listener.outcome),
        isA<LinkAttemptsExhausted>(),
      );
      final after = await _exchange(listener, payload: _bytes('x'));
      expect(_failure<LinkPeerNotReached>(after), isA<LinkPeerNotReached>());
    });

    test('the right code after a wrong one still works', () async {
      final listener = await _listen(LinkDirection.toListener);
      await _exchange(listener, code: 'AAAAAA', payload: _bytes('x'));
      await _exchange(listener, payload: _bytes('kept'));
      expect(utf8.decode(_payload(await listener.outcome)), 'kept');
    });

    test('a share of low order is a failed attempt', () async {
      final listener = await _listen(LinkDirection.toListener);
      final socket = await Socket.connect(listener.address, listener.port);
      final wire = LinkWire(socket);
      wire.write(Uint8List(shareBytes));
      await wire.read(shareBytes);
      wire.write(Uint8List(tagBytes));
      expect((await wire.read(1)).single, 3);
      wire.destroy();
      await listener.close();
    });
  });

  group('a peer in the wrong direction', () {
    test('cannot make a receiving listener send', () async {
      final listener = await _listen(LinkDirection.toListener);
      final result = await _exchange(
        listener,
        direction: LinkDirection.fromListener,
      );
      expect(_failure<LinkWrongCode>(result).triesLeft, 2);
      await listener.close();
    });

    test('cannot make a sending listener receive', () async {
      final listener = await _listen(
        LinkDirection.fromListener,
        outgoing: _bytes('secret report'),
      );
      final result = await _exchange(
        listener,
        direction: LinkDirection.toListener,
        payload: _bytes('x'),
      );
      expect(_failure<LinkWrongCode>(result).triesLeft, 2);
      await listener.close();
    });
  });

  group('time', () {
    test('the listener expires', () async {
      final listener = await _listen(
        LinkDirection.toListener,
        lifetime: const Duration(milliseconds: 200),
      );
      expect(
        _failure<LinkCodeExpired>(await listener.outcome),
        isA<LinkCodeExpired>(),
      );
      final after = await _exchange(listener, payload: _bytes('x'));
      expect(_failure<LinkPeerNotReached>(after), isA<LinkPeerNotReached>());
    });

    test('a silent connection is dropped at the deadline for free', () async {
      final listener = await _listen(
        LinkDirection.toListener,
        connectionDeadline: const Duration(milliseconds: 300),
      );
      final silent = await Socket.connect(listener.address, listener.port);
      final closed = silent.drain<void>();
      await closed.timeout(const Duration(seconds: 3));
      // The attempt was not spent: the first wrong code is told two left.
      final result = await _exchange(
        listener,
        code: 'AAAAAA',
        payload: _bytes('x'),
      );
      expect(_failure<LinkWrongCode>(result).triesLeft, 2);
      await listener.close();
    });

    test('a second connection waits while one is held', () async {
      final listener = await _listen(
        LinkDirection.toListener,
        connectionDeadline: const Duration(milliseconds: 600),
      );
      final held = await Socket.connect(listener.address, listener.port);
      final clock = Stopwatch()..start();
      final result = await _exchange(listener, payload: _bytes('after'));
      expect(result, isA<Ok<Uint8List?, LinkFailure>>());
      expect(clock.elapsedMilliseconds, greaterThanOrEqualTo(500));
      expect(utf8.decode(_payload(await listener.outcome)), 'after');
      held.destroy();
    });

    test('a client that hears nothing gives up at its deadline', () async {
      final server = await ServerSocket.bind(_loopback, 0);
      server.listen((_) {});
      final result = await exchangeWithListener(
        address: _loopback,
        port: server.port,
        code: 'K7QM2X',
        direction: LinkDirection.toListener,
        payload: _bytes('x'),
        connectionDeadline: const Duration(milliseconds: 300),
      );
      expect(_failure<LinkClosed>(result), isA<LinkClosed>());
      await server.close();
    });
  });

  group('size', () {
    test('a length prefix over the ceiling ends the transfer unread', () async {
      final listener = await _listen(LinkDirection.toListener);
      final peer = await _provenPeer(listener);
      final announced = maximumPayloadBytes + tagBytes + 1;
      // Only the prefix is sent: the body that it announces never exists.
      peer.wire.write([
        announced >> 24 & 0xff,
        announced >> 16 & 0xff,
        announced >> 8 & 0xff,
        announced & 0xff,
      ]);
      expect(
        _failure<LinkPayloadTooLarge>(await listener.outcome),
        isA<LinkPayloadTooLarge>(),
      );
      peer.wire.destroy();
    });

    test('a prefix shorter than a tag is noise', () async {
      final listener = await _listen(LinkDirection.toListener);
      final peer = await _provenPeer(listener);
      peer.wire.write([0, 0, 0, 3, 1, 2, 3]);
      await Future<void>.delayed(const Duration(milliseconds: 200));
      peer.wire.destroy();
      // Still listening: a good transfer after it lands.
      await _exchange(listener, payload: _bytes('fine'));
      expect(utf8.decode(_payload(await listener.outcome)), 'fine');
    });

    test('a client refuses to send more than the ceiling', () async {
      final listener = await _listen(LinkDirection.toListener);
      final result = await _exchange(
        listener,
        payload: Uint8List(maximumPayloadBytes + 1),
      );
      expect(_failure<LinkPayloadTooLarge>(result), isA<LinkPayloadTooLarge>());
      await listener.close();
    });

    test('a listener refuses to be given more than the ceiling', () async {
      expect(
        () => _listen(
          LinkDirection.fromListener,
          outgoing: Uint8List(maximumPayloadBytes + 1),
        ),
        throwsArgumentError,
      );
    });
  });

  group('closing', () {
    test('a closed listener ends in closed', () async {
      final listener = await _listen(LinkDirection.toListener);
      await listener.close();
      expect(_failure<LinkClosed>(await listener.outcome), isA<LinkClosed>());
    });

    test('a client with a refused connection did not reach the peer', () async {
      final server = await ServerSocket.bind(_loopback, 0);
      final port = server.port;
      await server.close();
      final result = await exchangeWithListener(
        address: _loopback,
        port: port,
        code: 'K7QM2X',
        direction: LinkDirection.toListener,
        payload: _bytes('x'),
      );
      expect(_failure<LinkPeerNotReached>(result), isA<LinkPeerNotReached>());
    });

    test('a listener never binds the unspecified address', () {
      expect(
        () => LinkListener.bind(
          address: InternetAddress.anyIPv4,
          direction: LinkDirection.toListener,
        ),
        throwsArgumentError,
      );
      expect(
        () => LinkListener.bind(
          address: InternetAddress.anyIPv6,
          direction: LinkDirection.toListener,
        ),
        throwsArgumentError,
      );
    });

    test('a payload is given exactly when the sender is the client', () {
      expect(
        () => exchangeWithListener(
          address: _loopback,
          port: 1,
          code: 'K7QM2X',
          direction: LinkDirection.toListener,
        ),
        throwsArgumentError,
      );
    });
  });
}
