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
// worker, and the copy is wiped on both sides, whether the runner returns,
// fails or throws at once.

void _wipe(Uint8List bytes) => bytes.fillRange(0, bytes.length, 0);

/// `calculateGenerator` for [password], worked out on a worker.
Future<Uint8List> calculateGeneratorOffIsolate(
  LinkComputation compute, {
  required List<int> password,
  required Uint8List channelIdentifier,
}) async {
  final passwordBytes = Uint8List.fromList(password);
  try {
    return await compute(() {
      try {
        return calculateGenerator(
          passwordRelatedString: passwordBytes,
          channelIdentifier: channelIdentifier,
          sessionId: const [],
        );
      } finally {
        _wipe(passwordBytes);
      }
    });
  } finally {
    _wipe(passwordBytes);
  }
}

/// `publicShare` of [scalar] on a worker.
Future<Uint8List> publicShareOffIsolate(
  LinkComputation compute, {
  required Uint8List scalar,
  required Uint8List generator,
}) async {
  final scalarBytes = Uint8List.fromList(scalar);
  final generatorBytes = Uint8List.fromList(generator);
  try {
    return await compute(() async {
      try {
        return await publicShare(
          scalar: scalarBytes,
          generator: generatorBytes,
        );
      } finally {
        _wipe(scalarBytes);
        _wipe(generatorBytes);
      }
    });
  } finally {
    _wipe(scalarBytes);
    _wipe(generatorBytes);
  }
}

/// `intermediateSessionKey` on a worker.
Future<Uint8List?> intermediateSessionKeyOffIsolate(
  LinkComputation compute, {
  required Uint8List ownScalar,
  required Uint8List peerShare,
  required Uint8List transcript,
}) async {
  final scalarBytes = Uint8List.fromList(ownScalar);
  try {
    return await compute(() async {
      try {
        return await intermediateSessionKey(
          ownScalar: scalarBytes,
          peerShare: peerShare,
          sessionId: const [],
          transcript: transcript,
        );
      } finally {
        _wipe(scalarBytes);
      }
    });
  } finally {
    _wipe(scalarBytes);
  }
}
