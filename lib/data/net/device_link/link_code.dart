// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:math';

/// Crockford's base32: ten digits and the letters but I, L, O and U. Thirty-two
/// symbols, so each carries exactly five bits and six carry thirty.
const _alphabet = '0123456789ABCDEFGHJKMNPQRSTVWXYZ';

const linkCodeLength = 6;

/// A fresh code from the platform's secure random source, as the six symbols
/// the link's key exchange takes.
String generateLinkCode([Random? random]) {
  final source = random ?? Random.secure();
  return String.fromCharCodes([
    for (var index = 0; index < linkCodeLength; index++)
      _alphabet.codeUnitAt(source.nextInt(_alphabet.length)),
  ]);
}

/// The code as the screens show it: `K7Q-M2X`.
String displayLinkCode(String code) =>
    '${code.substring(0, linkCodeLength ~/ 2)}-'
    '${code.substring(linkCodeLength ~/ 2)}';

/// The code a person typed or a QR carried, reduced to its six symbols: case,
/// hyphens and spaces are ignored, and O, I and L read as the digits they are
/// mistaken for. Null when it is not a code.
String? normalizeLinkCode(String text) {
  final buffer = StringBuffer();
  for (final unit in text.toUpperCase().codeUnits) {
    final character = String.fromCharCode(unit);
    if (character == '-' || character.trim().isEmpty) continue;
    buffer.write(switch (character) {
      'O' => '0',
      'I' || 'L' => '1',
      _ => character,
    });
  }
  final normalized = buffer.toString();
  if (normalized.length != linkCodeLength) return null;
  if (normalized.split('').any((symbol) => !_alphabet.contains(symbol))) {
    return null;
  }
  return normalized;
}
