// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:typed_data';

import 'package:crypto/crypto.dart' as crypto;
import 'package:cryptography/cryptography.dart';

/// CPace, the balanced password-authenticated key exchange of
/// draft-irtf-cfrg-cpace-21, on the suite CPACE-X25519-SHA512 and in its
/// initiator/responder form (`transcript_ir`).
///
/// The functions are the draft's steps one by one, under its names, so that a
/// reader can hold them against sections 7 and 8.2 and appendices A and B. The
/// draft's test vectors for this suite are `test/data/net/device_link/cpace_test.dart`.

/// `G_X25519.field_size_bytes`.
const _fieldSizeBytes = 32;

/// `H.s_in_bytes` of SHA-512.
const _hashInputBlockBytes = 128;

/// `G_X25519.DSI`.
final _domainSeparation = Uint8List.fromList('CPace255'.codeUnits);

/// `G_X25519.DSI || b"_ISK"`.
final _iskDomainSeparation = Uint8List.fromList('CPace255_ISK'.codeUnits);

/// The field of Curve25519, 2^255 - 19.
final _fieldOrder = (BigInt.one << 255) - BigInt.from(19);

/// Curve25519's Montgomery parameter A.
final _montgomeryA = BigInt.from(486662);

/// The non-square Z of RFC 9380 for Curve25519 (`find_z_ell2`).
final _nonSquareZ = BigInt.two;

final _x25519 = X25519();

/// A.1.1 `prepend_len`: LEB128 length, then the data.
Uint8List prependLength(List<int> data) {
  final encodedLength = <int>[];
  var length = data.length;
  while (true) {
    if (length < 128) {
      encodedLength.add(length);
    } else {
      encodedLength.add((length & 0x7f) + 0x80);
    }
    length >>= 7;
    if (length == 0) break;
  }
  return Uint8List.fromList([...encodedLength, ...data]);
}

/// A.1.3 `lv_cat`.
Uint8List lengthValueConcatenation(List<List<int>> parts) =>
    Uint8List.fromList([for (final part in parts) ...prependLength(part)]);

/// A.2 `generator_string(DSI, PRS, CI, sid, s_in_bytes)`.
Uint8List generatorString({
  required List<int> passwordRelatedString,
  required List<int> channelIdentifier,
  required List<int> sessionId,
}) {
  final paddingLength = _max(
    0,
    _hashInputBlockBytes -
        1 -
        prependLength(passwordRelatedString).length -
        prependLength(_domainSeparation).length,
  );
  return lengthValueConcatenation([
    _domainSeparation,
    passwordRelatedString,
    Uint8List(paddingLength),
    channelIdentifier,
    sessionId,
  ]);
}

int _max(int first, int second) => first > second ? first : second;

/// A.4 `decodeUCoordinate`, RFC 7748, for 255 bits: little endian, with the
/// top bit dropped.
BigInt _decodeUCoordinate(List<int> bytes) {
  var value = BigInt.zero;
  for (var index = _fieldSizeBytes - 1; index >= 0; index--) {
    final byte =
        index == _fieldSizeBytes - 1 ? bytes[index] & 0x7f : bytes[index];
    value = (value << 8) | BigInt.from(byte);
  }
  return value;
}

/// A.4 `encodeUCoordinate`.
Uint8List _encodeUCoordinate(BigInt value) {
  final result = Uint8List(_fieldSizeBytes);
  var remaining = value;
  final mask = BigInt.from(0xff);
  for (var index = 0; index < _fieldSizeBytes; index++) {
    result[index] = (remaining & mask).toInt();
    remaining >>= 8;
  }
  return result;
}

BigInt _modular(BigInt value) => value.modPow(BigInt.one, _fieldOrder);

BigInt _inverseOrZero(BigInt value) =>
    value == BigInt.zero ? BigInt.zero : value.modInverse(_fieldOrder);

/// A.5 `elligator2` for Curve25519: the u coordinate of the curve point a
/// field element maps to. RFC 9380's `map_to_curve_elligator2`.
Uint8List _elligator2(BigInt r) {
  var denominator = _modular(BigInt.one + _nonSquareZ * r * r);
  // RFC 9380 maps a zero denominator to x1 = -A.
  final v =
      denominator == BigInt.zero
          ? _modular(-_montgomeryA)
          : _modular(-_montgomeryA * _inverseOrZero(denominator));
  final curveEquationValue = _modular(v * v * v + _montgomeryA * v * v + v);
  final legendre = curveEquationValue.modPow(
    (_fieldOrder - BigInt.one) >> 1,
    _fieldOrder,
  );
  // The Legendre symbol: 1, or q - 1 for -1.
  final epsilon =
      legendre == BigInt.one
          ? BigInt.one
          : legendre == BigInt.zero
          ? BigInt.zero
          : -BigInt.one;
  final half = _inverseOrZero(BigInt.two);
  final x = _modular(
    epsilon * v - (BigInt.one - epsilon) * _montgomeryA * half,
  );
  return _encodeUCoordinate(x);
}

/// 8.2 `G_X25519.calculate_generator(H, PRS, sid, CI)`.
Uint8List calculateGenerator({
  required List<int> passwordRelatedString,
  required List<int> channelIdentifier,
  required List<int> sessionId,
}) {
  final generatorInput = generatorString(
    passwordRelatedString: passwordRelatedString,
    channelIdentifier: channelIdentifier,
    sessionId: sessionId,
  );
  final hashed = crypto.sha512
      .convert(generatorInput)
      .bytes
      .sublist(0, _fieldSizeBytes);
  return _elligator2(_decodeUCoordinate(hashed));
}

/// `G_X25519.scalar_mult(y, g)`: X25519, which clamps the scalar and ignores
/// bit 255 of the point as RFC 7748 asks.
Future<Uint8List> scalarMultiply(List<int> scalar, List<int> point) async {
  final keyPair = await _x25519.newKeyPairFromSeed(scalar);
  final shared = await _x25519.sharedSecretKey(
    keyPair: keyPair,
    remotePublicKey: SimplePublicKey(point, type: KeyPairType.x25519),
  );
  return Uint8List.fromList(await shared.extractBytes());
}

/// The public share Y of a party: `scalar_mult(y, g)`.
Future<Uint8List> publicShare({
  required List<int> scalar,
  required List<int> generator,
}) => scalarMultiply(scalar, generator);

/// A.3.4 `transcript_ir`.
Uint8List transcriptInitiatorResponder({
  required List<int> initiatorShare,
  required List<int> initiatorAssociatedData,
  required List<int> responderShare,
  required List<int> responderAssociatedData,
}) => Uint8List.fromList([
  ...lengthValueConcatenation([initiatorShare, initiatorAssociatedData]),
  ...lengthValueConcatenation([responderShare, responderAssociatedData]),
]);

/// 7.2: `K = scalar_mult_vfy(y, Y_peer)`, aborting on the identity, then
/// `ISK = H.hash(lv_cat(DSI || b"_ISK", sid, K) || transcript)`.
///
/// Returns null where the draft says to abort: the peer's share is a point of
/// low order.
Future<Uint8List?> intermediateSessionKey({
  required List<int> ownScalar,
  required List<int> peerShare,
  required List<int> sessionId,
  required List<int> transcript,
}) async {
  final secretPoint = await scalarMultiply(ownScalar, peerShare);
  if (secretPoint.every((byte) => byte == 0)) return null;
  final input = Uint8List.fromList([
    ...lengthValueConcatenation([_iskDomainSeparation, sessionId, secretPoint]),
    ...transcript,
  ]);
  return Uint8List.fromList(crypto.sha512.convert(input).bytes);
}
