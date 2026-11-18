// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';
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

import '../../../support/results.dart';

final _loopback = InternetAddress.loopbackIPv4;

/// The tests reach their listener on loopback, which production refuses.
bool _anyAddress(InternetAddress address) => true;

Uint8List _bytes(String text) => Uint8List.fromList(utf8.encode(text));

Future<LinkListener> _listen(
  LinkDirection direction, {
  Uint8List? outgoing,
  Duration lifetime = const Duration(seconds: 30),
  Duration shareDeadline = const Duration(seconds: 5),
  Duration tagDeadline = const Duration(seconds: 5),
  Duration connectionDeadline = const Duration(seconds: 5),
  Duration transferDeadline = const Duration(seconds: 30),
  String? code,
}) => LinkListener.bind(
  address: _loopback,
  direction: direction,
  outgoing: outgoing,
  lifetime: lifetime,
  shareDeadline: shareDeadline,
  tagDeadline: tagDeadline,
  connectionDeadline: connectionDeadline,
  transferDeadline: transferDeadline,
  code: code ?? 'K7QM2X',
  random: Random(1),
  addressRule: _anyAddress,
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
  addressRule: _anyAddress,
);

Matcher _wrongCode(int triesLeft) => isA<LinkWrongCode>().having(
  (failure) => failure.triesLeft,
  'triesLeft',
  triesLeft,
);

Matcher _abortedWith<T extends LinkFailure>() => throwsA(
  isA<LinkAbort>().having((abort) => abort.failure, 'failure', isA<T>()),
);

String _text(Result<Uint8List?, LinkFailure> result) =>
    utf8.decode(valueOf(result)!);

/// A hand-driven client for what [exchangeWithListener] never does: it sends
/// its share for [code] and reads the listener's, then lets the test go on.
Future<({LinkWire wire, LinkSession? session})> _sharedPeer(
  LinkListener listener, {
  String? code,
}) async {
  final wire = LinkWire(await Socket.connect(listener.address, listener.port));
  final generator = calculateGenerator(
    passwordRelatedString: (code ?? listener.code).codeUnits,
    channelIdentifier: channelIdentifierFor(listener.direction),
    sessionId: const [],
  );
  final scalar = sampleScalar(Random(3));
  final share = await publicShare(scalar: scalar, generator: generator);
  wire.write(share);
  final responderShare = await wire.read(shareBytes);
  final session = await LinkSession.derive(
    ownScalar: scalar,
    peerShare: responderShare,
    initiatorShare: share,
    responderShare: responderShare,
  );
  return (wire: wire, session: session);
}

/// A peer that has proved the code, then lets the test write whatever it likes.
Future<LinkWire> _provenPeer(LinkListener listener) async {
  final peer = await _sharedPeer(listener);
  peer.wire.write(await peer.session!.tag(LinkKeyPurpose.initiator));
  expect((await peer.wire.read(1)).single, linkProven);
  await peer.wire.read(tagBytes);
  return peer.wire;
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
      expect(valueOf(sent), isNull);
      expect(
        _text(await listener.outcome),
        'vless://made-up@example.invalid:443#one',
      );
    });

    test('a report comes from the listener', () async {
      final listener = await _listen(
        LinkDirection.fromListener,
        outgoing: _bytes('report body'),
      );
      expect(_text(await _exchange(listener)), 'report body');
      expect(valueOf(await listener.outcome), isNull);
    });

    test('an empty payload is a payload', () async {
      final listener = await _listen(LinkDirection.toListener);
      await _exchange(listener, payload: Uint8List(0));
      expect(valueOf(await listener.outcome), isEmpty);
    });

    test(
      'a payload of the ceiling passes',
      () async {
        final listener = await _listen(LinkDirection.toListener);
        await _exchange(listener, payload: Uint8List(maximumPayloadBytes));
        expect(valueOf(await listener.outcome), hasLength(maximumPayloadBytes));
      },
      timeout: const Timeout(Duration(seconds: 120)),
    );

    test('the listener is closed after its one transfer', () async {
      final listener = await _listen(LinkDirection.toListener);
      await _exchange(listener, payload: _bytes('a'));
      await listener.outcome;
      final again = await _exchange(listener, payload: _bytes('b'));
      expect(failureOf(again), isA<LinkPeerNotReached>());
    });

    test('the caller keeps its own payload after a send', () async {
      final report = _bytes('report body');
      final listener = await _listen(
        LinkDirection.fromListener,
        outgoing: report,
      );
      await _exchange(listener);
      await listener.outcome;
      expect(utf8.decode(report), 'report body');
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
        expect(failureOf(result), _wrongCode(left));
      }
      await listener.close();
    });

    test('the third failure closes the listener', () async {
      final listener = await _listen(LinkDirection.toListener);
      Result<Uint8List?, LinkFailure>? last;
      for (var attempt = 0; attempt < 3; attempt++) {
        last = await _exchange(listener, code: 'AAAAAA', payload: _bytes('x'));
      }
      expect(failureOf(last!), _wrongCode(0));
      expect(failureOf(await listener.outcome), isA<LinkAttemptsExhausted>());
      final after = await _exchange(listener, payload: _bytes('x'));
      expect(failureOf(after), isA<LinkPeerNotReached>());
    });

    test('the third refusal settles the listener before it is told', () async {
      final listener = await _listen(LinkDirection.toListener);
      var settled = false;
      unawaited(listener.outcome.then((_) => settled = true));
      for (var attempt = 0; attempt < 2; attempt++) {
        await _exchange(listener, code: 'AAAAAA', payload: _bytes('x'));
        expect(settled, isFalse);
      }
      await _exchange(listener, code: 'AAAAAA', payload: _bytes('x'));
      expect(settled, isTrue);
    });

    test('a refusal is never a zero status', () async {
      final listener = await _listen(LinkDirection.toListener);
      for (var attempt = 0; attempt < 3; attempt++) {
        final peer = await _sharedPeer(listener, code: 'AAAAAA');
        peer.wire.write(Uint8List(tagBytes));
        expect(
          (await peer.wire.read(1)).single,
          refusalStatus(linkAttemptLimit - 1 - attempt),
        );
        peer.wire.destroy();
      }
    });

    test('the right code after a wrong one still works', () async {
      final listener = await _listen(LinkDirection.toListener);
      await _exchange(listener, code: 'AAAAAA', payload: _bytes('x'));
      await _exchange(listener, payload: _bytes('kept'));
      expect(_text(await listener.outcome), 'kept');
    });

    test('a share of low order is a failed attempt', () async {
      final listener = await _listen(LinkDirection.toListener);
      final wire = LinkWire(
        await Socket.connect(listener.address, listener.port),
      );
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
      expect(failureOf(result), _wrongCode(2));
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
      expect(failureOf(result), _wrongCode(2));
      await listener.close();
    });
  });

  group('time', () {
    test('the listener expires', () async {
      final listener = await _listen(
        LinkDirection.toListener,
        lifetime: const Duration(milliseconds: 200),
      );
      expect(failureOf(await listener.outcome), isA<LinkCodeExpired>());
      final after = await _exchange(listener, payload: _bytes('x'));
      expect(failureOf(after), isA<LinkPeerNotReached>());
    });

    test('a silent connection is dropped at the deadline for free', () async {
      final listener = await _listen(
        LinkDirection.toListener,
        shareDeadline: const Duration(milliseconds: 300),
      );
      final silent = await Socket.connect(listener.address, listener.port);
      await silent.drain<void>().timeout(const Duration(seconds: 3));
      // The attempt was not spent: the first wrong code is told two left.
      final result = await _exchange(
        listener,
        code: 'AAAAAA',
        payload: _bytes('x'),
      );
      expect(failureOf(result), _wrongCode(2));
      await listener.close();
    });

    test('a second connection waits while one is held', () async {
      final listener = await _listen(
        LinkDirection.toListener,
        shareDeadline: const Duration(milliseconds: 600),
      );
      final held = await Socket.connect(listener.address, listener.port);
      final clock = Stopwatch()..start();
      final result = await _exchange(listener, payload: _bytes('after'));
      expect(valueOf(result), isNull);
      expect(clock.elapsedMilliseconds, greaterThanOrEqualTo(500));
      expect(_text(await listener.outcome), 'after');
      held.destroy();
    });

    test('silent connections ahead do not make the right code fail', () async {
      final listener = await _listen(
        LinkDirection.toListener,
        shareDeadline: const Duration(milliseconds: 200),
        connectionDeadline: const Duration(milliseconds: 200),
      );
      final silent = [
        await Socket.connect(listener.address, listener.port),
        await Socket.connect(listener.address, listener.port),
      ];
      final result = await _exchange(
        listener,
        payload: _bytes('through'),
        connectionDeadline: const Duration(milliseconds: 200),
      );
      expect(valueOf(result), isNull);
      expect(_text(await listener.outcome), 'through');
      for (final socket in silent) {
        socket.destroy();
      }
    });

    test('a share and then silence holds the listener for the tag deadline '
        'and no longer', () async {
      final listener = await _listen(
        LinkDirection.toListener,
        tagDeadline: const Duration(milliseconds: 200),
        connectionDeadline: const Duration(seconds: 20),
      );
      final stalled = [
        await _sharedPeer(listener),
        await _sharedPeer(listener),
        await _sharedPeer(listener),
      ];
      final clock = Stopwatch()..start();
      final result = await _exchange(listener, payload: _bytes('through'));
      expect(valueOf(result), isNull);
      expect(clock.elapsedMilliseconds, lessThan(3000));
      expect(_text(await listener.outcome), 'through');
      for (final peer in stalled) {
        peer.wire.destroy();
      }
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
        queueDeadline: const Duration(milliseconds: 300),
        addressRule: _anyAddress,
      );
      expect(failureOf(result), isA<LinkClosed>());
      await server.close();
    });

    test('a transfer that stalls is dropped and settles nothing', () async {
      final listener = await _listen(
        LinkDirection.toListener,
        transferDeadline: const Duration(milliseconds: 150),
      );
      var settled = false;
      unawaited(listener.outcome.then((_) => settled = true));
      final wire = await _provenPeer(listener);
      // A prefix and a part of the body it announces, then silence.
      wire.write([...encodeLength(2000), ...Uint8List(100)]);
      await Future<void>.delayed(const Duration(milliseconds: 500));
      expect(settled, isFalse);
      wire.destroy();
      await _exchange(listener, payload: _bytes('after'));
      expect(_text(await listener.outcome), 'after');
    });
  });

  group('size', () {
    test('a length prefix over the ceiling ends the transfer unread', () async {
      final listener = await _listen(LinkDirection.toListener);
      final wire = await _provenPeer(listener);
      // Only the prefix is sent: the body that it announces never exists.
      wire.write(encodeLength(maximumPayloadBytes + tagBytes + 1));
      expect(failureOf(await listener.outcome), isA<LinkPayloadTooLarge>());
      wire.destroy();
    });

    test('a prefix shorter than a tag is noise', () async {
      final listener = await _listen(LinkDirection.toListener);
      final wire = await _provenPeer(listener);
      wire.write([...encodeLength(3), 1, 2, 3]);
      await Future<void>.delayed(const Duration(milliseconds: 200));
      wire.destroy();
      // Still listening: a good transfer after it lands.
      await _exchange(listener, payload: _bytes('fine'));
      expect(_text(await listener.outcome), 'fine');
    });

    test('a client refuses to send more than the ceiling', () async {
      final listener = await _listen(LinkDirection.toListener);
      final result = await _exchange(
        listener,
        payload: Uint8List(maximumPayloadBytes + 1),
      );
      expect(failureOf(result), isA<LinkPayloadTooLarge>());
      await listener.close();
    });

    test('a listener refuses to be given more than the ceiling', () async {
      await expectLater(
        _listen(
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
      expect(failureOf(await listener.outcome), isA<LinkClosed>());
    });

    test('closing cuts a proven peer', () async {
      final listener = await _listen(LinkDirection.toListener);
      final wire = await _provenPeer(listener);
      await listener.close();
      await expectLater(wire.read(1), _abortedWith<LinkClosed>());
      wire.destroy();
    });

    test('expiry settles a listener whose proven peer is silent', () async {
      final listener = await _listen(
        LinkDirection.fromListener,
        outgoing: _bytes('report'),
        lifetime: const Duration(milliseconds: 400),
      );
      final wire = await _provenPeer(listener);
      expect(failureOf(await listener.outcome), isA<LinkCodeExpired>());
      wire.destroy();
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
        addressRule: _anyAddress,
      );
      expect(failureOf(result), isA<LinkPeerNotReached>());
    });
  });

  group('a session that has been wiped', () {
    test('derives no key', () async {
      final generator = calculateGenerator(
        passwordRelatedString: 'K7QM2X'.codeUnits,
        channelIdentifier: channelIdentifierFor(LinkDirection.toListener),
        sessionId: const [],
      );
      final scalarA = sampleScalar(Random(11));
      final scalarB = sampleScalar(Random(12));
      final shareA = await publicShare(scalar: scalarA, generator: generator);
      final shareB = await publicShare(scalar: scalarB, generator: generator);
      final session =
          (await LinkSession.derive(
            ownScalar: scalarA,
            peerShare: shareB,
            initiatorShare: shareA,
            responderShare: shareB,
          ))!;
      expect(await session.tag(LinkKeyPurpose.receipt), hasLength(tagBytes));
      session.wipe();
      await expectLater(
        session.tag(LinkKeyPurpose.receipt),
        _abortedWith<LinkClosed>(),
      );
      await expectLater(
        session.sealFrame(_bytes('x')),
        _abortedWith<LinkClosed>(),
      );
    });
  });

  group('untrusted addresses and secrets in errors', () {
    test('a client connects to nothing but a private IPv4 address', () async {
      var connects = 0;
      Future<Socket> counting(
        dynamic host,
        int port, {
        dynamic sourceAddress,
        int sourcePort = 0,
        Duration? timeout,
      }) {
        connects++;
        throw const SocketException('not expected');
      }

      for (final address in [
        '8.8.8.8',
        '169.254.10.20',
        '100.64.1.2',
        '127.0.0.1',
        '0.0.0.0',
        '::1',
        '::ffff:192.168.1.5',
      ]) {
        final result = await exchangeWithListener(
          address: InternetAddress(address),
          port: 9,
          code: 'K7QM2X',
          direction: LinkDirection.toListener,
          payload: _bytes('x'),
          connect: counting,
        );
        expect(failureOf(result), isA<LinkPeerNotReached>(), reason: address);
      }
      expect(connects, 0);
      // A private address does reach the connector.
      await exchangeWithListener(
        address: InternetAddress('192.168.1.5'),
        port: 9,
        code: 'K7QM2X',
        direction: LinkDirection.toListener,
        payload: _bytes('x'),
        connect: counting,
      );
      expect(connects, 1);
    });

    test('a listener refuses public, loopback and mapped addresses', () async {
      for (final address in [
        '::ffff:0.0.0.0',
        '::',
        '8.8.8.8',
        '0.0.0.0',
        '127.0.0.1',
      ]) {
        await expectLater(
          LinkListener.bind(
            address: InternetAddress(address),
            direction: LinkDirection.toListener,
          ),
          throwsArgumentError,
          reason: address,
        );
      }
    });

    test('an error never carries the code or the payload', () {
      Matcher withoutText(String text) => throwsA(
        isA<ArgumentError>().having(
          (error) => error.toString(),
          'text',
          isNot(contains(text)),
        ),
      );
      expect(
        () => exchangeWithListener(
          address: _loopback,
          port: 1,
          code: 'secret-code-text',
          direction: LinkDirection.toListener,
          payload: _bytes('x'),
        ),
        withoutText('secret-code-text'),
      );
      expect(
        () => exchangeWithListener(
          address: _loopback,
          port: 1,
          code: 'K7QM2X',
          direction: LinkDirection.fromListener,
          payload: _bytes('vless://made-up-secret'),
        ),
        withoutText('made-up-secret'),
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
