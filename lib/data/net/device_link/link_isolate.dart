// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';
import 'dart:isolate';
import 'dart:typed_data';

import 'cpace.dart';

/// Runs a computation away from the UI isolate. The link's key exchange and
/// its ciphers take seconds in a debug build on a weak device, so each runs
/// through one of these; a test passes a runner that proves the caller does
/// not wait on the computation's own isolate.
typedef LinkComputation =
    Future<Result> Function<Result>(FutureOr<Result> Function() computation);

Future<Result> runLinkComputation<Result>(
  FutureOr<Result> Function() computation,
) => Isolate.run(computation);

// A computation's closure holds only the bytes it works on, never a socket or
// an object that holds one. A secret crosses as bytes, is copied for the
// worker, and the copy is wiped on both sides.

/// `calculateGenerator` for [password], worked out on a worker.
Future<Uint8List> calculateGeneratorOffIsolate(
  LinkComputation compute, {
  required List<int> password,
  required Uint8List channelIdentifier,
}) {
  final passwordBytes = Uint8List.fromList(password);
  return compute(() {
    try {
      return calculateGenerator(
        passwordRelatedString: passwordBytes,
        channelIdentifier: channelIdentifier,
        sessionId: const [],
      );
    } finally {
      passwordBytes.fillRange(0, passwordBytes.length, 0);
    }
  }).whenComplete(() => passwordBytes.fillRange(0, passwordBytes.length, 0));
}

/// `publicShare` of [scalar] on a worker.
Future<Uint8List> publicShareOffIsolate(
  LinkComputation compute, {
  required Uint8List scalar,
  required Uint8List generator,
}) {
  final scalarBytes = Uint8List.fromList(scalar);
  return compute(() async {
    try {
      return await publicShare(scalar: scalarBytes, generator: generator);
    } finally {
      scalarBytes.fillRange(0, scalarBytes.length, 0);
    }
  }).whenComplete(() => scalarBytes.fillRange(0, scalarBytes.length, 0));
}

/// `intermediateSessionKey` on a worker.
Future<Uint8List?> intermediateSessionKeyOffIsolate(
  LinkComputation compute, {
  required Uint8List ownScalar,
  required Uint8List peerShare,
  required Uint8List transcript,
}) {
  final scalarBytes = Uint8List.fromList(ownScalar);
  return compute(() async {
    try {
      return await intermediateSessionKey(
        ownScalar: scalarBytes,
        peerShare: peerShare,
        sessionId: const [],
        transcript: transcript,
      );
    } finally {
      scalarBytes.fillRange(0, scalarBytes.length, 0);
    }
  }).whenComplete(() => scalarBytes.fillRange(0, scalarBytes.length, 0));
}
