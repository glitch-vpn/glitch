// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';
import 'dart:io';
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

/// How a client opens its connection; `Socket.connect` outside tests.
typedef LinkConnect =
    Future<Socket> Function(
      dynamic host,
      int port, {
      dynamic sourceAddress,
      int sourcePort,
      Duration? timeout,
    });

/// A link the client has opened: the code is proven, both ends know each
/// other's name, and nothing has moved. It stays open until a transfer ends
/// it or [close] does, and the listener's own time limits end it from the
/// other side. A screen that leaves with a connection open closes it.
abstract class LinkConnection {
  LinkConnection._(this._wire, this._session, this.peerName, this._deadline);

  /// The listener's name for itself, cleaned. May be empty.
  final String peerName;

  /// Completes when the listener ends the link before a transfer has begun,
  /// so the screen can say the code expired while the person is still
  /// choosing. It never completes for a link this end closed or a transfer
  /// that has begun, whose result says how it ended.
  Future<void> get listenerEnded => _wire.peerEnded;

  final LinkWire _wire;
  final LinkSession _session;
  final Duration _deadline;
  var _closed = false;
  var _used = false;

  /// Ends the link. Nothing is delivered after it and no receipt is sent. A
  /// payload `send` has already written may be on the other end. Safe to call
  /// again.
  Future<void> close() async {
    _closed = true;
    _wire.destroy();
    _session.wipe();
  }

  // Every key of a session encrypts one message, so a transfer is begun once.
  bool _begin() {
    if (_closed || _used) return false;
    _used = true;
    _wire.stopWatchingForPeerEnd();
    return true;
  }

  // A link this end did not close and that ended under a transfer, by a cut
  // wire, a passed deadline or an answer that did not verify, was ended by the
  // listener: only a peer that proved the code can do that.
  LinkFailure get _failureOfEndedLink =>
      _closed ? const LinkClosed() : const LinkCodeExpired();

  Future<Result<T, LinkFailure>> _run<T extends Object?>(
    Future<T> Function() step,
  ) async {
    try {
      return Ok(await step().within(_deadline));
    } on LinkClosed {
      return Err(_failureOfEndedLink);
    } on LinkFailure catch (failure) {
      return Err(failure);
    } on Object {
      return Err(_failureOfEndedLink);
    } finally {
      await close();
    }
  }
}

/// What a screen holds of an open link to a listener, whichever way the one
/// transfer goes.
abstract interface class ClosableLink {
  /// The listener's name for itself, cleaned. May be empty.
  String get peerName;

  /// Completes when the listener ends the link before the transfer begins.
  Future<void> get listenerEnded;

  Future<void> close();
}

/// What a screen holds of an open link to a listener that receives, so a test
/// can hand it a stand-in that opens no socket.
abstract interface class SendingLink implements ClosableLink {
  Future<Result<void, LinkFailure>> send(Uint8List payload);
}

/// Opens a link to a listener for a screen, which is the seam a test fills.
typedef LinkOpener<Link extends ClosableLink> =
    Future<Result<Link, LinkFailure>> Function({
      required InternetAddress address,
      required int port,
      required String code,
    });

typedef SendingLinkOpener = LinkOpener<SendingLink>;

/// A link to a listener that receives: a config to the TV.
final class LinkSendConnection extends LinkConnection implements SendingLink {
  LinkSendConnection._(
    super.wire,
    super.session,
    super.peerName,
    super.deadline,
  ) : super._();

  /// Sends [payload] and waits for the listener's receipt. A payload over the
  /// ceiling is [LinkPayloadTooLarge] and the link stays open. Anything else
  /// ends the link, and so does the one transfer a link carries.
  @override
  Future<Result<void, LinkFailure>> send(Uint8List payload) async {
    if (payload.length > maximumPayloadBytes) {
      return const Err(LinkPayloadTooLarge());
    }
    if (!_begin()) return const Err(LinkClosed());
    return _run<void>(() async {
      final frame = await _session.sealFrame(
        LinkKeyPurpose.payload,
        payload,
        limit: maximumPayloadBytes,
      );
      if (_closed) throw const LinkClosed();
      _wire.write(frame);
      await _wire.flush();
      frame.fillRange(0, frame.length, 0);
      if (!await _session.verifyTag(
        LinkKeyPurpose.receipt,
        await _wire.read(tagBytes),
      )) {
        throw const LinkClosed();
      }
    });
  }
}

/// What a screen holds of an open link to a listener that sends, so a test can
/// hand it a stand-in that opens no socket.
abstract interface class ReceivingLink implements ClosableLink {
  Future<Result<Uint8List, LinkFailure>> receive();
}

typedef ReceivingLinkOpener = LinkOpener<ReceivingLink>;

/// A link to a listener that sends: a TV's report, logs or rows.
final class LinkReceiveConnection extends LinkConnection
    implements ReceivingLink {
  LinkReceiveConnection._(
    super.wire,
    super.session,
    super.peerName,
    super.deadline,
  ) : super._();

  /// Asks the listener for its payload, reads it and acknowledges it. The link
  /// ends with it, and a link carries one transfer.
  @override
  Future<Result<Uint8List, LinkFailure>> receive() async {
    if (!_begin()) return const Err(LinkClosed());
    return _run(() async {
      _wire.write(await _session.tag(LinkKeyPurpose.request));
      await _wire.flush();
      final payload = await _session.readFrame(
        _wire,
        LinkKeyPurpose.payload,
        limit: maximumPayloadBytes,
      );
      _wire.write(await _session.tag(LinkKeyPurpose.receipt));
      await _wire.flush();
      return payload;
    });
  }
}

/// Opens a link to a listener that receives, and names this end to it. [code]
/// is whatever was typed or scanned and is read with [normalizeLinkCode]; one
/// that is not a code throws [ArgumentError], since the screens check it first.
///
/// [address] comes from a scanned code or from typing: only `isLinkAddress`
/// addresses that are not this device's own are connected to, and any other is
/// [LinkPeerNotReached] with no connection made. The listener runs a few
/// handshakes at once, so [queueDeadline] is how long this waits for a place.
Future<Result<LinkSendConnection, LinkFailure>> openLinkToSend({
  required InternetAddress address,
  required int port,
  required String code,
  required String ownName,
  Duration queueDeadline = linkQueueDeadline,
  Duration transferDeadline = linkTransferDeadline,
  @visibleForTesting Duration connectionDeadline = linkConnectionDeadline,
  @visibleForTesting Random? random,
  @visibleForTesting LinkAddressRule addressRule = isLinkAddress,
  @visibleForTesting LinkOwnAddresses ownAddresses = listOwnAddresses,
  @visibleForTesting LinkConnect connect = Socket.connect,
  @visibleForTesting LinkComputation compute = runLinkComputation,
}) => _open(
  address: address,
  port: port,
  code: code,
  direction: LinkDirection.toListener,
  ownName: ownName,
  queueDeadline: queueDeadline,
  transferDeadline: transferDeadline,
  connectionDeadline: connectionDeadline,
  random: random,
  addressRule: addressRule,
  ownAddresses: ownAddresses,
  compute: compute,
  connect: connect,
  build: LinkSendConnection._,
);

/// Opens a link to a listener that sends, and names this end to it. Everything
/// else is as for [openLinkToSend].
Future<Result<LinkReceiveConnection, LinkFailure>> openLinkToReceive({
  required InternetAddress address,
  required int port,
  required String code,
  required String ownName,
  Duration queueDeadline = linkQueueDeadline,
  Duration transferDeadline = linkTransferDeadline,
  @visibleForTesting Duration connectionDeadline = linkConnectionDeadline,
  @visibleForTesting Random? random,
  @visibleForTesting LinkAddressRule addressRule = isLinkAddress,
  @visibleForTesting LinkOwnAddresses ownAddresses = listOwnAddresses,
  @visibleForTesting LinkConnect connect = Socket.connect,
  @visibleForTesting LinkComputation compute = runLinkComputation,
}) => _open(
  address: address,
  port: port,
  code: code,
  direction: LinkDirection.fromListener,
  ownName: ownName,
  queueDeadline: queueDeadline,
  transferDeadline: transferDeadline,
  connectionDeadline: connectionDeadline,
  random: random,
  addressRule: addressRule,
  ownAddresses: ownAddresses,
  compute: compute,
  connect: connect,
  build: LinkReceiveConnection._,
);

typedef _Build<Connection extends LinkConnection> =
    Connection Function(LinkWire, LinkSession, String, Duration);

Future<Result<Connection, LinkFailure>>
_open<Connection extends LinkConnection>({
  required InternetAddress address,
  required int port,
  required String code,
  required LinkDirection direction,
  required String ownName,
  required Duration queueDeadline,
  required Duration transferDeadline,
  required Duration connectionDeadline,
  required Random? random,
  required LinkAddressRule addressRule,
  required LinkOwnAddresses ownAddresses,
  required LinkComputation compute,
  required LinkConnect connect,
  required _Build<Connection> build,
}) async {
  final normalized = normalizeLinkCode(code);
  if (normalized == null) throw ArgumentError('The code is not a link code');
  if (!addressRule(address) ||
      await _isOwnAddress(address, ownAddresses, connectionDeadline)) {
    return const Err(LinkPeerNotReached());
  }
  // The share is ready before the connection opens, so it leaves at once: the
  // listener drops a connection that sends nothing within `linkShareDeadline`,
  // which a slow device's two worker steps could outlast. It counts against
  // the connection deadline.
  var abandoned = false;
  final _PreparedShare prepared;
  try {
    prepared = await _prepareShare(
      normalized,
      direction,
      random ?? Random.secure(),
      compute,
      () => abandoned,
    ).within(connectionDeadline);
  } on LinkFailure catch (failure) {
    abandoned = true;
    return Err(failure);
  } on Object {
    abandoned = true;
    return const Err(LinkClosed());
  }
  final Socket socket;
  try {
    socket = await connect(address, port, timeout: connectionDeadline);
  } on SocketException catch (error) {
    prepared.wipe();
    return Err(
      _refused(error) ? const LinkCodeExpired() : const LinkPeerNotReached(),
    );
  } on Object {
    prepared.wipe();
    return const Err(LinkPeerNotReached());
  }
  final wire = LinkWire(socket);
  LinkSession? session;
  try {
    final peer = await _handshake(
      wire,
      prepared,
      ownName,
      queueDeadline,
      compute,
      () => abandoned,
    ).within(queueDeadline + connectionDeadline);
    session = peer.session;
    wire.watchForPeerEnd();
    return Ok(build(wire, peer.session, peer.name, transferDeadline));
  } on LinkFailure catch (failure) {
    abandoned = true;
    wire.destroy();
    session?.wipe();
    return Err(failure);
  } on Object {
    abandoned = true;
    wire.destroy();
    session?.wipe();
    return const Err(LinkClosed());
  } finally {
    prepared.wipe();
  }
}

// A device's own address, whichever interface holds it, reaches a service on
// this device. The list is read for each link, and a list that cannot be read
// within [deadline] counts as a match, since the alternative is a link to
// anything.
Future<bool> _isOwnAddress(
  InternetAddress address,
  LinkOwnAddresses ownAddresses,
  Duration deadline,
) async {
  try {
    return (await ownAddresses().timeout(deadline)).contains(address);
  } on Object {
    return true;
  }
}

// What the operating systems call a connection refused: Windows (twice),
// Linux and Android, macOS. A refusal means the host is up and nothing
// listens, so the listener has ended.
bool _refused(SocketException error) =>
    const {1225, 10061, 111, 61}.contains(error.osError?.errorCode);

/// This end's share of the key exchange, worked out from the code alone. It
/// holds the scalar until [wipe].
class _PreparedShare {
  _PreparedShare(this.scalar, this.initiatorShare);

  final Uint8List scalar;
  final Uint8List initiatorShare;

  void wipe() => scalar.fillRange(0, scalar.length, 0);
}

// [isAbandoned] is true once the caller's deadline has passed: a step that
// finishes after that wipes its scalar and generator and stops.
Future<_PreparedShare> _prepareShare(
  String code,
  LinkDirection direction,
  Random random,
  LinkComputation compute,
  bool Function() isAbandoned,
) async {
  final generator = await calculateGeneratorOffIsolate(
    compute,
    password: code.codeUnits,
    channelIdentifier: channelIdentifierFor(direction),
  );
  Uint8List? scalar;
  try {
    if (isAbandoned()) throw const LinkClosed();
    scalar = sampleScalar(random);
    final initiatorShare = await publicShareOffIsolate(
      compute,
      scalar: scalar,
      generator: generator,
    );
    if (isAbandoned()) throw const LinkClosed();
    return _PreparedShare(scalar, initiatorShare);
  } on Object {
    scalar?.fillRange(0, scalar.length, 0);
    rethrow;
  } finally {
    generator.fillRange(0, generator.length, 0);
  }
}

Future<({LinkSession session, String name})> _handshake(
  LinkWire wire,
  _PreparedShare prepared,
  String ownName,
  Duration queueDeadline,
  LinkComputation compute,
  bool Function() isAbandoned,
) async {
  final LinkSession? session;
  try {
    wire.write(prepared.initiatorShare);
    // A listener runs a few handshakes at once, so a share that does not
    // come is a listener whose places are held by others, and one that ends the
    // connection before it answers is one that cannot be reached.
    final Uint8List responderShare;
    try {
      responderShare = await wire
          .read(shareBytes)
          .within(queueDeadline, const LinkPeerNotReached());
    } on LinkClosed {
      throw const LinkPeerNotReached();
    }
    session = await LinkSession.derive(
      ownScalar: prepared.scalar,
      peerShare: responderShare,
      initiatorShare: prepared.initiatorShare,
      responderShare: responderShare,
      compute: compute,
    );
  } finally {
    prepared.wipe();
  }
  if (session == null) throw const LinkClosed();
  try {
    wire.write(await session.tag(LinkKeyPurpose.initiator));
    final status = (await wire.read(1)).single;
    if (status != linkProven) {
      throw LinkWrongCode(triesLeft: triesLeftFrom(status));
    }
    if (!await session.verifyTag(
      LinkKeyPurpose.responder,
      await wire.read(tagBytes),
    )) {
      throw const LinkClosed();
    }
    await sendLinkName(wire, session, LinkKeyPurpose.initiatorName, ownName);
    final name = await readLinkName(
      wire,
      session,
      LinkKeyPurpose.responderName,
    );
    // The caller's deadline can land while the last worker runs.
    if (isAbandoned()) throw const LinkClosed();
    return (session: session, name: name);
  } on Object {
    session.wipe();
    rethrow;
  }
}
