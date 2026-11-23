// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';
import 'dart:isolate';
import 'dart:typed_data';

import 'cpace.dart';

/// Runs a computation away from the UI isolate. The link's key exchange and
/// its ciphers take seconds in a debug build on a weak device, so each runs
/// through one of these; a test passes a runner that delays or counts them.
typedef LinkComputation =
    Future<Computed> Function<Computed>(
      FutureOr<Computed> Function() computation,
    );

Future<Computed> runLinkComputation<Computed>(
  FutureOr<Computed> Function() computation,
) => Isolate.run(computation);

/// Runs [work] through [compute] and wipes [secrets], the copies [work] holds,
/// on the worker and again on this side, whether [compute] returns, fails or
/// throws at once. [work] holds only bytes, never a socket or an object that
/// holds one.
Future<Computed> runWithSecrets<Computed>(
  LinkComputation compute,
  List<Uint8List> secrets,
  FutureOr<Computed> Function() work,
) async {
  void wipe() {
    for (final secret in secrets) {
      secret.fillRange(0, secret.length, 0);
    }
  }

  try {
    return await compute(() async {
      try {
        return await work();
      } finally {
        wipe();
      }
    });
  } finally {
    wipe();
  }
}

Future<Uint8List> calculateGeneratorOffIsolate(
  LinkComputation compute, {
  required List<int> password,
  required Uint8List channelIdentifier,
}) {
  final passwordBytes = Uint8List.fromList(password);
  return runWithSecrets(
    compute,
    [passwordBytes],
    () => calculateGenerator(
      passwordRelatedString: passwordBytes,
      channelIdentifier: channelIdentifier,
      sessionId: const [],
    ),
  );
}

Future<Uint8List> publicShareOffIsolate(
  LinkComputation compute, {
  required Uint8List scalar,
  required Uint8List generator,
}) {
  final scalarBytes = Uint8List.fromList(scalar);
  final generatorBytes = Uint8List.fromList(generator);
  return runWithSecrets(compute, [
    scalarBytes,
    generatorBytes,
  ], () => publicShare(scalar: scalarBytes, generator: generatorBytes));
}

Future<Uint8List?> intermediateSessionKeyOffIsolate(
  LinkComputation compute, {
  required Uint8List ownScalar,
  required Uint8List peerShare,
  required Uint8List transcript,
}) {
  final scalarBytes = Uint8List.fromList(ownScalar);
  return runWithSecrets(
    compute,
    [scalarBytes],
    () => intermediateSessionKey(
      ownScalar: scalarBytes,
      peerShare: peerShare,
      sessionId: const [],
      transcript: transcript,
    ),
  );
}
