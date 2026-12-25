// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

// What the core's Go readers take of a link, which Dart's own `Uri` and
// `String.trim` do not: a link the core refuses is never saved here, and a
// link it takes is never lost.

import 'dart:convert' show jsonDecode, utf8;

import '../../core/utils/untrusted_input.dart' show percentDecoded;

bool isValidPort(int port) => port > 0 && port <= 65535;

int? firstPortInList(String ports) {
  final first = _firstPort.matchAsPrefix(ports.trim())?.group(0);
  final port = first == null ? null : int.tryParse(first);
  return port != null && isValidPort(port) ? port : null;
}

final _firstPort = RegExp(r'[0-9]+(?=[,-]|$)');

/// Go's `strconv.Atoi` for a base-10 text: an optional sign and digits, where
/// Dart's [int.tryParse] also takes `0x`.
int? parseDecimal(String text) =>
    _decimal.hasMatch(text) ? int.tryParse(text) : null;

final _decimal = RegExp(r'^[+-]?[0-9]+$');

/// Go's `strings.TrimSpace`, which leaves a byte order mark where [String.trim]
/// strips it. It reads each edge once, so a run of interior whitespace costs
/// nothing.
String trimLikeGo(String text) {
  var start = 0;
  var end = text.length;
  while (start < end && isGoSpace(text.codeUnitAt(start))) {
    start++;
  }
  while (end > start && isGoSpace(text.codeUnitAt(end - 1))) {
    end--;
  }
  return text.substring(start, end);
}

/// The code points `unicode.IsSpace` takes.
bool isGoSpace(int unit) =>
    (unit >= 0x09 && unit <= 0x0d) ||
    unit == 0x20 ||
    unit == 0x85 ||
    unit == 0xa0 ||
    unit == 0x1680 ||
    (unit >= 0x2000 && unit <= 0x200a) ||
    unit == 0x2028 ||
    unit == 0x2029 ||
    unit == 0x202f ||
    unit == 0x205f ||
    unit == 0x3000;

/// Takes the query before the fragment and before [Uri] normalizes escapes.
String rawLinkQuery(String link) {
  final text = trimLikeGo(link);
  final question = text.indexOf('?');
  final hash = text.indexOf('#');
  if (question < 0 || (hash >= 0 && hash < question)) return '';
  return text.substring(question + 1, hash < 0 ? text.length : hash);
}

/// Go's `url.Values.Get` over `sharelink.ParseQuery`: the first value of an
/// exact-case key.
Map<String, String> firstQueryValues(String rawQuery) {
  final values = <String, String>{};
  for (final (key, value) in _queryPairs(rawQuery)) {
    values.putIfAbsent(key, () => value);
  }
  return values;
}

/// The pairs `sharelink.ParseQuery` reads, with `&` as the only separator and
/// malformed `%` kept.
Iterable<(String, String)> _queryPairs(String rawQuery) sync* {
  String decode(String part) => unescapeKeepingPercent(part, plusIsSpace: true);

  for (final pair in rawQuery.split('&')) {
    if (pair.isEmpty) continue;
    final equals = pair.indexOf('=');
    yield (
      decode(equals < 0 ? pair : pair.substring(0, equals)),
      equals < 0 ? '' : decode(pair.substring(equals + 1)),
    );
  }
}

final _literalPercent = RegExp(r'%(?![0-9A-Fa-f]{2})');

/// XHTTP's `extra` of a link. The core takes the JSON as it stands or
/// percent-encoded once more. Null for any other text.
Object? readXhttpExtra(String extra) =>
    _decodedJson(extra) ??
    _decodedJson(unescapeShareText(extra, plusIsSpace: true));

Object? _decodedJson(String? text) {
  if (text == null) return null;
  try {
    return jsonDecode(text);
  } on FormatException {
    return null;
  }
}

/// [unescapeShareText] with a `%` that starts no escape read as a `%`.
String unescapeKeepingPercent(String text, {required bool plusIsSpace}) =>
    unescapeShareText(
      text.replaceAll(_literalPercent, '%25'),
      plusIsSpace: plusIsSpace,
    )!;

/// Go's `url.PathUnescape`, or `url.QueryUnescape` with [plusIsSpace]; null on
/// a bad escape. Invalid UTF-8 bytes read as U+FFFD.
String? unescapeShareText(String text, {required bool plusIsSpace}) {
  if (!text.contains('%') && !(plusIsSpace && text.contains('+'))) return text;
  // The UTF-8 decoder consumes a leading BOM; a share-link component keeps it.
  final bytes = <int>[0x20];
  final runes = text.runes.toList();
  for (var index = 0; index < runes.length; index++) {
    final rune = runes[index];
    if (rune == 0x25) {
      if (index + 2 >= runes.length) return null;
      final digits = String.fromCharCodes(runes.sublist(index + 1, index + 3));
      if (!hexPair.hasMatch(digits)) return null;
      bytes.add(int.parse(digits, radix: 16));
      index += 2;
    } else if (rune == 0x2b && plusIsSpace) {
      bytes.add(0x20);
    } else {
      bytes.addAll(utf8.encode(String.fromCharCode(rune)));
    }
  }
  return utf8.decode(bytes, allowMalformed: true).substring(1);
}

/// Whether Go's `url.Parse` takes the authority of [link]. [Uri] takes what Go
/// refuses, and its [Uri.host] would decode `%3A%3A1` to `::1` and `%31` to
/// `1`, hiding what the link wrote, so this reads the raw text.
bool hasWellFormedAuthority(String link) {
  final start = link.indexOf('://');
  if (start < 0) return false;
  final rest = link.substring(start + 3);
  final end = rest.indexOf(RegExp(r'[/?#]'));
  final authority = end < 0 ? rest : rest.substring(0, end);
  if (_badAuthority.hasMatch(authority)) return false;
  final at = authority.lastIndexOf('@');
  return (at < 0 || _userinfo.hasMatch(authority.substring(0, at))) &&
      isHostPartReadableByCore(authority.substring(at + 1));
}

/// Whether the core reads a host from [hostPart], the text after the last `@`
/// of an authority with its port: Go's `url.Parse` takes it and its host is
/// UTF-8.
///
/// Go leaves the bytes of a `%80` to `%FF` escape in `Hostname()`, so a host
/// whose bytes are not UTF-8 reaches the engines as a name no resolver or
/// certificate holds. Such a link is refused rather than saved in a spelling
/// [hostInCoreSpelling] cannot reproduce.
bool isHostPartReadableByCore(String hostPart) {
  if (hostPart.startsWith('[')) {
    final close = hostPart.lastIndexOf(']');
    if (close < 0 || !_isPortSuffix(hostPart.substring(close + 1))) {
      return false;
    }
    final zone = hostPart.substring(0, close).indexOf('%25');
    if (zone < 0) return _isHostText(hostPart, isZone: false);
    return _isHostText(hostPart.substring(0, zone), isZone: false) &&
        _isHostText(hostPart.substring(zone, close), isZone: true) &&
        _isHostText(hostPart.substring(close), isZone: false);
  }
  final colon = hostPart.lastIndexOf(':');
  if (colon >= 0 && !_isPortSuffix(hostPart.substring(colon))) return false;
  return _isHostText(hostPart, isZone: false);
}

bool _isPortSuffix(String text) =>
    text.isEmpty || (text.startsWith(':') && _portSuffix.hasMatch(text));

final _portSuffix = RegExp(r'^:[0-9]*$');

/// Go's `validUserinfo`.
final _userinfo = RegExp(r"^[A-Za-z0-9\-._:~!$&'()*+,;=%@]*$");

/// Go's `unescape` in host mode, or in zone mode for the text of an IPv6 zone,
/// and whether the bytes it leaves outside ASCII are UTF-8.
bool _isHostText(String text, {required bool isZone}) {
  final runes = text.runes.toList();
  final bytes = <int>[];
  for (var index = 0; index < runes.length; index++) {
    final rune = runes[index];
    if (rune == 0x25) {
      if (index + 2 >= runes.length) return false;
      final digits = String.fromCharCodes(runes.sublist(index + 1, index + 3));
      if (!hexPair.hasMatch(digits)) return false;
      final value = int.parse(digits, radix: 16);
      final isPercent = value == 0x25;
      if (isZone) {
        if (!isPercent && value != 0x20 && _isRefusedInHost(value)) {
          return false;
        }
      } else if (value < 0x80) {
        if (!isPercent) return false;
      } else {
        bytes.add(value);
      }
      index += 2;
    } else if (rune < 0x80) {
      if (_isRefusedInHost(rune)) return false;
    } else if (!isZone) {
      bytes.addAll(utf8.encode(String.fromCharCode(rune)));
    }
  }
  try {
    utf8.decode(bytes);
    return true;
  } on FormatException {
    return false;
  }
}

final hexPair = RegExp(r'^[0-9A-Fa-f]{2}$');

/// Go's `shouldEscape` for a byte of a host.
bool _isRefusedInHost(int byte) =>
    byte >= 0x80 || !_hostByte.hasMatch(String.fromCharCode(byte));

final _hostByte = RegExp(r'''^[A-Za-z0-9\-._~!$&'()*+,;=:\[\]<>"]$''');

final _badAuthority = RegExp(r'[\u0000- \u007F]|%(?![0-9A-Fa-f]{2})');

/// A host with its port as an address is written: an IPv6 literal is bracketed.
String hostAndPort(String host, int? port) {
  final shown = host.contains(':') ? '[$host]' : host;
  return port == null ? shown : '$shown:$port';
}

/// A host in the spelling the core reports for the same link: `url.Hostname`
/// in `serverinfo.FromLink`, where [Uri.host] gives an IDN as `%D0%BF…`.
String hostInCoreSpelling(String host) {
  var spelled = host;
  if (spelled.startsWith('[') && spelled.endsWith(']')) {
    spelled = spelled.substring(1, spelled.length - 1);
  }
  return percentDecoded(spelled);
}
