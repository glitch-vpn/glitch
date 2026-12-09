// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:flutter/foundation.dart';

import '../../sources/payload_limit.dart';
import 'cpace.dart';
import 'link_direction.dart';
import 'link_failure.dart';
import 'link_isolate.dart';

/// What a key of the exchange is for. Each purpose has its own key, and the
/// label is part of the wire format.
enum LinkKeyPurpose {
  initiator('initiator'),
  responder('responder'),
  initiatorName('initiator-name'),
  responderName('responder-name'),
  request('request'),
  receipt('receipt'),
  payload('payload');

  const LinkKeyPurpose(this.label);

  final String label;
}

/// A deadline of the link: what it does not finish in time ends in
/// [failure], [LinkClosed] unless the step says what a silence means.
extension LinkDeadline<T> on Future<T> {
  Future<T> within(
    Duration deadline, [
    LinkFailure failure = const LinkClosed(),
  ]) => timeout(deadline, onTimeout: () => throw failure);
}

const shareBytes = fieldSizeBytes;
const tagBytes = 16;
const lengthPrefixBytes = 4;

// A flush leaves the stream reading so a close is seen, and this is the most
// a peer may send while that lasts: one frame of the largest payload.
const _maximumFrameBytes = lengthPrefixBytes + maximumPayloadBytes + tagBytes;

/// How long proven peers may hold a listener's lifetime still, in all: a code
/// holder that connects and leaves again and again cannot keep it open past
/// this.
const linkMaximumPausedTime = Duration(minutes: 10);

/// How long a listener stays open for a peer to prove the code. A proven peer
/// is served for [linkTransferDeadline] instead, within
/// [linkMaximumPausedTime], and the time left here resumes if it goes without
/// a transfer.
const linkLifetime = Duration(minutes: 2);

/// How long a connection has to send its share. A real client sends it the
/// moment it connects, so a silent connection is dropped sooner than a slow
/// one.
const linkShareDeadline = Duration(seconds: 2);

/// How long a peer that has its share answered has to send its proof.
const linkTagDeadline = Duration(seconds: 3);

/// How long a connection has to finish its handshake.
const linkConnectionDeadline = Duration(seconds: 10);

/// How long a proven peer has, once both ends know each other's name, to
/// choose what moves and move it. The same bounds a client's wait for the
/// listener's answer to what it sent.
const linkTransferDeadline = Duration(minutes: 2);

/// Connections whose handshake a listener runs at once. A connection that
/// stalls holds one of these for its deadline and nothing else, so a few
/// hosts, or one host with many addresses, cannot hold the right peer out for
/// the sum of their deadlines. Only the decision on a proof, and the transfer
/// after it, are taken one connection at a time.
const linkMaximumHandshaking = 4;

/// How long a client waits for the listener to take its connection: the
/// listener runs a few handshakes at once, and the rest wait for a place.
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
    // The stream reports the failure; done would only repeat it, uncaught.
    _socket.done.ignore();
    _subscription = _socket.listen(
      (chunk) {
        if (_idle) {
          _endWatched();
          return;
        }
        _buffer.add(chunk);
        if (_flushing && _buffer.length > _maximumFrameBytes) {
          _markClosed();
          _flushing = false;
        }
        if (!_flushing && _buffer.length >= _wanted) _hold();
        _wake();
      },
      onError: (Object _) {
        _markClosed();
        _completePeerEnded(const LinkClosed());
        _wake();
      },
      onDone: () {
        _markClosed();
        _completePeerEnded(const LinkCodeExpired());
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
  var _flushing = false;
  var _idle = false;
  final _peerEnded = Completer<LinkFailure>();
  final _whenClosed = Completer<void>();
  Completer<void>? _waiting;

  /// Completes when the peer ends the stream, breaks it or sends a byte while
  /// the wire is watched for it ([watchForPeerEnd]). A clean end is
  /// [LinkCodeExpired], since only a listener that closed its link ends one;
  /// a socket error or a byte out of turn is [LinkClosed], a link lost.
  Future<LinkFailure> get peerEnded => _peerEnded.future;

  /// Starts watching a stream nothing is expected on: the peer leaving, or
  /// any byte it sends out of turn, completes [peerEnded]. Until [stopWatchingForPeerEnd]
  /// the stream is read and nothing is kept.
  void watchForPeerEnd() {
    _idle = true;
    if (_buffer.isNotEmpty) {
      _endWatched();
      return;
    }
    _release();
  }

  /// Stops watching: the next [read] takes the stream again.
  void stopWatchingForPeerEnd() => _idle = false;

  void _completePeerEnded(LinkFailure failure) {
    if (_idle && !_peerEnded.isCompleted) _peerEnded.complete(failure);
  }

  void _endWatched() {
    _completePeerEnded(const LinkClosed());
    destroy();
  }

  // Pauses nest in a subscription, so the state is kept here: one hold, one
  // release.
  void _hold() {
    if (_flushing || _held) return;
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

  /// Exactly [count] bytes, or [LinkClosed] when the peer
  /// ends first. The socket is read only as far as a pending read needs, so a
  /// peer cannot make this end buffer more than a read asked for.
  Future<Uint8List> read(int count) async {
    _wanted = count;
    while (_buffer.length < count) {
      if (_closed) throw const LinkClosed();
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

  /// Sends the bytes already written. A read leaves the stream paused, and the
  /// socket reports a close only while it is reading, so the wait reads again.
  /// A peer that closes can leave the flush pending after that, and the wait
  /// ends with it, as [LinkClosed].
  Future<void> flush() async {
    if (_closed) throw const LinkClosed();
    _flushing = true;
    _release();
    try {
      final peerClosed = await Future.any<bool>([
        _socket.flush().then((_) => false),
        _whenClosed.future.then((_) => true),
      ]);
      if (peerClosed) throw const LinkClosed();
    } on LinkClosed {
      rethrow;
    } on Object {
      throw const LinkClosed();
    } finally {
      _flushing = false;
      if (!_closed) _hold();
    }
  }

  void _markClosed() {
    _closed = true;
    if (!_whenClosed.isCompleted) _whenClosed.complete();
  }

  /// Drops the connection without waiting for the peer. A read still pending
  /// ends in [LinkClosed], so a step abandoned at a deadline does not run on.
  void destroy() {
    _markClosed();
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
/// twice, so the nonce cannot repeat. The ciphers run through [LinkComputation]
/// on a copy of the session key, which both holders of the copy wipe.
final class LinkSession {
  LinkSession._(this._intermediateSessionKey, this._transcript, this._compute) {
    openSessions++;
  }

  /// Sessions made and not yet wiped, for a test to see that none is left
  /// behind by a connection nobody serves.
  @visibleForTesting
  static var openSessions = 0;

  final Uint8List _intermediateSessionKey;
  final Uint8List _transcript;
  final LinkComputation _compute;
  var _wiped = false;

  /// Null where CPace aborts: the peer's share is a point of low order.
  static Future<LinkSession?> derive({
    required Uint8List ownScalar,
    required Uint8List peerShare,
    required Uint8List initiatorShare,
    required Uint8List responderShare,
    required LinkComputation compute,
  }) async {
    final transcript = transcriptInitiatorResponder(
      initiatorShare: initiatorShare,
      initiatorAssociatedData: const [],
      responderShare: responderShare,
      responderAssociatedData: const [],
    );
    final key = await intermediateSessionKeyOffIsolate(
      compute,
      ownScalar: ownScalar,
      peerShare: peerShare,
      transcript: transcript,
    );
    return key == null ? null : LinkSession._(key, transcript, compute);
  }

  /// Overwrites the key this session holds, once nothing more is sent under it.
  void wipe() {
    if (!_wiped) openSessions--;
    _wiped = true;
    _intermediateSessionKey.fillRange(0, _intermediateSessionKey.length, 0);
  }

  /// Runs [work] on a copy of the key of [purpose]'s label.
  Future<Computed> _withKey<Computed, Input>(
    LinkKeyPurpose purpose,
    Input input,
    _KeyedWork<Computed, Input> work,
  ) async {
    // A step abandoned at a deadline must not go on under a zeroed key.
    if (_wiped) throw const LinkClosed();
    final result = await _runKeyed(
      _compute,
      Uint8List.fromList(_intermediateSessionKey),
      _transcript,
      purpose.label,
      input,
      work,
    );
    if (_wiped) throw const LinkClosed();
    return result;
  }

  /// An authentication tag over the transcript under the purpose's key: the
  /// proof that its maker holds the same code.
  Future<Uint8List> tag(LinkKeyPurpose purpose) =>
      _withKey(purpose, null, _tagOf);

  Future<bool> verifyTag(LinkKeyPurpose purpose, Uint8List received) =>
      _withKey(purpose, received, _tagMatches);

  /// One frame under [purpose]'s key: a four-byte big-endian length of what
  /// follows, then the ciphertext and its tag. A [clear] over [limit] is
  /// [LinkPayloadTooLarge], and nothing is sealed.
  Future<Uint8List> sealFrame(
    LinkKeyPurpose purpose,
    Uint8List clear, {
    required int limit,
  }) {
    if (clear.length > limit) throw const LinkPayloadTooLarge();
    return _withKey(purpose, clear, _sealed);
  }

  /// Reads one frame under [purpose]'s key. The length prefix is checked
  /// against [limit] before a byte of the body is read.
  Future<Uint8List> readFrame(
    LinkWire wire,
    LinkKeyPurpose purpose, {
    required int limit,
  }) async {
    final prefix = await wire.read(lengthPrefixBytes);
    final length =
        prefix[0] << 24 | prefix[1] << 16 | prefix[2] << 8 | prefix[3];
    if (length < tagBytes) throw const LinkClosed();
    if (length - tagBytes > limit) throw const LinkPayloadTooLarge();
    final body = await wire.read(length);
    final clear = await _withKey(purpose, body, _opened);
    if (clear == null) throw const LinkClosed();
    return clear;
  }
}

typedef _KeyedWork<Computed, Input> =
    FutureOr<Computed> Function(
      Uint8List key,
      Uint8List transcript,
      String label,
      Input input,
    );

/// Top-level, so that nothing but its arguments reaches the worker.
Future<Computed> _runKeyed<Computed, Input>(
  LinkComputation compute,
  Uint8List key,
  Uint8List transcript,
  String label,
  Input input,
  _KeyedWork<Computed, Input> work,
) => runWithSecrets(compute, [key], () => work(key, transcript, label, input));

final _cipher = Chacha20.poly1305Aead();
final _derivation = Hkdf(hmac: Hmac.sha512(), outputLength: 32);
final _zeroNonce = Uint8List(12);

Future<SecretKey> _purposeKey(Uint8List sessionKey, String label) =>
    _derivation.deriveKey(
      secretKey: SecretKey(sessionKey),
      nonce: const [],
      info: utf8.encode('glitch-link/1 $label'),
    );

Future<Uint8List> _tagOf(
  Uint8List key,
  Uint8List transcript,
  String label,
  Object? _,
) async {
  final box = await _cipher.encrypt(
    const <int>[],
    secretKey: await _purposeKey(key, label),
    nonce: _zeroNonce,
    aad: transcript,
  );
  return Uint8List.fromList(box.mac.bytes);
}

Future<bool> _tagMatches(
  Uint8List key,
  Uint8List transcript,
  String label,
  Uint8List received,
) async {
  try {
    await _cipher.decrypt(
      SecretBox(const <int>[], nonce: _zeroNonce, mac: Mac(received)),
      secretKey: await _purposeKey(key, label),
      aad: transcript,
    );
    return true;
  } on SecretBoxAuthenticationError {
    return false;
  }
}

Future<Uint8List> _sealed(
  Uint8List key,
  Uint8List transcript,
  String label,
  Uint8List clear,
) async {
  final box = await _cipher.encrypt(
    clear,
    secretKey: await _purposeKey(key, label),
    nonce: _zeroNonce,
    aad: transcript,
  );
  final length = box.cipherText.length + tagBytes;
  return Uint8List.fromList([
    ...encodeLength(length),
    ...box.cipherText,
    ...box.mac.bytes,
  ]);
}

/// The frame's clear text, or null where it does not authenticate.
Future<Uint8List?> _opened(
  Uint8List key,
  Uint8List transcript,
  String label,
  Uint8List body,
) async {
  try {
    final clear = await _cipher.decrypt(
      SecretBox(
        Uint8List.sublistView(body, 0, body.length - tagBytes),
        nonce: _zeroNonce,
        mac: Mac(Uint8List.sublistView(body, body.length - tagBytes)),
      ),
      secretKey: await _purposeKey(key, label),
      aad: transcript,
    );
    return Uint8List.fromList(clear);
  } on SecretBoxAuthenticationError {
    return null;
  }
}
