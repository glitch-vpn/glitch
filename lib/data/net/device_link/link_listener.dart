// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';
import 'dart:collection';
import 'dart:io';
import 'dart:isolate';
import 'dart:math';

import 'package:flutter/foundation.dart';

import '../../../core/result.dart';
import '../../sources/payload_limit.dart';
import 'link_address.dart';
import 'link_channel.dart';
import 'link_code.dart';
import 'link_direction.dart';
import 'link_failure.dart';
import 'link_isolate.dart';
import 'link_name.dart';

/// Handshakes the listener refuses before it closes itself.
const linkAttemptLimit = 3;

/// Connections accepted and waiting for their turn. A full queue stops the
/// listener accepting, so the next connection waits in the operating system's
/// queue instead of being dropped.
const _maximumWaiting = 16;

/// Connections of one remote address waiting for their turn; a newer one
/// drops that address's oldest, so one host cannot fill the queue.
const _maximumWaitingPerAddress = 2;

/// Connections the operating system queues for the listener once the app's
/// own are full. Sized so that everything handshaking, waiting in the app or
/// queued here ahead of a newcomer clears within [linkQueueDeadline] at one
/// stalled tag deadline per round of [linkMaximumHandshaking] places, with
/// one round left for the newcomer's own handshake.
final _acceptBacklog =
    (linkQueueDeadline.inMilliseconds ~/ linkTagDeadline.inMilliseconds - 1) *
        linkMaximumHandshaking -
    linkMaximumHandshaking -
    _maximumWaiting;

/// What a listener that received ends with: the payload and who sent it.
final class LinkReceived {
  const LinkReceived({required this.peerName, required this.payload});

  final String peerName;
  final Uint8List payload;
}

/// What a listener that sent ends with: who took the payload.
final class LinkSent {
  const LinkSent({required this.peerName});

  final String peerName;
}

/// The payload a sending listener hands over, asked for when a proven peer
/// wants it, so what it holds is as current as that moment.
typedef LinkOutgoing = Future<Uint8List> Function();

/// What a screen holds of an open listener, so a test can hand it a stand-in
/// that opens no socket.
abstract interface class ListeningLink<Outcome extends Object> {
  String get code;
  LinkDirection get direction;
  InternetAddress get address;
  int get port;
  DateTime get closesAt;
  Stream<String?> get peerNames;
  Future<Result<Outcome, LinkFailure>> get outcome;
  Future<void> close();
}

/// Opens a listener for a screen, which is the seam a test fills.
typedef ListeningLinkOpener<Outcome extends Object> =
    Future<Result<ListeningLink<Outcome>, LinkFailure>> Function();

/// Opens the listener that hands one payload to a phone or computer which
/// proved the code, asking the [LinkOutgoing] it is given only then. It is the
/// seam a screen that sends takes, since a listener binds a socket.
typedef SendingListenerOpener =
    Future<Result<ListeningLink<LinkSent>, LinkFailure>> Function(
      LinkOutgoing outgoing,
    );

/// The end of the link that waits: the TV. It listens on one address and a
/// random port, runs a few handshakes at once, decides on their proofs and
/// serves their transfers one after another, and ends with one transfer, one
/// failure of its own, or a close.
///
/// A peer that proves the code and names itself is announced on [peerNames],
/// and from then on the listener's lifetime stops counting: the peer has
/// [linkTransferDeadline] to choose and move the payload. A peer that goes
/// without moving it costs nothing, and the lifetime resumes where it
/// stopped.
///
/// A connection's secrets are held only while it runs, and are overwritten
/// when it ends; nothing but the payload handed to the caller outlives the
/// transfer.
final class LinkListener<Outcome extends Object>
    implements ListeningLink<Outcome> {
  LinkListener._({
    required ServerSocket server,
    required this.code,
    required this.direction,
    required String ownName,
    required Uint8List generator,
    required _Transfer<Outcome> transfer,
    required Duration lifetime,
    required Duration shareDeadline,
    required Duration tagDeadline,
    required Duration connectionDeadline,
    required Duration transferDeadline,
    required Duration maximumPausedTime,
    required int attemptLimit,
    required Random random,
    required LinkComputation compute,
  }) : _server = server,
       address = server.address,
       port = server.port,
       _ownName = ownName,
       _generator = generator,
       _transfer = transfer,
       _shareDeadline = shareDeadline,
       _tagDeadline = tagDeadline,
       _connectionDeadline = connectionDeadline,
       _transferDeadline = transferDeadline,
       _maximumPausedTime = maximumPausedTime,
       _attemptsLeft = attemptLimit,
       _random = random,
       _compute = compute,
       _lifetimeLeft = lifetime,
       _closesAt = DateTime.now().add(lifetime);

  /// Opens a listener that receives one payload: a config to the TV.
  /// [ownName] is sent to the peer in the channel.
  static Future<Result<LinkListener<LinkReceived>, LinkFailure>> receive({
    required InternetAddress address,
    required String ownName,
    Duration lifetime = linkLifetime,
    Duration transferDeadline = linkTransferDeadline,
    @visibleForTesting Duration shareDeadline = linkShareDeadline,
    @visibleForTesting Duration tagDeadline = linkTagDeadline,
    @visibleForTesting Duration connectionDeadline = linkConnectionDeadline,
    @visibleForTesting Duration maximumPausedTime = linkMaximumPausedTime,
    @visibleForTesting int attemptLimit = linkAttemptLimit,
    @visibleForTesting String? code,
    @visibleForTesting Random? random,
    @visibleForTesting LinkAddressRule addressRule = isLinkAddress,
    @visibleForTesting LinkComputation compute = runLinkComputation,
  }) => _bind<LinkReceived>(
    address: address,
    direction: LinkDirection.toListener,
    ownName: ownName,
    transfer:
        (wire, session, peerName, settle, _) =>
            _receivePayload(wire, session, peerName, settle),
    lifetime: lifetime,
    transferDeadline: transferDeadline,
    shareDeadline: shareDeadline,
    tagDeadline: tagDeadline,
    connectionDeadline: connectionDeadline,
    maximumPausedTime: maximumPausedTime,
    attemptLimit: attemptLimit,
    code: code,
    random: random,
    addressRule: addressRule,
    compute: compute,
  );

  /// Opens a listener that sends one payload: a report, logs or rows. The
  /// payload is [outgoing]'s answer when a proven peer asks for it, never
  /// before; an answer over the payload ceiling ends the listener in
  /// [LinkPayloadTooLarge], as the client's own payload does on its end. The
  /// listener does not keep the bytes [outgoing] gives.
  static Future<Result<LinkListener<LinkSent>, LinkFailure>> send({
    required InternetAddress address,
    required String ownName,
    required LinkOutgoing outgoing,
    Duration lifetime = linkLifetime,
    Duration transferDeadline = linkTransferDeadline,
    @visibleForTesting Duration shareDeadline = linkShareDeadline,
    @visibleForTesting Duration tagDeadline = linkTagDeadline,
    @visibleForTesting Duration connectionDeadline = linkConnectionDeadline,
    @visibleForTesting Duration maximumPausedTime = linkMaximumPausedTime,
    @visibleForTesting int attemptLimit = linkAttemptLimit,
    @visibleForTesting String? code,
    @visibleForTesting Random? random,
    @visibleForTesting LinkAddressRule addressRule = isLinkAddress,
    @visibleForTesting LinkComputation compute = runLinkComputation,
  }) => _bind<LinkSent>(
    address: address,
    direction: LinkDirection.fromListener,
    ownName: ownName,
    transfer:
        (wire, session, peerName, settle, requireOpen) => _sendPayload(
          outgoing,
          wire,
          session,
          peerName,
          settle,
          requireOpen,
        ),
    lifetime: lifetime,
    transferDeadline: transferDeadline,
    shareDeadline: shareDeadline,
    tagDeadline: tagDeadline,
    connectionDeadline: connectionDeadline,
    maximumPausedTime: maximumPausedTime,
    attemptLimit: attemptLimit,
    code: code,
    random: random,
    addressRule: addressRule,
    compute: compute,
  );

  static Future<Result<LinkListener<Outcome>, LinkFailure>>
  _bind<Outcome extends Object>({
    required InternetAddress address,
    required LinkDirection direction,
    required String ownName,
    required _Transfer<Outcome> transfer,
    required Duration lifetime,
    required Duration transferDeadline,
    required Duration shareDeadline,
    required Duration tagDeadline,
    required Duration connectionDeadline,
    required Duration maximumPausedTime,
    required int attemptLimit,
    required String? code,
    required Random? random,
    required LinkAddressRule addressRule,
    required LinkComputation compute,
  }) async {
    if (!addressRule(address)) {
      throw ArgumentError('A link listens on a private IPv4 address only');
    }
    final source = random ?? Random.secure();
    final chosenCode = code ?? generateLinkCode(source);
    // The generator is the same for every connection and is worked out from
    // the code in variable time, so it is worked out once.
    final Uint8List generator;
    final ServerSocket server;
    try {
      generator = await calculateGeneratorOffIsolate(
        compute,
        password: chosenCode.codeUnits,
        channelIdentifier: channelIdentifierFor(direction),
      );
    } on IsolateSpawnException {
      return const Err(LinkCannotListen());
    }
    try {
      server = await ServerSocket.bind(
        address,
        0,
        backlog: _acceptBacklog,
        shared: false,
      );
    } on SocketException {
      generator.fillRange(0, generator.length, 0);
      return const Err(LinkCannotListen());
    }
    final listener = LinkListener<Outcome>._(
      server: server,
      code: chosenCode,
      direction: direction,
      ownName: cleanLinkName(ownName),
      generator: generator,
      transfer: transfer,
      lifetime: lifetime,
      shareDeadline: shareDeadline,
      tagDeadline: tagDeadline,
      connectionDeadline: connectionDeadline,
      transferDeadline: transferDeadline,
      maximumPausedTime: maximumPausedTime,
      attemptLimit: attemptLimit,
      random: source,
      compute: compute,
    );
    listener._start();
    return Ok(listener);
  }

  /// The six symbols the other device types or scans.
  @override
  final String code;
  @override
  final LinkDirection direction;

  /// Where the listener was bound; still readable once it has closed.
  @override
  final InternetAddress address;
  @override
  final int port;

  /// When the listener stops listening: its lifetime's end while it waits for
  /// a peer, and the transfer's end while a proven peer holds it. Read it
  /// again when [peerNames] says a peer came or went.
  @override
  DateTime get closesAt => _closesAt;

  DateTime _closesAt;
  var _peerAnnounced = false;
  final ServerSocket _server;
  final String _ownName;
  final Uint8List _generator;
  final _Transfer<Outcome> _transfer;
  final Duration _shareDeadline;
  final Duration _tagDeadline;
  final Duration _connectionDeadline;
  final Duration _transferDeadline;
  final Duration _maximumPausedTime;
  final Random _random;
  final LinkComputation _compute;
  int _attemptsLeft;
  Duration _lifetimeLeft;
  Duration _pausedFor = Duration.zero;
  DateTime? _provenAt;
  Timer? _pauseCap;
  final _outcome = Completer<Result<Outcome, LinkFailure>>();
  final _peerNames = StreamController<String?>.broadcast();
  Timer? _expiry;
  late final StreamSubscription<Socket> _connections;
  final _waiting = Queue<_Waiting>();
  var _acceptingPaused = false;
  var _handshaking = 0;
  final _wires = <LinkWire>{};
  final _turnQueue = Queue<_TurnRequest>();

  /// The connection whose proof is decided and whose transfer runs: one at a
  /// time, so the count of refusals and the single outcome have one writer.
  LinkWire? _active;
  LinkWire? _provenWire;

  /// What the listener ended with, or why. Completes once, and is settled
  /// before the peer that settled it is told.
  @override
  Future<Result<Outcome, LinkFailure>> get outcome => _outcome.future;

  /// The name of a peer that has proven the code and named itself, and null
  /// when that peer is gone without a transfer. Ends with the listener.
  @override
  Stream<String?> get peerNames => _peerNames.stream;

  void _start() {
    _armExpiry();
    _connections = _server.listen(null);
    _connections.onData(_enqueue);
    _connections.onError((Object _) => _finish(const Err(LinkClosed())));
  }

  void _armExpiry() {
    _closesAt = DateTime.now().add(_lifetimeLeft);
    _expiry = Timer(_lifetimeLeft, () => _finish(const Err(LinkCodeExpired())));
  }

  // A few handshakes at once: the next waits here until one of them is over,
  // so a peer that stalls holds a place only for its deadline. They wait in
  // this queue while there is room, so that a listener that ends can cut them
  // whatever the platform does with a closed backlog, and in the operating
  // system's once it is full.
  void _enqueue(Socket socket) {
    final String remote;
    try {
      remote = socket.remoteAddress.address;
    } on SocketException {
      socket.destroy();
      return;
    }
    final sameAddress = _waiting.where(
      (waiting) => waiting.remoteAddress == remote,
    );
    if (sameAddress.length >= _maximumWaitingPerAddress) {
      final oldest = sameAddress.first;
      _waiting.remove(oldest);
      oldest.socket.destroy();
    }
    _waiting.add((socket: socket, remoteAddress: remote));
    if (_waiting.length >= _maximumWaiting && !_acceptingPaused) {
      _acceptingPaused = true;
      _connections.pause();
    }
    _serveNext();
  }

  void _serveNext() {
    while (!_outcome.isCompleted &&
        _handshaking < linkMaximumHandshaking &&
        _waiting.isNotEmpty) {
      _handshaking++;
      final next = _waiting.removeFirst();
      if (_acceptingPaused && _waiting.length < _maximumWaiting) {
        _acceptingPaused = false;
        _connections.resume();
      }
      unawaited(
        _serve(next.socket).whenComplete(() {
          _handshaking--;
          _serveNext();
        }),
      );
    }
  }

  Future<void> _serve(Socket socket) async {
    final wire = LinkWire(socket);
    _wires.add(wire);
    LinkSession? session;
    try {
      final peer = await _handshake(wire).within(_connectionDeadline);
      if (peer != null) {
        session = peer.session;
        _closesAt = DateTime.now().add(_transferDeadline);
        _announce(peer.name);
        await _transfer(
          wire,
          peer.session,
          peer.name,
          (result) => _settle(wire, result),
          () => _requireOpen(wire),
        ).within(_transferDeadline);
      }
    } on Object {
      // A peer that gave up, stalled, spoke nonsense or was cut off by a close
      // before naming a code costs no attempt; the deadlines bound how long it
      // holds the listener.
    } finally {
      wire.destroy();
      session?.wipe();
      _wires.remove(wire);
      _failTurnRequests(of: wire);
      if (identical(_provenWire, wire)) _peerGone();
      if (identical(_active, wire)) _passTurn();
    }
  }

  /// Resolves when [wire]'s proof may be decided and its transfer run. A wire
  /// whose deadline has passed is no longer in [_wires] and never gets the
  /// turn, since nothing would give it back.
  Future<void> _takeTurn(LinkWire wire) {
    if (!_wires.contains(wire) || _outcome.isCompleted) {
      throw const LinkClosed();
    }
    if (_active == null) {
      _active = wire;
      return Future.value();
    }
    final request = (wire: wire, granted: Completer<void>());
    _turnQueue.add(request);
    return request.granted.future;
  }

  // A request that leaves the queue fails, so the handshake suspended on it
  // unwinds and wipes its session.
  void _failTurnRequests({LinkWire? of}) {
    final failing =
        _turnQueue
            .where((request) => of == null || identical(request.wire, of))
            .toList();
    for (final request in failing) {
      _turnQueue.remove(request);
      request.granted.completeError(const LinkClosed());
    }
  }

  void _passTurn() {
    _active = null;
    if (_outcome.isCompleted || _turnQueue.isEmpty) return;
    final next = _turnQueue.removeFirst();
    _active = next.wire;
    next.granted.complete();
  }

  /// The key exchange, the proof of the code and the exchange of names.
  /// Returns the session and the peer's name when the peer proved the code,
  /// and null when it did not.
  Future<({LinkSession session, String name})?> _handshake(
    LinkWire wire,
  ) async {
    final initiatorShare = await wire.read(shareBytes).within(_shareDeadline);
    final scalar = sampleScalar(_random);
    final LinkSession? session;
    try {
      final responderShare = await publicShareOffIsolate(
        _compute,
        scalar: scalar,
        generator: _generator,
      );
      wire.write(responderShare);
      session = await LinkSession.derive(
        ownScalar: scalar,
        peerShare: initiatorShare,
        initiatorShare: initiatorShare,
        responderShare: responderShare,
        compute: _compute,
      );
    } finally {
      scalar.fillRange(0, scalar.length, 0);
    }
    try {
      final initiatorTag = await wire.read(tagBytes).within(_tagDeadline);
      final proven =
          session != null &&
          await session.verifyTag(LinkKeyPurpose.initiator, initiatorTag);
      // A deadline can land while a worker runs: a connection that does not
      // hold the turn has no say in the lifetime or the count.
      await _takeTurn(wire);
      _requireActive(wire);
      // From here the peer has made a guess at the code, and a wrong one is
      // counted. The count and the decision to close are taken with no await
      // since the last check, so a deadline cannot land between a refusal and
      // its count.
      if (_outcome.isCompleted) throw const LinkClosed();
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
      _peerProven(wire);
      wire.write([linkProven, ...await session.tag(LinkKeyPurpose.responder)]);
      await sendLinkName(wire, session, LinkKeyPurpose.responderName, _ownName);
      final name = await readLinkName(
        wire,
        session,
        LinkKeyPurpose.initiatorName,
      );
      _requireActive(wire);
      return (session: session, name: name);
    } on Object {
      session?.wipe();
      rethrow;
    }
  }

  void _requireActive(LinkWire wire) {
    if (!identical(_active, wire)) throw const LinkClosed();
  }

  /// [_requireActive], and the listener has not ended: a close cuts the wire
  /// but leaves it the one served until its transfer unwinds.
  void _requireOpen(LinkWire wire) {
    _requireActive(wire);
    if (_outcome.isCompleted) throw const LinkClosed();
  }

  /// A peer proved the code: the lifetime stops counting while it is served,
  /// for at most [_maximumPausedTime] in all.
  void _peerProven(LinkWire wire) {
    _provenWire = wire;
    _provenAt = DateTime.now();
    _expiry?.cancel();
    _lifetimeLeft = _closesAt.difference(_provenAt!);
    if (_lifetimeLeft.isNegative) _lifetimeLeft = Duration.zero;
    final pausedLeft = _maximumPausedTime - _pausedFor;
    _pauseCap = Timer(
      pausedLeft.isNegative ? Duration.zero : pausedLeft,
      () => _finish(const Err(LinkCodeExpired())),
    );
  }

  /// The proven peer left without a transfer: the lifetime resumes.
  void _peerGone() {
    _provenWire = null;
    _pauseCap?.cancel();
    _pausedFor += DateTime.now().difference(_provenAt!);
    if (_outcome.isCompleted) return;
    _armExpiry();
    if (_peerAnnounced) _announce(null);
  }

  void _announce(String? name) {
    _peerAnnounced = name != null;
    if (!_peerNames.isClosed) _peerNames.add(name);
  }

  /// Receives the one payload and acknowledges it. The listener's outcome is
  /// settled before the peer is told the payload was taken, so a close cannot
  /// leave the peer believing in a transfer the listener dropped.
  static Future<void> _receivePayload(
    LinkWire wire,
    LinkSession session,
    String peerName,
    void Function(Result<LinkReceived, LinkFailure>) settle,
  ) async {
    final Uint8List payload;
    try {
      payload = await session.readFrame(
        wire,
        LinkKeyPurpose.payload,
        limit: maximumPayloadBytes,
      );
    } on LinkPayloadTooLarge {
      // The peer proved the code, so an oversize announcement is told, not
      // dropped as noise.
      settle(const Err(LinkPayloadTooLarge()));
      return;
    }
    settle(Ok(LinkReceived(peerName: peerName, payload: payload)));
    wire.write(await session.tag(LinkKeyPurpose.receipt));
    await wire.flush();
  }

  /// Waits for the peer to ask, then sends what [outgoing] gives and waits for
  /// the receipt. [outgoing] is asked only if the connection is still the one
  /// served and the listener open: a screen that left has nothing built for it.
  static Future<void> _sendPayload(
    LinkOutgoing outgoing,
    LinkWire wire,
    LinkSession session,
    String peerName,
    void Function(Result<LinkSent, LinkFailure>) settle,
    void Function() requireOpen,
  ) async {
    if (!await session.verifyTag(
      LinkKeyPurpose.request,
      await wire.read(tagBytes),
    )) {
      throw const LinkClosed();
    }
    requireOpen();
    final Uint8List frame;
    try {
      frame = await session.sealFrame(
        LinkKeyPurpose.payload,
        await outgoing(),
        limit: maximumPayloadBytes,
      );
    } on LinkPayloadTooLarge {
      settle(const Err(LinkPayloadTooLarge()));
      return;
    }
    wire.write(frame);
    await wire.flush();
    frame.fillRange(0, frame.length, 0);
    if (!await session.verifyTag(
      LinkKeyPurpose.receipt,
      await wire.read(tagBytes),
    )) {
      throw const LinkClosed();
    }
    settle(Ok(LinkSent(peerName: peerName)));
  }

  /// Settles the listener with a connection's result, if that connection is
  /// still the one being served: a transfer abandoned at its deadline may wake
  /// later and must not settle a listener that has gone on.
  void _settle(LinkWire wire, Result<Outcome, LinkFailure> result) {
    if (!identical(_active, wire) || _outcome.isCompleted) {
      throw const LinkClosed();
    }
    _finish(result, keeping: wire);
  }

  /// Settles the listener and stops it listening. The connection in progress
  /// is cut, unless it is [keeping]: the one whose last bytes are still to be
  /// written.
  void _finish(Result<Outcome, LinkFailure> result, {LinkWire? keeping}) {
    if (_outcome.isCompleted) return;
    _outcome.complete(result);
    _expiry?.cancel();
    for (final wire in _wires) {
      if (!identical(wire, keeping)) wire.destroy();
    }
    for (final waiting in _waiting) {
      waiting.socket.destroy();
    }
    _waiting.clear();
    _failTurnRequests();
    _pauseCap?.cancel();
    unawaited(_connections.cancel());
    unawaited(_server.close());
    unawaited(_peerNames.close());
    _generator.fillRange(0, _generator.length, 0);
  }

  /// Stops listening and cuts the connection in progress. A listener closed
  /// before it settled ends in [LinkClosed]. Safe to call again.
  @override
  Future<void> close() async {
    _finish(const Err(LinkClosed()));
    await _server.close();
  }
}

/// The part of a connection that differs by direction: what moves once a peer
/// is proven and named. It reports the result through `settle` at the moment
/// the listener's outcome is known.
typedef _Transfer<Outcome extends Object> =
    Future<void> Function(
      LinkWire wire,
      LinkSession session,
      String peerName,
      void Function(Result<Outcome, LinkFailure> result) settle,
      void Function() requireOpen,
    );

typedef _Waiting = ({Socket socket, String remoteAddress});

typedef _TurnRequest = ({LinkWire wire, Completer<void> granted});
