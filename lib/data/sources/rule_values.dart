// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:math';

import '../db/tables.dart';
import '../geo/geo_file_tags.dart' show maximumGeoCodeLength;

/// Whether the routing core would take this matcher.
///
/// The alphabets are the core's, not this app's: a `geosite` tag splits on `@`
/// into a tag and its attributes and may carry an interior `!` — the real
/// `geolocation-!cn` does — while a `geoip` tag takes one leading `!` for
/// negation and nothing else. A matcher the core refuses is not reported as a
/// failed rule but ignored, so the whole group routes differently than it
/// reads. The core also fails a whole start over a comma in a `domain`, `full`
/// or `keyword` matcher and over a regexp with a space beside a comma, so one
/// such entry would fail every connect; a `{2,5}` quantifier is taken. A
/// `keyword` that starts with a prefix xray reads as a matcher type is refused
/// too, since the core fails the start over it rather than match a substring.
/// Parentheses must pair in a `domain`, `full`, `keyword` or `regexp` value,
/// escaped ones included: mihomo reads them when it nests a rule.
///
/// This judges a value as it enters; [reachesSession] judges a stored one.
bool isWellFormedMatcher(RuleKind kind, String value) {
  final matcher = value.trim();
  return reachesSession(kind, matcher) &&
      switch (kind) {
        RuleKind.ip => _isAddressOrRange(matcher),
        RuleKind.regexp => _compilesInEngines(matcher),
        _ => true,
      };
}

/// Whether a stored rule is handed to the core. It takes an `ip` value the core
/// reads as a domain and a regexp an engine may not compile, which
/// [isWellFormedMatcher] refuses: a rule left out in silence lets its traffic
/// past, while the core refuses a start over a regexp it cannot compile.
/// [longestGeoCode] is what a geo code may measure where the value stands: a
/// stored one, unless the caller says its file's namespace is in front of it.
bool reachesSession(
  RuleKind kind,
  String value, {
  int longestGeoCode = maximumGeoCodeLength,
}) {
  final matcher = value.trim();
  if (matcher.isEmpty) return false;

  return switch (kind) {
    RuleKind.geosite => _isGeositeTag(matcher, longestGeoCode),
    RuleKind.geoip => _isGeoipTag(matcher, longestGeoCode),
    RuleKind.regexp =>
      _compiles(matcher) &&
          !_hasLineBreak(matcher) &&
          !_hasSpaceBesideComma(matcher) &&
          _parenthesesPair(matcher),
    RuleKind.keyword =>
      _isSeparatorFree(matcher) &&
          !_readsAsAnotherMatcher(matcher) &&
          _parenthesesPair(matcher),
    RuleKind.domain ||
    RuleKind.full => _isSeparatorFree(matcher) && _parenthesesPair(matcher),
    RuleKind.ip ||
    RuleKind.app ||
    RuleKind.process => _isSeparatorFree(matcher),
  };
}

/// Why a matcher is malformed.
enum MatcherFault { comma, regexpSpace, other }

/// Why [value] is not a matcher the core takes, or null when it is (or is
/// still blank).
MatcherFault? matcherFault(RuleKind kind, String value) {
  final matcher = value.trim();
  if (matcher.isEmpty || isWellFormedMatcher(kind, value)) return null;
  if (kind == RuleKind.regexp &&
      _compiles(matcher) &&
      !_hasLineBreak(matcher) &&
      _hasSpaceBesideComma(matcher)) {
    return MatcherFault.regexpSpace;
  }
  if (kind != RuleKind.regexp &&
      matcher.contains(',') &&
      !_hasLineBreak(matcher)) {
    return MatcherFault.comma;
  }
  return MatcherFault.other;
}

/// Why a rule would not be stored.
enum RuleFault { empty, appCannotReject, appCannotRoute, malformed }

/// What stops a rule being stored, or null when it would be: it names
/// something, it is a matcher the core takes, and it is not an `app` sent to
/// `reject`. The one judgement the rule repository and a link's plan share.
RuleFault? ruleFault(RuleKind kind, String value, RuleOutcome outcome) {
  if (value.trim().isEmpty) return RuleFault.empty;
  if (kind == RuleKind.app && outcome == RuleOutcome.reject) {
    return RuleFault.appCannotReject;
  }
  // The core takes no `process:` matcher in a route, and an `app:` rule never
  // reaches a tier.
  if ((kind == RuleKind.app || kind == RuleKind.process) &&
      outcome == RuleOutcome.route) {
    return RuleFault.appCannotRoute;
  }
  return isWellFormedMatcher(kind, value) ? null : RuleFault.malformed;
}

enum AddressFamily { ipv4, ipv6 }

/// The family a well-formed `ip` matcher is written in, or null when it is not
/// one.
AddressFamily? addressFamilyOf(String ipMatcher) {
  final matcher = ipMatcher.trim();
  if (!_isAddressOrRange(matcher)) return null;
  return _isIpv4(_splitRange(matcher).address)
      ? AddressFamily.ipv4
      : AddressFamily.ipv6;
}

/// A block as written: the address, and the prefix length when one follows a
/// slash (null for a bare address, or text that is no number).
({String address, int? prefix}) _splitRange(String matcher) {
  final slash = matcher.lastIndexOf('/');
  if (slash < 0) return (address: matcher, prefix: null);
  return (
    address: matcher.substring(0, slash),
    prefix: int.tryParse(matcher.substring(slash + 1)),
  );
}

/// Whether a well-formed `ip` matcher has prefix length zero, which both engines
/// read as every address of its family whatever the address before the slash:
/// `0.0.0.0/0`, `::/0`, and equally `1.2.3.4/0` or `ffff::/0`.
bool coversWholeAddressSpace(String ipMatcher) {
  final matcher = ipMatcher.trim();
  return addressFamilyOf(matcher) != null && _splitRange(matcher).prefix == 0;
}

/// Whether an `ip` matcher is an IPv4 address written as IPv6
/// (`::ffff:1.2.3.4`, `::ffff:102:304`, with or without a prefix), which xray
/// and mihomo read differently.
bool isIpv4MappedAddress(String ipMatcher) {
  final matcher = ipMatcher.trim();
  if (addressFamilyOf(matcher) != AddressFamily.ipv6) return false;
  final groups = _ipv6Groups(_splitRange(matcher).address);
  return groups.take(5).every((group) => group == 0) && groups[5] == 0xffff;
}

/// The ranges that carry no public traffic. For IPv4 these are the IANA
/// special-purpose blocks, local networks and multicast included, and the
/// broadcast address with the reserved block it sits in; for IPv6 it is
/// everything outside the global unicast block `2000::/3`.
const _neverPublic = {
  AddressFamily.ipv4: [
    '0.0.0.0/8',
    '10.0.0.0/8',
    '100.64.0.0/10',
    '127.0.0.0/8',
    '169.254.0.0/16',
    '172.16.0.0/12',
    '192.0.0.0/24',
    '192.0.2.0/24',
    '192.88.99.0/24',
    '192.168.0.0/16',
    '198.18.0.0/15',
    '198.51.100.0/24',
    '203.0.113.0/24',
    '224.0.0.0/4',
    '240.0.0.0/4',
  ],
  AddressFamily.ipv6: ['::/3', '4000::/2', '8000::/1'],
};

/// The families in which the `ip` matchers, together with the ranges that carry
/// no public traffic, name every address however the blocks are split. A family
/// covered but for a hole in space nobody routes to is covered: `0.0.0.0/1`,
/// `128.0.0.0/2`, `192.0.0.0/3` and `224.0.0.0/3` spare only `10.0.0.0/8` and
/// the other private ranges. A matcher that is not well formed names nothing,
/// and a family with no matcher is never named.
Set<AddressFamily> familiesSpanningPublicSpace(Iterable<String> ipMatchers) {
  final blocks = <AddressFamily, List<(BigInt, BigInt)>>{};
  for (final matcher in ipMatchers) {
    final family = addressFamilyOf(matcher);
    if (family == null) continue;
    blocks.putIfAbsent(family, () => []).add(_blockOf(matcher.trim(), family));
  }
  for (final MapEntry(key: family, value: list) in blocks.entries) {
    for (final range in _neverPublic[family]!) {
      list.add(_blockOf(range, family));
    }
  }

  final covered = <AddressFamily>{};
  for (final MapEntry(key: family, value: list) in blocks.entries) {
    list.sort((a, b) => a.$1.compareTo(b.$1));
    final last = (BigInt.one << _bits(family)) - BigInt.one;
    var reached = BigInt.from(-1);
    for (final (start, end) in list) {
      if (start > reached + BigInt.one) break;
      if (end > reached) reached = end;
    }
    if (reached == last) covered.add(family);
  }
  return covered;
}

int _bits(AddressFamily family) => family == AddressFamily.ipv4 ? 32 : 128;

(BigInt, BigInt) _blockOf(String matcher, AddressFamily family) {
  final (:address, :prefix) = _splitRange(matcher);
  final bits = _bits(family);

  var value = BigInt.zero;
  if (family == AddressFamily.ipv4) {
    for (final octet in address.split('.')) {
      value = (value << 8) | BigInt.from(int.parse(octet));
    }
  } else {
    for (final group in _ipv6Groups(address)) {
      value = (value << 16) | BigInt.from(group);
    }
  }
  final hostMask = (BigInt.one << (bits - (prefix ?? bits))) - BigInt.one;
  final start = value & ~hostMask;
  return (start, start | hostMask);
}

/// What makes two rules the same rule, folding the equivalences the published
/// routing page states: `domain` and `full` ignore case and surrounding dots
/// (`domain:.ru` is `domain:ru`), an address is one in canonical form
/// (`1.1.1.1` is `1.1.1.1/32`, an IPv6 address is written out in full), and
/// `keyword` and the geo tags ignore case. A process name, an app id and a
/// regular expression are compared as written.
String matcherKey(RuleKind kind, String value) {
  final matcher = value.trim();
  final folded = switch (kind) {
    RuleKind.regexp || RuleKind.app || RuleKind.process => matcher,
    RuleKind.domain ||
    RuleKind.full => matcher.toLowerCase().replaceAll(_surroundingDots, ''),
    RuleKind.keyword ||
    RuleKind.geosite ||
    RuleKind.geoip => matcher.toLowerCase(),
    RuleKind.ip => _canonicalRange(matcher),
  };
  return '${kind.name}:$folded';
}

final _surroundingDots = RegExp(r'^\.+|\.+$');

/// An address or a block with its prefix always written, so a bare address and
/// its single-host block read alike. Text that is neither is returned folded.
String _canonicalRange(String value) {
  final slash = value.lastIndexOf('/');
  final address = slash < 0 ? value : value.substring(0, slash);
  final prefix = slash < 0 ? null : int.tryParse(value.substring(slash + 1));

  if (_isIpv4(address)) {
    final octets = [for (final part in address.split('.')) int.parse(part)];
    return '${octets.join('.')}/${prefix ?? 32}';
  }
  final groups = _isIpv6(address) ? _ipv6Groups(address) : null;
  if (groups != null) {
    return '${groups.map((group) => group.toRadixString(16)).join(':')}/${prefix ?? 128}';
  }
  return value.toLowerCase();
}

/// The eight 16-bit groups of an address [_isIpv6] accepted.
List<int> _ipv6Groups(String address) {
  List<int> read(String side) {
    if (side.isEmpty) return const [];
    final groups = <int>[];
    for (final part in side.split(':')) {
      if (part.contains('.')) {
        final octets = [for (final octet in part.split('.')) int.parse(octet)];
        groups
          ..add(octets[0] << 8 | octets[1])
          ..add(octets[2] << 8 | octets[3]);
      } else {
        groups.add(int.parse(part, radix: 16));
      }
    }
    return groups;
  }

  final sides = address.split('::');
  final head = read(sides.first);
  if (sides.length == 1) return head;
  final tail = read(sides.last);
  return [...head, ...List.filled(8 - head.length - tail.length, 0), ...tail];
}

/// The prefixes xray's domain rule parser reads as a matcher type.
const _xrayMatcherPrefixes = [
  'regexp:',
  'domain:',
  'full:',
  'keyword:',
  'dotless:',
  'geosite:',
  'ext:',
  'ext-domain:',
  'ext-site:',
];

bool _readsAsAnotherMatcher(String value) =>
    _xrayMatcherPrefixes.any(value.startsWith);

/// The core fails a whole start over a comma in these matchers, and a newline
/// breaks a value's single line.
bool _isSeparatorFree(String value) =>
    !value.contains(',') && !_hasLineBreak(value);

/// Counts every `(` and `)` character, an escaped one too, as the core's
/// `parenthesesPair` (libglitchcore `internal/routing/routing.go`, called from
/// `validateMatcher`) does; the two must move together.
bool _parenthesesPair(String value) {
  var depth = 0;
  for (final unit in value.codeUnits) {
    if (unit == 0x28) {
      depth++;
    } else if (unit == 0x29 && --depth < 0) {
      return false;
    }
  }
  return depth == 0;
}

bool _hasLineBreak(String value) =>
    value.contains('\n') || value.contains('\r');

bool _hasSpaceBesideComma(String value) =>
    value.contains(' ,') || value.contains(', ');

/// A bare IP or CIDR block, in either family. The prefix length is checked
/// against the family it was written in: `10.0.0.0/33` addresses nothing, and
/// sqlite would store it happily.
bool _isAddressOrRange(String value) {
  final slash = value.lastIndexOf('/');
  if (slash < 0) return _isIpv4(value) || _isIpv6(value);

  final address = value.substring(0, slash);
  final length = value.substring(slash + 1);
  if (!_isDigits(length)) return false;
  final prefix = int.tryParse(length);
  if (prefix == null) return false;
  if (_isIpv4(address)) return prefix <= 32;
  return _isIpv6(address) && prefix <= 128;
}

bool _isGeositeTag(String value, int longest) {
  final segments = value.split('@');
  return segments.every(_isTagSegment) && segments.first.length <= longest;
}

bool _isGeoipTag(String value, int longest) {
  final tag = value.startsWith('!') ? value.substring(1) : value;
  return tag.isNotEmpty &&
      tag.length <= longest &&
      tag.codeUnits.every(_isTagCharacter);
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

/// The most copies nested `{n}` repeats may ask for in Go's `regexp`.
const _maximumRegexpRepeat = 1000;

/// One piece of a regexp that Go's `regexp` (xray) and regexp2 (mihomo) both
/// compile. Dart takes more: look-around, back-references, any escaped letter,
/// a class that opens with `]` and a range that ends in `\d`. It also reads `\a`
/// as the letter and not the bell, so `\a` is refused. The groups are an
/// opening and a closing parenthesis, the least count of a repeat, its most,
/// and a one-character quantifier.
final _engineRegexpPiece = RegExp(
  r'(\((?:\?:|\?<[A-Za-z_]\w*>|(?!\?)))'
  r'|(\))'
  r'|\{(\d+)(?:,(\d*))?\}'
  r'|([*+?])'
  '|\\\\[bBAz]|$_regexpSetEscape|$_regexpCharacterEscape'
  '|\\[(?:\\^|(?!\\^))(?:$_regexpClassItem)+\\]'
  r'|[^\\\[(]',
);

const _regexpCharacterEscape =
    r'\\(?:[ftnrv]|x[0-9A-Fa-f]{2}|[^0-9A-Za-z_\u0080-\uffff])';

const _regexpSetEscape =
    r'\\(?:[dDsSwW]|[pP]\{(?:C[cfos]?|L[lmotu]?|M[cen]?|N[dlo]?|P[cdefios]?|S[ckmo]?|Z[lps]?)\})';

const _regexpClassCharacter =
    '(?:(?!-[-\\[])[^\\]\\\\\\[]|\\[(?!:)|$_regexpCharacterEscape)';

const _regexpClassItem =
    '$_regexpSetEscape'
    '|$_regexpClassCharacter(?:-(?![-\\[])$_regexpClassCharacter|(?!-[^\\]]))';

/// Whether both engines compile [pattern], given that Dart does. It catches what
/// people copy from other dialects and is not complete, the total size of a
/// pattern among what it leaves: the core decides, and fails the whole start
/// over a regexp its engine does not compile.
bool _compilesInEngines(String pattern) {
  final enclosing = <int>[];
  var widest = 1;
  var copies = 1;

  for (var offset = 0; offset < pattern.length;) {
    final piece = _engineRegexpPiece.matchAsPrefix(pattern, offset);
    if (piece == null) return false;
    offset = piece.end;

    if (piece[1] != null) {
      enclosing.add(widest);
      widest = copies = 1;
    } else if (piece[2] != null) {
      if (enclosing.isEmpty) return false;
      copies = widest;
      widest = max(enclosing.removeLast(), copies);
    } else if (piece[3] case final least?) {
      final most = (piece[4] ?? '').isEmpty ? least : piece[4]!;
      final count = int.tryParse(most);
      if (count == null || count > _maximumRegexpRepeat) return false;
      copies *= max(count, 1);
      if (copies > _maximumRegexpRepeat) return false;
      widest = max(widest, copies);
    } else if (piece[5] == null) {
      copies = 1;
    }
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
    if (part.length > 3 || !_isDigits(part)) return false;
    // The core reads an octet with a leading zero as part of a name.
    if (part.length > 1 && part.startsWith('0')) return false;
    return int.parse(part) <= 255;
  });
}

bool _isDigits(String value) =>
    value.isNotEmpty &&
    value.codeUnits.every((unit) => unit >= _zero && unit <= _nine);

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
  if (groups.isNotEmpty && !value.endsWith('::') && groups.last.contains('.')) {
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
