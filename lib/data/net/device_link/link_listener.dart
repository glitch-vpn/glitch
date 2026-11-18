// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import '../../../core/result.dart';
import '../../sources/payload_limit.dart';
import 'cpace.dart';
import 'link_channel.dart';
import 'link_code.dart';
import 'link_failure.dart';

/// How long a listener stays open.
const linkLifetime = Duration(minutes: 2);

/// How long one connection has to finish its handshake.
const linkConnectionDeadline = Duration(seconds: 10);

/// How long a proven peer has to move the payload.
const linkTransferDeadline = Duration(seconds: 60);

/// Handshakes the listener refuses before it closes itself.
const linkAttemptLimit = 3;

/// The end of the link that waits: the TV. It listens on one address and a
/// random port, takes connections one after another, and ends with one
/// transfer, one failure of its own, or a close.
///
/// A connection's secrets are held only while it runs; nothing but the payload
/// handed to the caller outlives the transfer.
final class LinkListener {
  LinkListener._({
    required ServerSocket server,
    required this.code,
    required this.direction,
    required Uint8List? outgoing,
    required Duration connectionDeadline,
    required Duration transferDeadline,
    required int attemptLimit,
    required Random random,
  }) : _server = server,
       address = server.address,
       port = server.port,
       _outgoing = outgoing,
       _connectionDeadline = connectionDeadline,
       _transferDeadline = transferDeadline,
       _attemptsLeft = attemptLimit,
       _random = random;

  /// Opens a listener on [address], which is the device's own address on its
  /// LAN: never the unspecified address, which every interface would answer,
  /// and never a tunnel's. [outgoing] is the payload to send for
  /// [LinkDirection.fromListener] and absent for [LinkDirection.toListener].
  static Future<LinkListener> bind({
    required InternetAddress address,
    required LinkDirection direction,
    Uint8List? outgoing,
    Duration lifetime = linkLifetime,
    Duration connectionDeadline = linkConnectionDeadline,
    Duration transferDeadline = linkTransferDeadline,
    int attemptLimit = linkAttemptLimit,
    String? code,
    Random? random,
  }) async {
    if (address.isMulticast || _isUnspecified(address)) {
      throw ArgumentError.value(address, 'address', 'must name one interface');
    }
    if ((direction == LinkDirection.fromListener) != (outgoing != null)) {
      throw ArgumentError.value(
        outgoing,
        'outgoing',
        'is given exactly when the listener sends',
      );
    }
    if (outgoing != null && outgoing.length > maximumPayloadBytes) {
      throw ArgumentError.value(outgoing.length, 'outgoing', 'is too large');
    }
    final server = await ServerSocket.bind(address, 0, shared: false);
    final source = random ?? Random.secure();
    final listener = LinkListener._(
      server: server,
      code: code ?? generateLinkCode(source),
      direction: direction,
      outgoing: outgoing,
      connectionDeadline: connectionDeadline,
      transferDeadline: transferDeadline,
      attemptLimit: attemptLimit,
      random: source,
    );
    listener._start(lifetime);
    return listener;
  }

  static bool _isUnspecified(InternetAddress address) =>
      address.rawAddress.every((byte) => byte == 0);

  /// The six symbols the other device types or scans.
  final String code;
  final LinkDirection direction;

  final ServerSocket _server;
  final Uint8List? _outgoing;
  final Duration _connectionDeadline;
  final Duration _transferDeadline;
  final Random _random;
  int _attemptsLeft;
  final _outcome = Completer<Result<Uint8List?, LinkFailure>>();
  Timer? _expiry;
  late final StreamSubscription<Socket> _connections;

  /// Where the listener was bound; still readable once it has closed.
  final InternetAddress address;
  final int port;

  /// The payload received (null when this end sent), or why the listener
  /// ended. Completes once; the listener is closed by then.
  Future<Result<Uint8List?, LinkFailure>> get outcome => _outcome.future;

  void _start(Duration lifetime) {
    _expiry = Timer(lifetime, () => _finish(const Err(LinkCodeExpired())));
    _connections = _server.listen(null);
    _connections.onData(_serve);
  }

  Future<void> _serve(Socket socket) async {
    // One connection at a time: the next waits in the operating system's
    // queue until this one is over, so a peer that stalls holds the listener
    // only for the connection deadline.
    _connections.pause();
    final wire = LinkWire(socket);
    try {
      final session = await _handshake(wire).timeout(
        _connectionDeadline,
        onTimeout: () => throw const LinkAbort(LinkClosed()),
      );
      if (session == null) {
        if (_attemptsLeft <= 0) _finish(const Err(LinkAttemptsExhausted()));
      } else {
        _finish(
          await _transfer(wire, session).timeout(
            _transferDeadline,
            onTimeout: () => throw const LinkAbort(LinkClosed()),
          ),
        );
      }
    } on LinkAbort {
      // A peer that gave up, stalled or spoke nonsense before naming a code
      // costs no attempt; the connection deadline bounds how long it holds.
    } on Object {
      // A socket error is the peer's, and the same.
    } finally {
      wire.destroy();
      if (!_outcome.isCompleted) _connections.resume();
    }
  }

  /// The key exchange and the proof of the code. Returns the session when the
  /// peer proved the code, and null when it did not.
  Future<LinkSession?> _handshake(LinkWire wire) async {
    final initiatorShare = await wire.read(shareBytes);
    final generator = calculateGenerator(
      passwordRelatedString: code.codeUnits,
      channelIdentifier: channelIdentifierFor(direction),
      sessionId: const [],
    );
    final scalar = sampleScalar(_random);
    final responderShare = await publicShare(
      scalar: scalar,
      generator: generator,
    );
    wire.write(responderShare);
    final session = await LinkSession.derive(
      ownScalar: scalar,
      peerShare: initiatorShare,
      initiatorShare: initiatorShare,
      responderShare: responderShare,
    );
    final initiatorTag = await wire.read(tagBytes);
    // From here the peer has made a guess at the code, and it is counted
    // whether or not it was right.
    if (session == null ||
        !await session.verifyTag('initiator', initiatorTag)) {
      _attemptsLeft--;
      wire.write([1 + _attemptsLeft]);
      await wire.flush();
      return null;
    }
    wire.write([0, ...await session.tag('responder')]);
    return session;
  }

  /// The one payload, in the direction the listener was opened for, and its
  /// receipt.
  Future<Result<Uint8List?, LinkFailure>> _transfer(
    LinkWire wire,
    LinkSession session,
  ) async {
    final outgoing = _outgoing;
    if (outgoing != null) {
      wire.write(await session.sealFrame(outgoing));
      await wire.flush();
      if (!await session.verifyTag('receipt', await wire.read(tagBytes))) {
        throw const LinkAbort(LinkClosed());
      }
      return const Ok(null);
    }
    final Uint8List payload;
    try {
      payload = await session.readFrame(wire);
    } on LinkAbort catch (abort) {
      // The peer proved the code, so an oversize announcement is told, not
      // dropped as noise.
      if (abort.failure is LinkPayloadTooLarge) return Err(abort.failure);
      rethrow;
    }
    wire.write(await session.tag('receipt'));
    await wire.flush();
    return Ok(payload);
  }

  void _finish(Result<Uint8List?, LinkFailure> result) {
    if (_outcome.isCompleted) return;
    _outcome.complete(result);
    unawaited(close());
  }

  /// Stops listening. A listener closed before it settled ends in
  /// [LinkClosed]. Safe to call again.
  Future<void> close() async {
    _expiry?.cancel();
    if (!_outcome.isCompleted) _outcome.complete(const Err(LinkClosed()));
    await _connections.cancel();
    await _server.close();
  }
}
