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
import 'link_address.dart';
import 'link_channel.dart';
import 'link_code.dart';
import 'link_failure.dart';

/// Handshakes the listener refuses before it closes itself.
const linkAttemptLimit = 3;

/// The end of the link that waits: the TV. It listens on one address and a
/// random port, takes connections one after another, and ends with one
/// transfer, one failure of its own, or a close.
///
/// A connection's secrets are held only while it runs, and are overwritten
/// when it ends; nothing but the payload handed to the caller outlives the
/// transfer.
final class LinkListener {
  LinkListener._({
    required ServerSocket server,
    required this.code,
    required this.direction,
    required Uint8List generator,
    required Uint8List? outgoing,
    required Duration shareDeadline,
    required Duration tagDeadline,
    required Duration connectionDeadline,
    required Duration transferDeadline,
    required int attemptLimit,
    required Random random,
  }) : _server = server,
       address = server.address,
       port = server.port,
       _generator = generator,
       _outgoing = outgoing,
       _shareDeadline = shareDeadline,
       _tagDeadline = tagDeadline,
       _connectionDeadline = connectionDeadline,
       _transferDeadline = transferDeadline,
       _attemptsLeft = attemptLimit,
       _random = random;

  /// Opens a listener on [address], which is the device's own address on its
  /// LAN: a private IPv4 address (`isLinkAddress`, or [addressRule] where a
  /// test needs loopback), never the
  /// unspecified one, which every interface would answer, and never a
  /// tunnel's. [outgoing] is the payload to send for
  /// [LinkDirection.fromListener], copied, and absent for
  /// [LinkDirection.toListener].
  static Future<LinkListener> bind({
    required InternetAddress address,
    required LinkDirection direction,
    Uint8List? outgoing,
    Duration lifetime = linkLifetime,
    Duration shareDeadline = linkShareDeadline,
    Duration tagDeadline = linkTagDeadline,
    Duration connectionDeadline = linkConnectionDeadline,
    Duration transferDeadline = linkTransferDeadline,
    int attemptLimit = linkAttemptLimit,
    String? code,
    Random? random,
    LinkAddressRule addressRule = isLinkAddress,
  }) async {
    if (!addressRule(address)) {
      throw ArgumentError('A link listens on a private IPv4 address only');
    }
    if ((direction == LinkDirection.fromListener) != (outgoing != null)) {
      throw ArgumentError('A payload is given exactly when the listener sends');
    }
    if (outgoing != null && outgoing.length > maximumPayloadBytes) {
      throw ArgumentError('The payload is over the ceiling');
    }
    final source = random ?? Random.secure();
    final chosenCode = code ?? generateLinkCode(source);
    // The generator is the same for every connection and is worked out from
    // the code in variable time, so it is worked out once.
    final generator = calculateGenerator(
      passwordRelatedString: chosenCode.codeUnits,
      channelIdentifier: channelIdentifierFor(direction),
      sessionId: const [],
    );
    final server = await ServerSocket.bind(address, 0, shared: false);
    final listener = LinkListener._(
      server: server,
      code: chosenCode,
      direction: direction,
      generator: generator,
      outgoing: outgoing == null ? null : Uint8List.fromList(outgoing),
      shareDeadline: shareDeadline,
      tagDeadline: tagDeadline,
      connectionDeadline: connectionDeadline,
      transferDeadline: transferDeadline,
      attemptLimit: attemptLimit,
      random: source,
    );
    listener._start(lifetime);
    return listener;
  }

  /// The six symbols the other device types or scans.
  final String code;
  final LinkDirection direction;

  /// Where the listener was bound; still readable once it has closed.
  final InternetAddress address;
  final int port;

  final ServerSocket _server;
  final Uint8List _generator;
  final Uint8List? _outgoing;
  final Duration _shareDeadline;
  final Duration _tagDeadline;
  final Duration _connectionDeadline;
  final Duration _transferDeadline;
  final Random _random;
  int _attemptsLeft;
  final _outcome = Completer<Result<Uint8List?, LinkFailure>>();
  Timer? _expiry;
  late final StreamSubscription<Socket> _connections;
  LinkWire? _active;

  /// The payload received (null when this end sent), or why the listener
  /// ended. Completes once, and is settled before the peer that settled it is
  /// told.
  Future<Result<Uint8List?, LinkFailure>> get outcome => _outcome.future;

  void _start(Duration lifetime) {
    _expiry = Timer(lifetime, () => _finish(const Err(LinkCodeExpired())));
    _connections = _server.listen(null);
    _connections.onData(_serve);
  }

  Future<void> _serve(Socket socket) async {
    // One connection at a time: the next waits in the operating system's
    // queue until this one is over, so a peer that stalls holds the listener
    // only for its deadline.
    _connections.pause();
    final wire = LinkWire(socket);
    _active = wire;
    LinkSession? session;
    try {
      session = await _handshake(wire).timeout(
        _connectionDeadline,
        onTimeout: () => throw const LinkAbort(LinkClosed()),
      );
      if (session != null) {
        await _transfer(wire, session).timeout(
          _transferDeadline,
          onTimeout: () => throw const LinkAbort(LinkClosed()),
        );
      }
    } on Object {
      // A peer that gave up, stalled, spoke nonsense or was cut off by a close
      // before naming a code costs no attempt; the deadlines bound how long it
      // holds the listener.
    } finally {
      wire.destroy();
      session?.wipe();
      if (identical(_active, wire)) _active = null;
      if (!_outcome.isCompleted) _connections.resume();
    }
  }

  /// The key exchange and the proof of the code. Returns the session when the
  /// peer proved the code, and null when it did not.
  Future<LinkSession?> _handshake(LinkWire wire) async {
    final initiatorShare = await wire
        .read(shareBytes)
        .timeout(
          _shareDeadline,
          onTimeout: () => throw const LinkAbort(LinkClosed()),
        );
    final scalar = sampleScalar(_random);
    final LinkSession? session;
    try {
      final responderShare = await publicShare(
        scalar: scalar,
        generator: _generator,
      );
      wire.write(responderShare);
      session = await LinkSession.derive(
        ownScalar: scalar,
        peerShare: initiatorShare,
        initiatorShare: initiatorShare,
        responderShare: responderShare,
      );
    } finally {
      scalar.fillRange(0, scalar.length, 0);
    }
    final initiatorTag = await wire
        .read(tagBytes)
        .timeout(
          _tagDeadline,
          onTimeout: () => throw const LinkAbort(LinkClosed()),
        );
    final proven =
        session != null &&
        await session.verifyTag(LinkKeyPurpose.initiator, initiatorTag);
    // From here the peer has made a guess at the code, and it is counted
    // whether or not it was right. The count and the decision to close are
    // taken before anything is written or awaited, so a deadline cannot land
    // between a refusal and its count.
    if (_outcome.isCompleted) throw const LinkAbort(LinkClosed());
    if (!proven) {
      session?.wipe();
      _attemptsLeft--;
      if (_attemptsLeft <= 0) {
        _finish(const Err(LinkAttemptsExhausted()), keeping: wire);
      }
      wire.write([refusalStatus(_attemptsLeft)]);
      await wire.flush();
      return null;
    }
    wire.write([linkProven, ...await session.tag(LinkKeyPurpose.responder)]);
    return session;
  }

  /// The one payload, in the direction the listener was opened for, and its
  /// receipt. The listener's outcome is settled before the peer is told the
  /// payload was taken, so a close cannot leave the peer believing in a
  /// transfer the listener dropped.
  Future<void> _transfer(LinkWire wire, LinkSession session) async {
    final outgoing = _outgoing;
    if (outgoing != null) {
      if (_outcome.isCompleted) throw const LinkAbort(LinkClosed());
      wire.write(await session.sealFrame(outgoing));
      await wire.flush();
      if (!await session.verifyTag(
        LinkKeyPurpose.receipt,
        await wire.read(tagBytes),
      )) {
        throw const LinkAbort(LinkClosed());
      }
      _settle(wire, const Ok(null));
      return;
    }
    final Uint8List payload;
    try {
      payload = await session.readFrame(wire);
    } on LinkAbort catch (abort) {
      // The peer proved the code, so an oversize announcement is told, not
      // dropped as noise.
      switch (abort.failure) {
        case LinkPayloadTooLarge():
          _settle(wire, Err(abort.failure));
          return;
        case LinkWrongCode() ||
            LinkCodeExpired() ||
            LinkAttemptsExhausted() ||
            LinkPeerNotReached() ||
            LinkClosed():
          rethrow;
      }
    }
    if (_outcome.isCompleted) throw const LinkAbort(LinkClosed());
    _settle(wire, Ok(payload));
    wire.write(await session.tag(LinkKeyPurpose.receipt));
    await wire.flush();
  }

  /// Settles the listener with a connection's result, if that connection is
  /// still the one being served: a transfer abandoned at its deadline may wake
  /// later and must not settle a listener that has gone on.
  void _settle(LinkWire wire, Result<Uint8List?, LinkFailure> result) {
    if (!identical(_active, wire)) throw const LinkAbort(LinkClosed());
    _finish(result, keeping: wire);
  }

  /// Settles the listener and stops it listening. The connection in progress
  /// is cut, unless it is [keeping]: the one whose last bytes are still to be
  /// written.
  void _finish(Result<Uint8List?, LinkFailure> result, {LinkWire? keeping}) {
    if (_outcome.isCompleted) return;
    _outcome.complete(result);
    _expiry?.cancel();
    final active = _active;
    if (active != null && !identical(active, keeping)) active.destroy();
    unawaited(_connections.cancel());
    unawaited(_server.close());
    _outgoing?.fillRange(0, _outgoing.length, 0);
    _generator.fillRange(0, _generator.length, 0);
  }

  /// Stops listening and cuts the connection in progress. A listener closed
  /// before it settled ends in [LinkClosed]. Safe to call again.
  Future<void> close() async {
    _finish(const Err(LinkClosed()));
    await _server.close();
  }
}
