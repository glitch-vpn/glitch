// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';

import '../../sources/payload_limit.dart';
import 'cpace.dart';
import 'link_failure.dart';

/// Which way the one payload of a link travels. It is part of CPace's channel
/// identifier, so a peer that expects the other direction derives another
/// generator and never agrees on a key: a listener that was opened to receive
/// cannot be made to send, and the reverse.
enum LinkDirection {
  /// The client sends and the listener receives: a config to the TV.
  toListener('to-listener'),

  /// The listener sends and the client receives: a TV's report, logs or rows.
  fromListener('from-listener');

  const LinkDirection(this.label);

  final String label;
}

/// What a key of the exchange is for. Each purpose has its own key, and the
/// label is part of the wire format.
enum LinkKeyPurpose {
  initiator('initiator'),
  responder('responder'),
  receipt('receipt'),
  payload('payload');

  const LinkKeyPurpose(this.label);

  final String label;
}

/// A deadline of the link: what it does not finish in time ends in
/// [LinkClosed].
extension LinkDeadline<T> on Future<T> {
  Future<T> within(Duration deadline) =>
      timeout(deadline, onTimeout: () => throw const LinkAbort(LinkClosed()));
}

/// A step of the exchange that cannot continue; carries the failure the end
/// reports.
final class LinkAbort implements Exception {
  const LinkAbort(this.failure);

  final LinkFailure failure;
}

const shareBytes = fieldSizeBytes;
const tagBytes = 16;
const lengthPrefixBytes = 4;

/// How long a listener stays open.
const linkLifetime = Duration(minutes: 2);

/// How long a connection has to send its share. A real client sends it the
/// moment it connects, so a silent connection is dropped sooner than a slow
/// one.
const linkShareDeadline = Duration(seconds: 2);

/// How long a peer that has its share answered has to send its proof.
const linkTagDeadline = Duration(seconds: 3);

/// How long a connection has to finish its handshake.
const linkConnectionDeadline = Duration(seconds: 10);

/// How long a proven peer has to move the payload.
const linkTransferDeadline = Duration(seconds: 60);

/// How long a client waits for the listener to take its connection: the
/// listener serves one at a time.
const linkQueueDeadline = Duration(seconds: 30);

/// The status byte a listener answers a proof with: zero for a proven peer,
/// otherwise one more than the tries it has left, so a refusal is never zero.
const linkProven = 0;

// The status is one byte, so the tries a refusal can carry stop at 254.
int refusalStatus(int triesLeft) =>
    1 + (triesLeft < 0 ? 0 : min(triesLeft, 254));

/// The tries left a refusal's [status] says. The count is the listener's word
/// and a hint, never a proof.
int triesLeftFrom(int status) => status - 1;

/// A frame's length prefix: four bytes, big endian.
Uint8List encodeLength(int length) => Uint8List.fromList([
  length >> 24 & 0xff,
  length >> 16 & 0xff,
  length >> 8 & 0xff,
  length & 0xff,
]);

/// The bytes of a stream, read by count.
final class LinkWire {
  LinkWire(this._socket) {
    _subscription = _socket.listen(
      (chunk) {
        _buffer.add(chunk);
        if (_buffer.length >= _wanted) _hold();
        _wake();
      },
      onError: (Object _) {
        _closed = true;
        _wake();
      },
      onDone: () {
        _closed = true;
        _wake();
      },
      cancelOnError: true,
    );
  }

  final Socket _socket;
  late final StreamSubscription<Uint8List> _subscription;
  final _buffer = BytesBuilder(copy: false);
  var _wanted = 0;
  var _closed = false;
  var _held = false;
  Completer<void>? _waiting;

  // Pauses nest in a subscription, so the state is kept here: one hold, one
  // release.
  void _hold() {
    if (_held) return;
    _held = true;
    _subscription.pause();
  }

  void _release() {
    if (!_held) return;
    _held = false;
    _subscription.resume();
  }

  void _wake() {
    final waiting = _waiting;
    _waiting = null;
    if (waiting != null && !waiting.isCompleted) waiting.complete();
  }

  /// Exactly [count] bytes, or [LinkAbort] with [LinkClosed] when the peer
  /// ends first. The socket is read only as far as a pending read needs, so a
  /// peer cannot make this end buffer more than a read asked for.
  Future<Uint8List> read(int count) async {
    _wanted = count;
    while (_buffer.length < count) {
      if (_closed) throw const LinkAbort(LinkClosed());
      _release();
      final waiting = _waiting ??= Completer<void>();
      await waiting.future;
    }
    _hold();
    final all = _buffer.takeBytes();
    if (all.length > count) _buffer.add(Uint8List.sublistView(all, count));
    return Uint8List.fromList(Uint8List.sublistView(all, 0, count));
  }

  void write(List<int> bytes) => _socket.add(bytes);

  Future<void> flush() => _socket.flush();

  /// Drops the connection without waiting for the peer. A read still pending
  /// ends in [LinkClosed], so a step abandoned at a deadline does not run on.
  void destroy() {
    _closed = true;
    _wake();
    unawaited(_subscription.cancel());
    _socket.destroy();
  }
}

/// A random 32-byte scalar for CPace's `sample_scalar`.
Uint8List sampleScalar(Random random) => Uint8List.fromList([
  for (var i = 0; i < fieldSizeBytes; i++) random.nextInt(256),
]);

/// The channel identifier of CPace for a link: the protocol and the direction.
Uint8List channelIdentifierFor(LinkDirection direction) =>
    lengthValueConcatenation([
      utf8.encode('glitch-link/1'),
      utf8.encode(direction.label),
    ]);

/// What the exchange's key yields: a tag for each side to prove the code, and
/// the one-shot keys of the payload and its receipt.
///
/// Every key here encrypts one message under the zero nonce and is never used
/// twice, so the nonce cannot repeat.
final class LinkSession {
  LinkSession._(this._intermediateSessionKey, this._transcript);

  final Uint8List _intermediateSessionKey;
  final Uint8List _transcript;
  var _wiped = false;

  static final _cipher = Chacha20.poly1305Aead();
  static final _derivation = Hkdf(hmac: Hmac.sha512(), outputLength: 32);
  static final _zeroNonce = Uint8List(12);

  /// Null where CPace aborts: the peer's share is a point of low order.
  static Future<LinkSession?> derive({
    required Uint8List ownScalar,
    required Uint8List peerShare,
    required Uint8List initiatorShare,
    required Uint8List responderShare,
  }) async {
    final transcript = transcriptInitiatorResponder(
      initiatorShare: initiatorShare,
      initiatorAssociatedData: const [],
      responderShare: responderShare,
      responderAssociatedData: const [],
    );
    final key = await intermediateSessionKey(
      ownScalar: ownScalar,
      peerShare: peerShare,
      sessionId: const [],
      transcript: transcript,
    );
    return key == null ? null : LinkSession._(key, transcript);
  }

  /// Overwrites the key this session holds, once nothing more is sent under it.
  void wipe() {
    _wiped = true;
    _intermediateSessionKey.fillRange(0, _intermediateSessionKey.length, 0);
  }

  Future<SecretKey> _keyFor(LinkKeyPurpose purpose) async {
    // A step abandoned at a deadline must not go on under a zeroed key.
    if (_wiped) throw const LinkAbort(LinkClosed());
    return _derive(purpose);
  }

  Future<SecretKey> _derive(LinkKeyPurpose purpose) => _derivation.deriveKey(
    secretKey: SecretKey(_intermediateSessionKey),
    nonce: const [],
    info: utf8.encode('glitch-link/1 ${purpose.label}'),
  );

  /// An authentication tag over the transcript under the purpose's key: the
  /// proof that its maker holds the same code.
  Future<Uint8List> tag(LinkKeyPurpose purpose) async {
    final box = await _cipher.encrypt(
      const <int>[],
      secretKey: await _keyFor(purpose),
      nonce: _zeroNonce,
      aad: _transcript,
    );
    return Uint8List.fromList(box.mac.bytes);
  }

  Future<bool> verifyTag(LinkKeyPurpose purpose, Uint8List received) async {
    try {
      await _cipher.decrypt(
        SecretBox(const <int>[], nonce: _zeroNonce, mac: Mac(received)),
        secretKey: await _keyFor(purpose),
        aad: _transcript,
      );
      return true;
    } on SecretBoxAuthenticationError {
      return false;
    }
  }

  /// One frame: a four-byte big-endian length of what follows, then the
  /// ciphertext and its tag.
  Future<Uint8List> sealFrame(Uint8List payload) async {
    if (payload.length > maximumPayloadBytes) {
      throw const LinkAbort(LinkPayloadTooLarge());
    }
    final box = await _cipher.encrypt(
      payload,
      secretKey: await _keyFor(LinkKeyPurpose.payload),
      nonce: _zeroNonce,
      aad: _transcript,
    );
    final length = box.cipherText.length + tagBytes;
    return Uint8List.fromList([
      ...encodeLength(length),
      ...box.cipherText,
      ...box.mac.bytes,
    ]);
  }

  /// Reads one frame. The length prefix is checked against the payload ceiling
  /// before a byte of the body is read.
  Future<Uint8List> readFrame(LinkWire wire) async {
    final prefix = await wire.read(lengthPrefixBytes);
    final length =
        prefix[0] << 24 | prefix[1] << 16 | prefix[2] << 8 | prefix[3];
    if (length < tagBytes) throw const LinkAbort(LinkClosed());
    if (length - tagBytes > maximumPayloadBytes) {
      throw const LinkAbort(LinkPayloadTooLarge());
    }
    final body = await wire.read(length);
    try {
      final clear = await _cipher.decrypt(
        SecretBox(
          Uint8List.sublistView(body, 0, length - tagBytes),
          nonce: _zeroNonce,
          mac: Mac(Uint8List.sublistView(body, length - tagBytes)),
        ),
        secretKey: await _keyFor(LinkKeyPurpose.payload),
        aad: _transcript,
      );
      return Uint8List.fromList(clear);
    } on SecretBoxAuthenticationError {
      throw const LinkAbort(LinkClosed());
    }
  }
}
