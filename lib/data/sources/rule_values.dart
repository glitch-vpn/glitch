// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import '../db/tables.dart';

/// Whether the routing core would take this matcher.
///
/// The alphabets are the core's, not this app's: a `geosite` tag splits on `@`
/// into a tag and its attributes and may carry an interior `!` — the real
/// `geolocation-!cn` does — while a `geoip` tag takes one leading `!` for
/// negation and nothing else. A matcher the core refuses is not reported as a
/// failed rule but ignored, so the whole group routes differently than it
/// reads.
bool isWellFormedMatcher(RuleKind kind, String value) {
  final matcher = value.trim();
  if (matcher.isEmpty) return false;

  return switch (kind) {
    RuleKind.geosite => _isGeositeTag(matcher),
    RuleKind.geoip => _isGeoipTag(matcher),
    RuleKind.ip => _isAddressOrRange(matcher),
    // A comma re-splits the comma-joined tier the core receives, so a `reject`/
    // `block` regexp with one silently stops matching and its traffic escapes;
    // `{m,n}` quantifiers are refused until the plugin serializes a single tier
    // without commas.
    RuleKind.regexp => _compiles(matcher) && _isSeparatorFree(matcher),
    RuleKind.domain ||
    RuleKind.full ||
    RuleKind.keyword ||
    RuleKind.app ||
    RuleKind.process => _isSeparatorFree(matcher),
  };
}

/// `VpnRouting.toOpts()` comma-joins a bucket and the core re-splits it, so a
/// comma in a value silently turns one reviewed rule into several, and a newline
/// breaks its single line.
bool _isSeparatorFree(String value) =>
    !value.contains(',') && !value.contains('\n') && !value.contains('\r');

/// A bare IP or CIDR block, in either family. The prefix length is checked
/// against the family it was written in: `10.0.0.0/33` addresses nothing, and
/// sqlite would store it happily.
bool _isAddressOrRange(String value) {
  final slash = value.lastIndexOf('/');
  if (slash < 0) return _isIpv4(value) || _isIpv6(value);

  final address = value.substring(0, slash);
  final prefix = int.tryParse(value.substring(slash + 1));
  if (prefix == null || prefix < 0) return false;
  if (_isIpv4(address)) return prefix <= 32;
  return _isIpv6(address) && prefix <= 128;
}

bool _isGeositeTag(String value) {
  final segments = value.split('@');
  return segments.every(_isTagSegment);
}

bool _isGeoipTag(String value) {
  final tag = value.startsWith('!') ? value.substring(1) : value;
  return tag.isNotEmpty && tag.codeUnits.every(_isTagCharacter);
}

bool _isTagSegment(String segment) =>
    segment.isNotEmpty &&
    !segment.startsWith('!') &&
    segment.codeUnits.every(
      (unit) => _isTagCharacter(unit) || unit == _exclamation,
    );

bool _isTagCharacter(int unit) =>
    (unit >= _zero && unit <= _nine) ||
    (unit >= _lowerA && unit <= _lowerZ) ||
    (unit >= _upperA && unit <= _upperZ) ||
    unit == _hyphen ||
    unit == _underscore;

bool _compiles(String pattern) {
  try {
    RegExp(pattern);
  } on FormatException {
    return false;
  }
  return true;
}

/// Deliberately not the parser `untrusted_input.dart` uses for the same job. A
/// matcher is held to the dotted quad alone: `127.1` here is a domain suffix,
/// and reading it as an address the way a resolver does would reclassify the
/// rule. Merging the two would change what a rule matches.
bool _isIpv4(String value) {
  final parts = value.split('.');
  if (parts.length != 4) return false;

  return parts.every((part) {
    if (part.isEmpty || part.length > 3) return false;
    if (!part.codeUnits.every((unit) => unit >= _zero && unit <= _nine)) {
      return false;
    }
    return int.parse(part) <= 255;
  });
}

/// Written out rather than taken from `InternetAddress.tryParse`, which lives
/// in `dart:io` and would tie this layer to a platform it does not need.
bool _isIpv6(String value) {
  final sides = value.split('::');
  if (sides.length > 2) return false;

  final leading = sides.first.isEmpty ? <String>[] : sides.first.split(':');
  final trailingText = sides.length == 2 ? sides.last : '';
  final trailing = trailingText.isEmpty ? <String>[] : trailingText.split(':');
  final groups = [...leading, ...trailing];

  // A trailing IPv4 literal — `::ffff:192.0.2.1` — stands for the last two
  // groups.
  var count = groups.length;
  if (groups.isNotEmpty && groups.last.contains('.')) {
    if (!_isIpv4(groups.removeLast())) return false;
    count += 1;
  }
  if (!groups.every(_isHextet)) return false;

  return sides.length == 2 ? count < 8 : count == 8;
}

bool _isHextet(String group) =>
    group.isNotEmpty &&
    group.length <= 4 &&
    group.codeUnits.every(
      (unit) =>
          (unit >= _zero && unit <= _nine) ||
          (unit >= _lowerA && unit <= _lowerF) ||
          (unit >= _upperA && unit <= _upperF),
    );

const _exclamation = 0x21;
const _hyphen = 0x2d;
const _zero = 0x30;
const _nine = 0x39;
const _upperA = 0x41;
const _upperF = 0x46;
const _upperZ = 0x5a;
const _underscore = 0x5f;
const _lowerA = 0x61;
const _lowerF = 0x66;
const _lowerZ = 0x7a;
