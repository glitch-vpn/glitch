// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import '../../../core/result.dart';
import 'cpace.dart';
import 'link_channel.dart';
import 'link_address.dart';
import 'link_code.dart';
import 'link_failure.dart';
import 'link_listener.dart';

/// How long a client waits for the listener to take its connection.
const linkQueueDeadline = Duration(seconds: 30);

/// The end of the link that connects: the phone or the desktop. Opens one
/// connection to a listener, proves the code, and moves the one payload.
///
/// For [LinkDirection.toListener] [payload] is sent and the result is
/// `Ok(null)` once the listener has acknowledged it; for
/// [LinkDirection.fromListener] the result is the payload received. [code] is
/// whatever was typed or scanned and is read with [normalizeLinkCode]; one
/// that is not a code throws [ArgumentError], since the screens check it first.
///
/// [address] comes from a scanned code or from typing, so it is untrusted: only
/// a private IPv4 address (`isLinkAddress`) is connected to. On Android the
/// app's own package is outside its tunnel, so a connection to any other
/// address would leave from the device's real address while the VPN reads
/// connected. Any other address is [LinkPeerNotReached], with no connection
/// made.
///
/// The listener serves one connection at a time, so [queueDeadline] is how
/// long the client waits for its turn; [connectionDeadline] bounds the rest of
/// the handshake.
Future<Result<Uint8List?, LinkFailure>> exchangeWithListener({
  required InternetAddress address,
  required int port,
  required String code,
  required LinkDirection direction,
  Uint8List? payload,
  Duration connectionDeadline = linkConnectionDeadline,
  Duration queueDeadline = linkQueueDeadline,
  Duration transferDeadline = linkTransferDeadline,
  Random? random,
}) async {
  final normalized = normalizeLinkCode(code);
  if (normalized == null) throw ArgumentError('The code is not a link code');
  if ((direction == LinkDirection.toListener) != (payload != null)) {
    throw ArgumentError('A payload is given exactly when the client sends');
  }
  if (!isLinkAddress(address)) return const Err(LinkPeerNotReached());
  final Socket socket;
  try {
    socket = await Socket.connect(address, port, timeout: connectionDeadline);
  } on Object {
    return const Err(LinkPeerNotReached());
  }
  final wire = LinkWire(socket);
  LinkSession? session;
  try {
    session = await _handshake(
      wire,
      normalized,
      direction,
      random ?? Random.secure(),
      queueDeadline,
    ).timeout(
      queueDeadline + connectionDeadline,
      onTimeout: () => throw const LinkAbort(LinkClosed()),
    );
    return await _transfer(wire, session, payload).timeout(
      transferDeadline,
      onTimeout: () => throw const LinkAbort(LinkClosed()),
    );
  } on LinkAbort catch (abort) {
    return Err(abort.failure);
  } on Object {
    return const Err(LinkClosed());
  } finally {
    session?.wipe();
    wire.destroy();
  }
}

Future<LinkSession> _handshake(
  LinkWire wire,
  String code,
  LinkDirection direction,
  Random random,
  Duration queueDeadline,
) async {
  final generator = calculateGenerator(
    passwordRelatedString: code.codeUnits,
    channelIdentifier: channelIdentifierFor(direction),
    sessionId: const [],
  );
  final scalar = sampleScalar(random);
  final initiatorShare = await publicShare(
    scalar: scalar,
    generator: generator,
  );
  wire.write(initiatorShare);
  final responderShare = await wire
      .read(shareBytes)
      .timeout(
        queueDeadline,
        onTimeout: () => throw const LinkAbort(LinkClosed()),
      );
  final session = await LinkSession.derive(
    ownScalar: scalar,
    peerShare: responderShare,
    initiatorShare: initiatorShare,
    responderShare: responderShare,
  );
  if (session == null) throw const LinkAbort(LinkClosed());
  wire.write(await session.tag(LinkKeyPurpose.initiator));
  final status = (await wire.read(1)).single;
  if (status != 0) {
    // The count is the listener's word and only a hint; the refusal is not.
    throw LinkAbort(LinkWrongCode(triesLeft: status - 1));
  }
  if (!await session.verifyTag(
    LinkKeyPurpose.responder,
    await wire.read(tagBytes),
  )) {
    throw const LinkAbort(LinkClosed());
  }
  return session;
}

Future<Result<Uint8List?, LinkFailure>> _transfer(
  LinkWire wire,
  LinkSession session,
  Uint8List? payload,
) async {
  if (payload != null) {
    wire.write(await session.sealFrame(payload));
    await wire.flush();
    if (!await session.verifyTag(
      LinkKeyPurpose.receipt,
      await wire.read(tagBytes),
    )) {
      throw const LinkAbort(LinkClosed());
    }
    return const Ok(null);
  }
  final received = await session.readFrame(wire);
  wire.write(await session.tag(LinkKeyPurpose.receipt));
  await wire.flush();
  return Ok(received);
}
