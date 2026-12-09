// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/result.dart';
import 'package:glitch/data/net/device_link/cpace.dart';
import 'package:glitch/data/net/device_link/link_channel.dart';
import 'package:glitch/data/net/device_link/link_address.dart';
import 'package:glitch/data/net/device_link/link_client.dart';
import 'package:glitch/data/net/device_link/link_code.dart';
import 'package:glitch/data/net/device_link/link_direction.dart';
import 'package:glitch/data/net/device_link/link_failure.dart';
import 'package:glitch/data/net/device_link/link_isolate.dart';
import 'package:glitch/data/net/device_link/link_listener.dart';
import 'package:glitch/data/net/device_link/link_name.dart';
import 'package:glitch/data/sources/payload_limit.dart';

import '../../../support/link_addresses.dart';
import '../../../support/results.dart';

final _loopback = InternetAddress.loopbackIPv4;

const _tvName = 'Test lounge TV';
const _phoneName = 'Test handset';

Uint8List _bytes(String text) => Uint8List.fromList(utf8.encode(text));

// The first of [addresses] a listener binds: an adapter that is down holds an
// address it cannot bind.
Future<LinkListener<LinkReceived>?> _listenOnOwn(
  Iterable<InternetAddress> addresses,
) async {
  for (final address in addresses) {
    final opened = await LinkListener.receive(
      address: address,
      ownName: _tvName,
      code: 'K7QM2X',
      random: Random(1),
    );
    if (opened case Ok(:final value)) return value;
  }
  return null;
}

Future<Uint8List> _report(String text) async => _bytes(text);

Future<LinkListener<LinkReceived>> _receiver({
  Duration lifetime = const Duration(seconds: 30),
  Duration shareDeadline = const Duration(seconds: 5),
  Duration tagDeadline = const Duration(seconds: 5),
  Duration connectionDeadline = const Duration(seconds: 5),
  Duration transferDeadline = const Duration(seconds: 30),
  Duration maximumPausedTime = const Duration(minutes: 10),
}) async => valueOf(
  await LinkListener.receive(
    address: _loopback,
    ownName: _tvName,
    lifetime: lifetime,
    shareDeadline: shareDeadline,
    tagDeadline: tagDeadline,
    connectionDeadline: connectionDeadline,
    transferDeadline: transferDeadline,
    maximumPausedTime: maximumPausedTime,
    code: 'K7QM2X',
    random: Random(1),
    addressRule: anyLinkAddress,
  ),
);

Future<LinkListener<LinkSent>> _sender(
  LinkOutgoing outgoing, {
  Duration lifetime = const Duration(seconds: 30),
  Duration transferDeadline = const Duration(seconds: 30),
}) async => valueOf(
  await LinkListener.send(
    address: _loopback,
    ownName: _tvName,
    outgoing: outgoing,
    lifetime: lifetime,
    transferDeadline: transferDeadline,
    code: 'K7QM2X',
    random: Random(1),
    addressRule: anyLinkAddress,
  ),
);

Future<Result<LinkSendConnection, LinkFailure>> _openToSend(
  LinkListener<Object> listener, {
  String? code,
  Duration connectionDeadline = const Duration(seconds: 5),
  Duration queueDeadline = const Duration(seconds: 5),
}) => openLinkToSend(
  address: listener.address,
  port: listener.port,
  code: code ?? listener.code,
  ownName: _phoneName,
  queueDeadline: queueDeadline,
  connectionDeadline: connectionDeadline,
  random: Random(2),
  addressRule: anyLinkAddress,
  ownAddresses: noOwnAddresses,
);

Future<Result<LinkReceiveConnection, LinkFailure>> _openToReceive(
  LinkListener<Object> listener, {
  String? code,
}) => openLinkToReceive(
  address: listener.address,
  port: listener.port,
  code: code ?? listener.code,
  ownName: _phoneName,
  random: Random(2),
  addressRule: anyLinkAddress,
  ownAddresses: noOwnAddresses,
);

Future<Result<void, LinkFailure>> _send(
  LinkListener<Object> listener,
  Uint8List payload, {
  String? code,
}) async {
  final opened = await _openToSend(listener, code: code);
  if (opened case Err(:final failure)) return Err(failure);
  return valueOf(opened).send(payload);
}

Future<Result<Uint8List, LinkFailure>> _receive(
  LinkListener<Object> listener,
) async {
  final opened = await _openToReceive(listener);
  if (opened case Err(:final failure)) return Err(failure);
  return valueOf(opened).receive();
}

/// A socket whose stream fails on demand, as one a reset leaves.
class _BrokenSocket extends Stream<Uint8List> implements Socket {
  final _chunks = StreamController<Uint8List>();
  final _done = Completer<void>();

  // A socket error completes done as well as the stream.
  void breakStream() {
    const error = SocketException('reset');
    _chunks.addError(error);
    if (!_done.isCompleted) _done.completeError(error);
  }

  @override
  Future<void> get done => _done.future;

  @override
  StreamSubscription<Uint8List> listen(
    void Function(Uint8List event)? onData, {
    Function? onError,
    void Function()? onDone,
    bool? cancelOnError,
  }) => _chunks.stream.listen(
    onData,
    onError: onError,
    onDone: onDone,
    cancelOnError: cancelOnError,
  );

  @override
  void destroy() {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Matcher _wrongCode(int triesLeft) => isA<LinkWrongCode>().having(
  (failure) => failure.triesLeft,
  'triesLeft',
  triesLeft,
);

Matcher _throwsFailure<T extends LinkFailure>() => throwsA(isA<T>());

String _text(Uint8List bytes) => utf8.decode(bytes);

/// A hand-driven client for what the client never does: it sends its share
/// for [code] and reads the listener's, then lets the test go on.
Future<({LinkWire wire, LinkSession? session})> _sharedPeer(
  LinkListener<Object> listener, {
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
    compute: runLinkComputation,
  );
  return (wire: wire, session: session);
}

/// A peer that has proved the code, but not yet named itself.
Future<({LinkWire wire, LinkSession session})> _provenUnnamedPeer(
  LinkListener<Object> listener,
) async {
  final peer = await _sharedPeer(listener);
  final session = peer.session!;
  peer.wire.write(await session.tag(LinkKeyPurpose.initiator));
  expect((await peer.wire.read(1)).single, linkProven);
  await peer.wire.read(tagBytes);
  expect(
    await readLinkName(peer.wire, session, LinkKeyPurpose.responderName),
    _tvName,
  );
  return (wire: peer.wire, session: session);
}

/// A peer that has proved the code and been named, then lets the test write
/// whatever it likes.
Future<({LinkWire wire, LinkSession session})> _provenPeer(
  LinkListener<Object> listener,
) async {
  final peer = await _provenUnnamedPeer(listener);
  await sendLinkName(
    peer.wire,
    peer.session,
    LinkKeyPurpose.initiatorName,
    _phoneName,
  );
  return peer;
}

/// SO_RCVBUF. Linux and Android number it 8; Windows and macOS number it
/// 0x1002.
int get _receiveBufferOption =>
    Platform.isLinux || Platform.isAndroid ? 8 : 0x1002;

/// Small enough that [_windowFillingPayload] cannot leave the send buffer
/// while the peer is not reading.
void _limitReceiveBuffer(Socket socket) {
  socket.setRawOption(
    RawSocketOption.fromInt(
      RawSocketOption.levelSocket,
      _receiveBufferOption,
      4096,
    ),
  );
}

const _windowFillingPayload = 4 * 1024 * 1024;

const _transferDeadline = Duration(seconds: 12);

int _frameLength(Uint8List prefix) =>
    prefix[0] << 24 | prefix[1] << 16 | prefix[2] << 8 | prefix[3];

/// Bytes of a socket the test reads by count, then stops so a later payload
/// stays unread.
final class _SocketBytes {
  _SocketBytes(this._socket) {
    _socket.done.ignore();
    _subscription = _socket.listen(
      (chunk) {
        _buffer.add(chunk);
        if (_stopOnBytes) {
          _subscription.pause();
          if (!_arrived.isCompleted) _arrived.complete();
          return;
        }
        _wake();
      },
      onError: (Object _) {
        _ended = true;
        _wake();
      },
      onDone: () {
        _ended = true;
        _wake();
      },
    );
  }

  final Socket _socket;
  final _buffer = BytesBuilder(copy: false);
  final _arrived = Completer<void>();
  late final StreamSubscription<Uint8List> _subscription;
  Completer<void>? _waiting;
  var _ended = false;
  var _stopOnBytes = false;

  Future<void> get bytesArrived => _arrived.future;

  /// Further bytes are the payload. Stop after the next one so the sender's
  /// window stays full.
  void stopReadingOnceBytesArrive() {
    _stopOnBytes = true;
    if (_buffer.isNotEmpty && !_arrived.isCompleted) {
      _subscription.pause();
      _arrived.complete();
    }
  }

  void _wake() {
    final waiting = _waiting;
    _waiting = null;
    if (waiting != null && !waiting.isCompleted) waiting.complete();
  }

  Future<Uint8List> read(int count) async {
    while (_buffer.length < count) {
      if (_ended) throw const LinkClosed();
      final waiting = _waiting ??= Completer<void>();
      await waiting.future;
    }
    final all = _buffer.takeBytes();
    if (all.length > count) {
      _buffer.add(Uint8List.sublistView(all, count));
    }
    return Uint8List.fromList(Uint8List.sublistView(all, 0, count));
  }

  Future<void> _readFrame() async {
    final prefix = await read(lengthPrefixBytes);
    await read(_frameLength(prefix));
  }

  void add(List<int> bytes) => _socket.add(bytes);

  Future<void> close() => _socket.close();

  void destroy() => _socket.destroy();
}

/// The listener's half of a handshake. Returns once the phone is named, and
/// stops reading when the payload starts.
Future<_SocketBytes> _answerUntilPayload({
  required ServerSocket server,
  required String code,
}) async {
  final socket = await server.first;
  _limitReceiveBuffer(socket);
  final incoming = _SocketBytes(socket);
  final generator = calculateGenerator(
    passwordRelatedString: code.codeUnits,
    channelIdentifier: channelIdentifierFor(LinkDirection.toListener),
    sessionId: const [],
  );
  final scalar = sampleScalar(Random(4));
  try {
    final initiatorShare = await incoming.read(shareBytes);
    final responderShare = await publicShare(
      scalar: scalar,
      generator: generator,
    );
    socket.add(responderShare);
    final session = await LinkSession.derive(
      ownScalar: scalar,
      peerShare: initiatorShare,
      initiatorShare: initiatorShare,
      responderShare: responderShare,
      compute: runLinkComputation,
    );
    if (session == null) throw const LinkClosed();
    try {
      final initiatorTag = await incoming.read(tagBytes);
      if (!await session.verifyTag(LinkKeyPurpose.initiator, initiatorTag)) {
        throw const LinkClosed();
      }
      socket.add([linkProven, ...await session.tag(LinkKeyPurpose.responder)]);
      socket.add(
        await session.sealFrame(
          LinkKeyPurpose.responderName,
          Uint8List.fromList(utf8.encode(_tvName)),
          limit: maximumNameBytes,
        ),
      );
      await incoming._readFrame();
      incoming.stopReadingOnceBytesArrive();
      return incoming;
    } finally {
      session.wipe();
    }
  } finally {
    scalar.fillRange(0, scalar.length, 0);
    generator.fillRange(0, generator.length, 0);
  }
}

/// The phone's half of a handshake with a listener that will send. The session
/// is still live, for the request that asks for the payload.
Future<({_SocketBytes bytes, LinkSession session})> _openUntilRequest({
  required InternetAddress address,
  required int port,
  required String code,
}) async {
  final socket = await Socket.connect(address, port);
  _limitReceiveBuffer(socket);
  final incoming = _SocketBytes(socket);
  final generator = calculateGenerator(
    passwordRelatedString: code.codeUnits,
    channelIdentifier: channelIdentifierFor(LinkDirection.fromListener),
    sessionId: const [],
  );
  final scalar = sampleScalar(Random(5));
  try {
    final share = await publicShare(scalar: scalar, generator: generator);
    socket.add(share);
    final responderShare = await incoming.read(shareBytes);
    final session = await LinkSession.derive(
      ownScalar: scalar,
      peerShare: responderShare,
      initiatorShare: share,
      responderShare: responderShare,
      compute: runLinkComputation,
    );
    if (session == null) throw const LinkClosed();
    try {
      socket.add(await session.tag(LinkKeyPurpose.initiator));
      final status = (await incoming.read(1)).single;
      if (status != linkProven) throw const LinkClosed();
      if (!await session.verifyTag(
        LinkKeyPurpose.responder,
        await incoming.read(tagBytes),
      )) {
        throw const LinkClosed();
      }
      socket.add(
        await session.sealFrame(
          LinkKeyPurpose.initiatorName,
          Uint8List.fromList(utf8.encode(_phoneName)),
          limit: maximumNameBytes,
        ),
      );
      await incoming._readFrame();
      return (bytes: incoming, session: session);
    } on Object {
      session.wipe();
      rethrow;
    }
  } finally {
    scalar.fillRange(0, scalar.length, 0);
    generator.fillRange(0, generator.length, 0);
  }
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

  group('a connection, then one payload each way', () {
    test('both ends name each other before anything is chosen', () async {
      final listener = await _receiver();
      final names = <String?>[];
      listener.peerNames.listen(names.add);
      final opened = valueOf(await _openToSend(listener));
      expect(opened.peerName, _tvName);
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(names, [_phoneName]);
      await opened.close();
    });

    test('a config goes to the listener', () async {
      final listener = await _receiver();
      final sent = await _send(
        listener,
        _bytes('vless://made-up@example.invalid:443#one'),
        code: 'k7q-m2x',
      );
      expect(sent, isA<Ok<void, LinkFailure>>());
      final received = valueOf(await listener.outcome);
      expect(
        _text(received.payload),
        'vless://made-up@example.invalid:443#one',
      );
      expect(received.peerName, _phoneName);
    });

    test('a report comes from the listener', () async {
      final listener = await _sender(() => _report('report body'));
      expect(_text(valueOf(await _receive(listener))), 'report body');
      expect(valueOf(await listener.outcome).peerName, _phoneName);
    });

    test('the listener asks for its payload when the peer wants it', () async {
      var current = 'before';
      var asked = 0;
      final listener = await _sender(() async {
        asked++;
        return _bytes(current);
      });
      final opened = valueOf(await _openToReceive(listener));
      current = 'after the switch';
      await Future<void>.delayed(const Duration(milliseconds: 100));
      expect(asked, 0);
      expect(_text(valueOf(await opened.receive())), 'after the switch');
      expect(asked, 1);
    });

    test('an empty payload is a payload', () async {
      final listener = await _receiver();
      await _send(listener, Uint8List(0));
      expect(valueOf(await listener.outcome).payload, isEmpty);
    });

    test(
      'a payload of the ceiling passes',
      () async {
        final listener = await _receiver();
        await _send(listener, Uint8List(maximumPayloadBytes));
        expect(
          valueOf(await listener.outcome).payload,
          hasLength(maximumPayloadBytes),
        );
      },
      timeout: const Timeout(Duration(seconds: 120)),
    );

    test('the listener is closed after its one transfer', () async {
      final listener = await _receiver();
      await _send(listener, _bytes('a'));
      await listener.outcome;
      final again = await _send(listener, _bytes('b'));
      expect(failureOf(again), isA<LinkPeerNotReached>());
    });

    test('a connection carries one transfer', () async {
      final listener = await _receiver();
      final opened = valueOf(await _openToSend(listener));
      expect(await opened.send(_bytes('once')), isA<Ok<void, LinkFailure>>());
      expect(failureOf(await opened.send(_bytes('twice'))), isA<LinkClosed>());
      expect(_text(valueOf(await listener.outcome).payload), 'once');
    });

    test('the caller keeps its own payload after a send', () async {
      final report = _bytes('report body');
      final listener = await _sender(() async => report);
      await _receive(listener);
      await listener.outcome;
      expect(utf8.decode(report), 'report body');
    });
  });

  group('closing the connection', () {
    test('before a send delivers nothing and the listener goes on', () async {
      final listener = await _receiver();
      final names = <String?>[];
      listener.peerNames.listen(names.add);
      final opened = valueOf(await _openToSend(listener));
      await opened.close();
      expect(failureOf(await opened.send(_bytes('x'))), isA<LinkClosed>());
      await Future<void>.delayed(const Duration(milliseconds: 100));
      var settled = false;
      unawaited(listener.outcome.then((_) => settled = true));
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(settled, isFalse);
      expect(names, [_phoneName, null]);
      // The listener still takes a transfer.
      await _send(listener, _bytes('later'));
      expect(_text(valueOf(await listener.outcome).payload), 'later');
    });

    test('before a receive never asks for the payload', () async {
      var asked = 0;
      final listener = await _sender(() async {
        asked++;
        return _bytes('x');
      });
      final opened = valueOf(await _openToReceive(listener));
      await opened.close();
      expect(failureOf(await opened.receive()), isA<LinkClosed>());
      await Future<void>.delayed(const Duration(milliseconds: 100));
      expect(asked, 0);
      await listener.close();
    });

    test('the listener, once closed, never builds the payload', () async {
      var asked = 0;
      var gated = false;
      final release = Completer<void>();
      // Once a peer is named, every step of the listener waits for [release].
      Future<Computed> gate<Computed>(
        FutureOr<Computed> Function() computation,
      ) async {
        if (gated) await release.future;
        return runLinkComputation(computation);
      }

      final listener = valueOf(
        await LinkListener.send(
          address: _loopback,
          ownName: _tvName,
          outgoing: () async {
            asked++;
            return _bytes('x');
          },
          code: 'K7QM2X',
          random: Random(1),
          addressRule: anyLinkAddress,
          compute: gate,
        ),
      );
      final opened = valueOf(await _openToReceive(listener));
      await Future<void>.delayed(const Duration(milliseconds: 100));
      gated = true;
      final pending = opened.receive();
      await Future<void>.delayed(const Duration(milliseconds: 200));

      await listener.close();
      release.complete();
      await pending;
      await Future<void>.delayed(const Duration(milliseconds: 100));

      expect(asked, 0);
    });

    test('during a receive sends no receipt and settles nothing', () async {
      final asked = Completer<void>();
      final release = Completer<void>();
      final listener = await _sender(() async {
        asked.complete();
        await release.future;
        return _bytes('x');
      });
      final opened = valueOf(await _openToReceive(listener));
      final pending = opened.receive();
      await asked.future;
      await opened.close();
      release.complete();
      expect(failureOf(await pending), isA<LinkClosed>());
      var settled = false;
      unawaited(listener.outcome.then((_) => settled = true));
      await Future<void>.delayed(const Duration(milliseconds: 150));
      expect(settled, isFalse);
      await listener.close();
    });

    test('a connection is a no-op to close twice', () async {
      final listener = await _receiver();
      final opened = valueOf(await _openToSend(listener));
      await opened.close();
      await opened.close();
      await listener.close();
    });

    test('a closed listener ends in closed', () async {
      final listener = await _receiver();
      await listener.close();
      expect(failureOf(await listener.outcome), isA<LinkClosed>());
    });

    test('a listener that ends after both are named is a link lost', () async {
      final listener = await _receiver();
      final opened = valueOf(await _openToSend(listener));
      await listener.close();
      expect(failureOf(await opened.send(_bytes('x'))), isA<LinkClosed>());
    });

    test('a transfer that outlasts its deadline is a link lost', () async {
      final listener = await _sender(() => Completer<Uint8List>().future);
      final opened = valueOf(
        await openLinkToReceive(
          address: listener.address,
          port: listener.port,
          code: listener.code,
          ownName: _phoneName,
          transferDeadline: const Duration(milliseconds: 300),
          random: Random(2),
          addressRule: anyLinkAddress,
          ownAddresses: noOwnAddresses,
        ),
      );
      expect(failureOf(await opened.receive()), isA<LinkClosed>());
      await listener.close();
    });

    test(
      'a connection the person closed is not a code that has expired',
      () async {
        final listener = await _receiver();
        final opened = valueOf(await _openToSend(listener));
        await opened.close();
        expect(failureOf(await opened.send(_bytes('x'))), isA<LinkClosed>());
        await listener.close();
      },
    );

    test('a listener that ends is told to the connection at once, as a '
        'code that has expired', () async {
      final listener = await _receiver();
      final opened = valueOf(await _openToSend(listener));
      final ended = opened.endedBeforeTransfer;
      await listener.close();
      expect(
        await ended.timeout(const Duration(seconds: 2)),
        isA<LinkCodeExpired>(),
      );
    });

    group('an idle wire', () {
      Future<({LinkWire wire, Socket peer})> idlePair() async {
        final server = await ServerSocket.bind(_loopback, 0);
        final accepted = server.first;
        final wire = LinkWire(await Socket.connect(_loopback, server.port));
        final peer = await accepted;
        await server.close();
        wire.watchForPeerEnd();
        return (wire: wire, peer: peer);
      }

      test('a clean end of the stream is a code that has expired', () async {
        final pair = await idlePair();
        await pair.peer.close();
        expect(
          await pair.wire.peerEnded.timeout(const Duration(seconds: 2)),
          isA<LinkCodeExpired>(),
        );
        pair.wire.destroy();
      });

      test('a byte out of turn is a link lost', () async {
        final pair = await idlePair();
        pair.peer.add([1]);
        await pair.peer.flush();
        expect(
          await pair.wire.peerEnded.timeout(const Duration(seconds: 2)),
          isA<LinkClosed>(),
        );
        pair.peer.destroy();
      });

      test('a socket error is a link lost', () async {
        final socket = _BrokenSocket();
        final wire = LinkWire(socket)..watchForPeerEnd();
        socket.breakStream();
        expect(
          await wire.peerEnded.timeout(const Duration(seconds: 2)),
          isA<LinkClosed>(),
        );
        wire.destroy();
      });
    });

    test(
      'a link that a transfer ended is not reported as the listener ending',
      () async {
        final listener = await _receiver();
        final opened = valueOf(await _openToSend(listener));
        var ended = false;
        unawaited(opened.endedBeforeTransfer.then((_) => ended = true));
        await opened.send(_bytes('done'));
        await listener.outcome;
        await Future<void>.delayed(const Duration(milliseconds: 200));
        expect(ended, isFalse);
      },
    );
  });

  group('a peer that closes during a transfer', () {
    test(
      'ends the phone\'s send at once',
      () async {
        final server = await ServerSocket.bind(_loopback, 0);
        _SocketBytes? peer;
        try {
          final opening = openLinkToSend(
            address: _loopback,
            port: server.port,
            code: 'K7QM2X',
            ownName: _phoneName,
            transferDeadline: _transferDeadline,
            connectionDeadline: const Duration(seconds: 5),
            random: Random(2),
            addressRule: anyLinkAddress,
            ownAddresses: noOwnAddresses,
          );
          peer = await _answerUntilPayload(server: server, code: 'K7QM2X');
          final opened = valueOf(await opening);
          final sending = opened.send(Uint8List(_windowFillingPayload));
          await peer.bytesArrived.timeout(_transferDeadline);
          // The first bytes opened the window; leave it full, then close.
          await Future<void>.delayed(const Duration(milliseconds: 300));
          final started = Stopwatch()..start();
          await peer.close().timeout(
            const Duration(seconds: 2),
            onTimeout: () {},
          );
          expect(failureOf(await sending), isA<LinkClosed>());
          expect(started.elapsed, lessThan(const Duration(seconds: 1)));
        } finally {
          peer?.destroy();
          await server.close();
        }
      },
      timeout: const Timeout(Duration(seconds: 40)),
    );

    test(
      'ends the listener\'s send at once',
      () async {
        final payload = Uint8List(_windowFillingPayload);
        final listener = await _sender(
          () async => payload,
          transferDeadline: _transferDeadline,
        );
        final left = Completer<void>();
        listener.peerNames.listen((name) {
          if (name == null && !left.isCompleted) left.complete();
        });
        final client = await _openUntilRequest(
          address: listener.address,
          port: listener.port,
          code: listener.code,
        );
        try {
          client.bytes.add(await client.session.tag(LinkKeyPurpose.request));
          client.bytes.stopReadingOnceBytesArrive();
          await client.bytes.bytesArrived.timeout(_transferDeadline);
          // The first bytes opened the window; leave it full, then close.
          await Future<void>.delayed(const Duration(milliseconds: 300));
          final started = Stopwatch()..start();
          await client.bytes.close().timeout(
            const Duration(seconds: 2),
            onTimeout: () {},
          );
          await left.future;
          // The listener stays up; the screen is told the peer left.
          expect(started.elapsed, lessThan(const Duration(seconds: 1)));
        } finally {
          client.session.wipe();
          client.bytes.destroy();
          await listener.close();
        }
      },
      timeout: const Timeout(Duration(seconds: 40)),
    );
  });

  group('the code is tried online and three times', () {
    test('a wrong code is told with the tries left', () async {
      final listener = await _receiver();
      for (final left in [2, 1]) {
        final result = await _send(listener, _bytes('x'), code: 'AAAAAA');
        expect(failureOf(result), _wrongCode(left));
      }
      await listener.close();
    });

    test('the third failure closes the listener', () async {
      final listener = await _receiver();
      Result<void, LinkFailure>? last;
      for (var attempt = 0; attempt < 3; attempt++) {
        last = await _send(listener, _bytes('x'), code: 'AAAAAA');
      }
      expect(failureOf(last!), _wrongCode(0));
      expect(failureOf(await listener.outcome), isA<LinkAttemptsExhausted>());
      final after = await _send(listener, _bytes('x'));
      expect(failureOf(after), isA<LinkPeerNotReached>());
    });

    test('the third refusal settles the listener before it is told', () async {
      final listener = await _receiver();
      var settled = false;
      unawaited(listener.outcome.then((_) => settled = true));
      for (var attempt = 0; attempt < 2; attempt++) {
        await _send(listener, _bytes('x'), code: 'AAAAAA');
        expect(settled, isFalse);
      }
      await _send(listener, _bytes('x'), code: 'AAAAAA');
      expect(settled, isTrue);
    });

    test('a refusal is never a zero status', () async {
      final listener = await _receiver();
      for (var attempt = 0; attempt < 3; attempt++) {
        final peer = await _sharedPeer(listener, code: 'AAAAAA');
        peer.wire.write(Uint8List(tagBytes));
        final status = (await peer.wire.read(1)).single;
        expect(status, isNot(0));
        expect(triesLeftFrom(status), linkAttemptLimit - 1 - attempt);
        peer.wire.destroy();
      }
    });

    test('the right code after a wrong one still works', () async {
      final listener = await _receiver();
      await _send(listener, _bytes('x'), code: 'AAAAAA');
      await _send(listener, _bytes('kept'));
      expect(_text(valueOf(await listener.outcome).payload), 'kept');
    });

    test('a proven peer that leaves costs no attempt', () async {
      final listener = await _receiver();
      final opened = valueOf(await _openToSend(listener));
      await opened.close();
      final wrong = await _send(listener, _bytes('x'), code: 'AAAAAA');
      expect(failureOf(wrong), _wrongCode(2));
      await listener.close();
    });

    test('a share of low order is a failed attempt', () async {
      final listener = await _receiver();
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
      final listener = await _receiver();
      final result = await _openToReceive(listener);
      expect(failureOf(result), _wrongCode(2));
      await listener.close();
    });

    test('cannot make a sending listener receive', () async {
      final listener = await _sender(() => _report('secret report'));
      final result = await _openToSend(listener);
      expect(failureOf(result), _wrongCode(2));
      await listener.close();
    });
  });

  group('time', () {
    test('the listener expires', () async {
      final listener = await _receiver(
        lifetime: const Duration(milliseconds: 200),
      );
      expect(failureOf(await listener.outcome), isA<LinkCodeExpired>());
      final after = await _send(listener, _bytes('x'));
      expect(failureOf(after), isA<LinkPeerNotReached>());
    });

    test('a proven peer stops the lifetime from counting', () async {
      final listener = await _receiver(
        lifetime: const Duration(milliseconds: 400),
      );
      final opened = valueOf(await _openToSend(listener));
      await Future<void>.delayed(const Duration(milliseconds: 900));
      expect(
        await opened.send(_bytes('chosen late')),
        isA<Ok<void, LinkFailure>>(),
      );
      expect(_text(valueOf(await listener.outcome).payload), 'chosen late');
    });

    test('the lifetime resumes when a proven peer leaves', () async {
      final listener = await _receiver(
        lifetime: const Duration(milliseconds: 600),
      );
      final opened = valueOf(await _openToSend(listener));
      await Future<void>.delayed(const Duration(milliseconds: 900));
      await opened.close();
      expect(failureOf(await listener.outcome), isA<LinkCodeExpired>());
    });

    test('proven peers cannot hold the lifetime still past the cap', () async {
      final listener = await _receiver(
        maximumPausedTime: const Duration(milliseconds: 800),
      );
      final first = valueOf(await _openToSend(listener));
      await Future<void>.delayed(const Duration(milliseconds: 500));
      await first.close();
      final second = valueOf(await _openToSend(listener));
      final clock = Stopwatch()..start();
      expect(
        failureOf(await listener.outcome.timeout(const Duration(seconds: 5))),
        isA<LinkCodeExpired>(),
      );
      expect(clock.elapsedMilliseconds, lessThan(1500));
      await second.close();
    });

    test('the countdown follows the transfer while a peer is proven', () async {
      final listener = await _receiver(
        lifetime: const Duration(seconds: 10),
        transferDeadline: const Duration(seconds: 100),
      );
      final first = listener.closesAt;
      final opened = valueOf(await _openToSend(listener));
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(
        listener.closesAt.difference(first),
        greaterThan(const Duration(seconds: 80)),
      );
      await opened.close();
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(
        listener.closesAt.difference(first),
        lessThan(const Duration(seconds: 2)),
      );
      await listener.close();
    });

    test('a silent connection is dropped at the deadline for free', () async {
      final listener = await _receiver(
        shareDeadline: const Duration(milliseconds: 300),
      );
      final silent = await Socket.connect(listener.address, listener.port);
      await silent.drain<void>().timeout(const Duration(seconds: 3));
      // The attempt was not spent: the first wrong code is told two left.
      final result = await _send(listener, _bytes('x'), code: 'AAAAAA');
      expect(failureOf(result), _wrongCode(2));
      await listener.close();
    });

    test('a slow worker never spends the listener share deadline', () async {
      final listener = await _receiver(
        shareDeadline: const Duration(milliseconds: 500),
      );
      // Two 300 ms steps outlast the 500 ms share deadline.
      Future<Computed> slow<Computed>(
        FutureOr<Computed> Function() computation,
      ) async {
        await Future<void>.delayed(const Duration(milliseconds: 300));
        return computation();
      }

      final opened = await openLinkToSend(
        address: listener.address,
        port: listener.port,
        code: listener.code,
        ownName: _phoneName,
        random: Random(2),
        addressRule: anyLinkAddress,
        ownAddresses: noOwnAddresses,
        compute: slow,
      );
      final connection = valueOf(opened);
      await connection.close();
      await listener.close();
    });

    test('a connection that is held does not delay the next one', () async {
      final listener = await _receiver(
        shareDeadline: const Duration(milliseconds: 600),
      );
      final held = await Socket.connect(listener.address, listener.port);
      final clock = Stopwatch()..start();
      final result = await _send(listener, _bytes('after'));
      expect(result, isA<Ok<void, LinkFailure>>());
      expect(clock.elapsedMilliseconds, lessThan(500));
      expect(_text(valueOf(await listener.outcome).payload), 'after');
      held.destroy();
    });

    test('a connection waits for a place while every one is held', () async {
      final listener = await _receiver(
        shareDeadline: const Duration(milliseconds: 600),
      );
      final held = [
        for (var i = 0; i < linkMaximumHandshaking; i++)
          await Socket.connect(listener.address, listener.port),
      ];
      final clock = Stopwatch()..start();
      final result = await _send(listener, _bytes('after'));
      expect(result, isA<Ok<void, LinkFailure>>());
      expect(clock.elapsedMilliseconds, greaterThanOrEqualTo(500));
      expect(_text(valueOf(await listener.outcome).payload), 'after');
      for (final socket in held) {
        socket.destroy();
      }
    });

    test('silent connections ahead do not make the right code fail', () async {
      final listener = await _receiver(
        shareDeadline: const Duration(milliseconds: 200),
        connectionDeadline: const Duration(milliseconds: 200),
      );
      final silent = [
        await Socket.connect(listener.address, listener.port),
        await Socket.connect(listener.address, listener.port),
      ];
      final result = await _send(listener, _bytes('through'));
      expect(result, isA<Ok<void, LinkFailure>>());
      expect(_text(valueOf(await listener.outcome).payload), 'through');
      for (final socket in silent) {
        socket.destroy();
      }
    });

    test('a share and then silence holds the listener for the tag deadline '
        'and no longer', () async {
      final listener = await _receiver(
        tagDeadline: const Duration(milliseconds: 200),
        connectionDeadline: const Duration(seconds: 20),
      );
      final stalled = [
        await _sharedPeer(listener),
        await _sharedPeer(listener),
        await _sharedPeer(listener),
      ];
      final clock = Stopwatch()..start();
      final result = await _send(listener, _bytes('through'));
      expect(result, isA<Ok<void, LinkFailure>>());
      expect(clock.elapsedMilliseconds, lessThan(3000));
      expect(_text(valueOf(await listener.outcome).payload), 'through');
      for (final peer in stalled) {
        peer.wire.destroy();
      }
    });

    test('a proven peer that never names itself is dropped for free', () async {
      final listener = await _receiver(
        connectionDeadline: const Duration(milliseconds: 300),
      );
      final names = <String?>[];
      listener.peerNames.listen(names.add);
      final peer = await _provenUnnamedPeer(listener);
      await Future<void>.delayed(const Duration(milliseconds: 600));
      expect(names, isEmpty);
      peer.wire.destroy();
      await _send(listener, _bytes('after'));
      expect(_text(valueOf(await listener.outcome).payload), 'after');
    });

    test('a client that hears nothing gives up at its deadline', () async {
      final server = await ServerSocket.bind(_loopback, 0);
      server.listen((_) {});
      final result = await openLinkToSend(
        address: _loopback,
        port: server.port,
        code: 'K7QM2X',
        ownName: _phoneName,
        queueDeadline: const Duration(milliseconds: 300),
        addressRule: anyLinkAddress,
        ownAddresses: noOwnAddresses,
      );
      expect(failureOf(result), isA<LinkPeerNotReached>());
      await server.close();
    });

    test('a transfer that stalls is dropped and settles nothing', () async {
      final listener = await _receiver(
        transferDeadline: const Duration(milliseconds: 150),
      );
      var settled = false;
      unawaited(listener.outcome.then((_) => settled = true));
      final peer = await _provenPeer(listener);
      // A prefix and a part of the body it announces, then silence.
      peer.wire.write([...encodeLength(2000), ...Uint8List(100)]);
      await Future<void>.delayed(const Duration(milliseconds: 500));
      expect(settled, isFalse);
      peer.wire.destroy();
      await _send(listener, _bytes('after'));
      expect(_text(valueOf(await listener.outcome).payload), 'after');
    });
  });

  group('size', () {
    test('a length prefix over the ceiling ends the transfer unread', () async {
      final listener = await _receiver();
      final peer = await _provenPeer(listener);
      // Only the prefix is sent: the body that it announces never exists.
      peer.wire.write(encodeLength(maximumPayloadBytes + tagBytes + 1));
      expect(failureOf(await listener.outcome), isA<LinkPayloadTooLarge>());
      peer.wire.destroy();
    });

    test('a prefix shorter than a tag is noise', () async {
      final listener = await _receiver();
      final peer = await _provenPeer(listener);
      peer.wire.write([...encodeLength(3), 1, 2, 3]);
      await Future<void>.delayed(const Duration(milliseconds: 200));
      peer.wire.destroy();
      // Still listening: a good transfer after it lands.
      await _send(listener, _bytes('fine'));
      expect(_text(valueOf(await listener.outcome).payload), 'fine');
    });

    test('a name over its ceiling is a peer out of turn', () async {
      final listener = await _receiver();
      final peer = await _provenUnnamedPeer(listener);
      peer.wire.write(encodeLength(maximumNameBytes + tagBytes + 1));
      await Future<void>.delayed(const Duration(milliseconds: 200));
      peer.wire.destroy();
      await _send(listener, _bytes('fine'));
      expect(_text(valueOf(await listener.outcome).payload), 'fine');
    });

    test(
      'a client refuses to send more than the ceiling and stays open',
      () async {
        final listener = await _receiver();
        final opened = valueOf(await _openToSend(listener));
        final result = await opened.send(Uint8List(maximumPayloadBytes + 1));
        expect(failureOf(result), isA<LinkPayloadTooLarge>());
        expect(
          await opened.send(_bytes('smaller')),
          isA<Ok<void, LinkFailure>>(),
        );
        expect(_text(valueOf(await listener.outcome).payload), 'smaller');
      },
    );

    test('a listener refuses to send more than the ceiling', () async {
      final listener = await _sender(
        () async => Uint8List(maximumPayloadBytes + 1),
      );
      final result = await _receive(listener);
      expect(failureOf(result), isA<LinkClosed>());
      expect(failureOf(await listener.outcome), isA<LinkPayloadTooLarge>());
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
            compute: runLinkComputation,
          ))!;
      expect(await session.tag(LinkKeyPurpose.receipt), hasLength(tagBytes));
      session.wipe();
      await expectLater(
        session.tag(LinkKeyPurpose.receipt),
        _throwsFailure<LinkClosed>(),
      );
      await expectLater(
        session.sealFrame(
          LinkKeyPurpose.payload,
          _bytes('x'),
          limit: maximumPayloadBytes,
        ),
        _throwsFailure<LinkClosed>(),
      );
    });
  });

  group('who is reached, and what is told', () {
    test('a refused connection is a peer not reached', () async {
      final server = await ServerSocket.bind(_loopback, 0);
      final port = server.port;
      await server.close();
      final result = await openLinkToSend(
        address: _loopback,
        port: port,
        code: 'K7QM2X',
        ownName: _phoneName,
        addressRule: anyLinkAddress,
        ownAddresses: noOwnAddresses,
      );
      expect(failureOf(result), isA<LinkPeerNotReached>());
    });

    test('no answer from the connector is a peer not reached', () async {
      for (final error in [
        const SocketException('timed out'),
        const SocketException(
          'unreachable',
          osError: OSError('No route to host', 113),
        ),
        const SocketException(
          'unreachable',
          osError: OSError('Network unreachable', 10051),
        ),
      ]) {
        Future<Socket> failing(
          dynamic host,
          int port, {
          dynamic sourceAddress,
          int sourcePort = 0,
          Duration? timeout,
        }) => throw error;
        final result = await openLinkToSend(
          address: InternetAddress('192.168.1.5'),
          port: 9,
          code: 'K7QM2X',
          ownName: _phoneName,
          connect: failing,
        );
        expect(failureOf(result), isA<LinkPeerNotReached>());
      }
    });

    test('any connect error is a peer not reached', () async {
      for (final errno in [1225, 10061, 111, 61]) {
        Future<Socket> refused(
          dynamic host,
          int port, {
          dynamic sourceAddress,
          int sourcePort = 0,
          Duration? timeout,
        }) =>
            throw SocketException(
              'refused',
              osError: OSError('Connection refused', errno),
            );
        final result = await openLinkToReceive(
          address: InternetAddress('192.168.1.5'),
          port: 9,
          code: 'K7QM2X',
          ownName: _phoneName,
          connect: refused,
        );
        expect(failureOf(result), isA<LinkPeerNotReached>(), reason: '$errno');
      }
    });

    test(
      'a listener that ends while a client waits is a peer not reached',
      () async {
        final listener = await _receiver(
          shareDeadline: const Duration(seconds: 20),
        );
        final held = [
          for (var i = 0; i < linkMaximumHandshaking; i++)
            await Socket.connect(listener.address, listener.port),
        ];
        final waiting = _send(listener, _bytes('x'));
        await Future<void>.delayed(const Duration(milliseconds: 200));
        await listener.close();
        expect(failureOf(await waiting), isA<LinkPeerNotReached>());
        for (final socket in held) {
          socket.destroy();
        }
      },
    );
  });

  group('a hostile peer on the LAN', () {
    Future<bool> closedWithin(Socket socket, Duration limit) {
      final closed = Completer<bool>();
      socket.listen(
        (_) {},
        onDone: () => closed.complete(true),
        onError: (Object _) => closed.complete(true),
      );
      return closed.future.timeout(limit, onTimeout: () => false);
    }

    // A connection from [address] that sends a share and then goes silent,
    // or null when a full queue refuses it.
    Future<Socket?> stallFrom(
      ListeningLink<Object> listener,
      int address,
    ) async {
      try {
        final socket = await Socket.connect(
          listener.address,
          listener.port,
          sourceAddress: InternetAddress(
            '127.0.${address ~/ 250}.${address % 250 + 2}',
          ),
          timeout: const Duration(seconds: 1),
        );
        socket.add(Uint8List(shareBytes)..[0] = 9);
        socket.listen((_) {}, onError: (Object _) {});
        return socket;
      } on SocketException {
        return null;
      }
    }

    test(
      'an address has two connections waiting, the oldest dropped',
      () async {
        final listener = await _receiver(
          shareDeadline: const Duration(seconds: 20),
        );
        final sockets = [
          for (var i = 0; i < linkMaximumHandshaking + 3; i++)
            await Socket.connect(listener.address, listener.port),
        ];
        // The first are in their handshakes; the next is the oldest of three
        // waiting.
        const oldestWaiting = linkMaximumHandshaking;
        expect(
          await closedWithin(
            sockets[oldestWaiting],
            const Duration(seconds: 1),
          ),
          isTrue,
        );
        for (final held in [
          ...sockets.take(oldestWaiting),
          ...sockets.skip(oldestWaiting + 1),
        ]) {
          expect(
            await closedWithin(held, const Duration(milliseconds: 300)),
            isFalse,
          );
        }
        await listener.close();
      },
    );

    // A host with several addresses is several remote addresses to the
    // per-address limit, so what keeps the right peer in is that a stall costs
    // its deadline beside the others, not after them.
    test('a host with many addresses cannot hold the right peer past '
        'the client\'s wait', () async {
      final listener = await _receiver(
        tagDeadline: const Duration(milliseconds: 300),
        connectionDeadline: const Duration(seconds: 20),
      );
      final stalled = [
        for (var address = 0; address < 8; address++)
          for (var connection = 0; connection < 2; connection++)
            (await stallFrom(listener, address))!,
      ];
      final clock = Stopwatch()..start();
      final result = await _openToSend(
        listener,
        queueDeadline: const Duration(seconds: 3),
      );
      expect(result, isA<Ok<LinkSendConnection, LinkFailure>>());
      expect(clock.elapsedMilliseconds, lessThan(3000));
      await valueOf(result).close();
      for (final socket in stalled) {
        socket.destroy();
      }
      await listener.close();
    });

    // The backlog is derived from the production deadlines, so these keep
    // their ratio: a tenth of the real ones.
    for (final (addresses, perAddress) in [(8, 6), (40, 2)]) {
      test('$addresses addresses of $perAddress stalled connections each '
          'cannot hold the right peer out', () async {
        final listener = await _receiver(
          shareDeadline: const Duration(milliseconds: 200),
          tagDeadline: const Duration(milliseconds: 300),
          connectionDeadline: const Duration(seconds: 1),
        );
        final stalled = <Socket>[];
        for (var connection = 0; connection < perAddress; connection++) {
          for (var address = 0; address < addresses; address++) {
            unawaited(
              stallFrom(listener, address).then((socket) {
                if (socket != null) stalled.add(socket);
              }),
            );
          }
        }
        await Future<void>.delayed(const Duration(milliseconds: 300));
        final result = await _openToSend(
          listener,
          queueDeadline: const Duration(seconds: 3),
          connectionDeadline: const Duration(seconds: 1),
        );
        expect(result, isA<Ok<LinkSendConnection, LinkFailure>>());
        await valueOf(result).close();
        for (final socket in stalled) {
          socket.destroy();
        }
        await listener.close();
      });
    }

    test(
      'a guess that times out waiting for its turn wipes its session',
      () async {
        final baseline = LinkSession.openSessions;
        final listener = await _receiver(
          connectionDeadline: const Duration(milliseconds: 500),
        );
        // A proven peer holds the turn while it chooses.
        final phone = valueOf(await _openToSend(listener));
        final phoneSessions = LinkSession.openSessions - baseline;
        final peer = await _sharedPeer(listener, code: 'AAAAAA');
        peer.wire.write(await peer.session!.tag(LinkKeyPurpose.initiator));
        await Future<void>.delayed(const Duration(milliseconds: 900));
        peer.session!.wipe();
        peer.wire.destroy();
        expect(LinkSession.openSessions - baseline, phoneSessions);
        await phone.close();
        await listener.close();
        await Future<void>.delayed(const Duration(milliseconds: 200));
        expect(LinkSession.openSessions, baseline);
      },
    );

    test('guesses made at once count against one limit', () async {
      final listener = await _receiver();
      var answered = 0;
      final wires = <LinkWire>[];
      await Future.wait([
        for (var i = 0; i < linkAttemptLimit + 1; i++)
          () async {
            final peer = await _sharedPeer(listener, code: 'AAAAAA');
            wires.add(peer.wire);
            peer.wire.write(await peer.session!.tag(LinkKeyPurpose.initiator));
            try {
              await peer.wire.read(1);
              answered++;
            } on LinkClosed {
              // Cut with the listener, never answered.
            }
          }(),
      ]);
      expect(failureOf(await listener.outcome), isA<LinkAttemptsExhausted>());
      expect(answered, linkAttemptLimit);
      for (final wire in wires) {
        wire.destroy();
      }
    });

    test(
      'squatters from one address cannot hold the right code back',
      () async {
        final listener = await _receiver(
          tagDeadline: const Duration(milliseconds: 300),
          connectionDeadline: const Duration(seconds: 20),
        );
        final stalled = [
          for (var i = 0; i < 8; i++)
            await Socket.connect(listener.address, listener.port),
        ];
        for (final socket in stalled) {
          socket.done.ignore();
          socket.add(Uint8List(shareBytes)..[0] = 9);
          socket.listen((_) {}, onError: (Object _) {});
        }
        final clock = Stopwatch()..start();
        final result = await _send(listener, _bytes('through'));
        expect(result, isA<Ok<void, LinkFailure>>());
        expect(clock.elapsedMilliseconds, lessThan(1500));
        for (final socket in stalled) {
          socket.destroy();
        }
      },
    );

    test(
      'a full queue makes newcomers wait instead of dropping them',
      () async {
        final listener = await _receiver(
          shareDeadline: const Duration(milliseconds: 100),
        );
        final silent = <Socket>[];
        for (var i = 0; i < 24; i++) {
          silent.add(
            await Socket.connect(
              listener.address,
              listener.port,
              sourceAddress: InternetAddress('127.0.0.${i + 2}'),
            ),
          );
        }
        final result = await _openToSend(
          listener,
          queueDeadline: const Duration(seconds: 20),
        );
        expect(result, isA<Ok<LinkSendConnection, LinkFailure>>());
        await valueOf(result).close();
        for (final socket in silent) {
          socket.destroy();
        }
        await listener.close();
      },
    );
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
        final result = await openLinkToSend(
          address: InternetAddress(address),
          port: 9,
          code: 'K7QM2X',
          ownName: _phoneName,
          connect: counting,
        );
        expect(failureOf(result), isA<LinkPeerNotReached>(), reason: address);
      }
      expect(connects, 0);
      // A private address does reach the connector.
      await openLinkToSend(
        address: InternetAddress('192.168.1.5'),
        port: 9,
        code: 'K7QM2X',
        ownName: _phoneName,
        connect: counting,
        ownAddresses: noOwnAddresses,
      );
      expect(connects, 1);
    });

    group("a client refuses this device's own addresses", () {
      Future<Result<Object, LinkFailure>> open(
        String address,
        LinkOwnAddresses ownAddresses,
        LinkConnect connect,
      ) => openLinkToReceive(
        address: InternetAddress(address),
        port: 9,
        code: 'K7QM2X',
        ownName: _phoneName,
        connect: connect,
        ownAddresses: ownAddresses,
      );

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

      setUp(() => connects = 0);

      test(
        'a code naming an address of this machine does not connect',
        () async {
          // The machine's real interfaces: a private address it holds is a
          // listener's address too, which the client must not reach.
          final own = (await listOwnAddresses()).where(
            (address) =>
                address.type == InternetAddressType.IPv4 &&
                isLinkAddress(address),
          );
          if (own.isEmpty) {
            markTestSkipped('no private IPv4 address on this machine');
            return;
          }
          final listener = await _listenOnOwn(own);
          if (listener == null) {
            markTestSkipped('no private IPv4 address can be bound here');
            return;
          }
          final result = await openLinkToSend(
            address: listener.address,
            port: listener.port,
            code: listener.code,
            ownName: _phoneName,
            random: Random(2),
          );
          expect(failureOf(result), isA<LinkPeerNotReached>());
          await listener.close();
        },
      );

      test('a private address the interfaces name is refused', () async {
        final result = await open(
          '192.168.1.9',
          () async => [InternetAddress('192.168.1.9')],
          counting,
        );
        expect(failureOf(result), isA<LinkPeerNotReached>());
        expect(connects, 0);
      });

      test('loopback is refused without the list', () async {
        final result = await open('127.0.0.1', noOwnAddresses, counting);
        expect(failureOf(result), isA<LinkPeerNotReached>());
        expect(connects, 0);
      });

      test('a private address of another host reaches the connector', () async {
        await open(
          '192.168.1.5',
          () async => [InternetAddress('192.168.1.9')],
          counting,
        );
        expect(connects, 1);
      });

      test('an interface list that never answers refuses within the connection '
          'deadline', () async {
        final result = await openLinkToReceive(
          address: InternetAddress('192.168.1.5'),
          port: 9,
          code: 'K7QM2X',
          ownName: _phoneName,
          connect: counting,
          ownAddresses: () => Completer<List<InternetAddress>>().future,
          connectionDeadline: const Duration(milliseconds: 50),
        );
        expect(failureOf(result), isA<LinkPeerNotReached>());
        expect(connects, 0);
      });

      test('an interface list that fails refuses every address', () async {
        final result = await open(
          '192.168.1.5',
          () async => throw const SocketException('no interfaces'),
          counting,
        );
        expect(failureOf(result), isA<LinkPeerNotReached>());
        expect(connects, 0);
      });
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
          LinkListener.receive(
            address: InternetAddress(address),
            ownName: _tvName,
          ),
          throwsArgumentError,
          reason: address,
        );
      }
    });

    test('a private address the machine does not hold is a failure, not a '
        'throw', () async {
      final result = await LinkListener.receive(
        address: InternetAddress('10.254.254.253'),
        ownName: _tvName,
      );
      expect(failureOf(result), isA<LinkCannotListen>());
    });

    test('an error never carries the code', () {
      expect(
        () => openLinkToSend(
          address: _loopback,
          port: 1,
          code: 'secret-code-text',
          ownName: _phoneName,
        ),
        throwsA(
          isA<ArgumentError>().having(
            (error) => error.toString(),
            'text',
            isNot(contains('secret-code-text')),
          ),
        ),
      );
    });
  });
}
