// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

// What the core's Go readers take of a link, which Dart's own `Uri` and
// `String.trim` do not: a link the core refuses is never saved here, and a
// link it takes is never lost.

import '../../core/utils/untrusted_input.dart' show percentDecoded;

bool isValidPort(int port) => port > 0 && port <= 65535;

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
  while (start < end && _isGoSpace(text.codeUnitAt(start))) {
    start++;
  }
  while (end > start && _isGoSpace(text.codeUnitAt(end - 1))) {
    end--;
  }
  return text.substring(start, end);
}

/// The code points `unicode.IsSpace` takes.
bool _isGoSpace(int unit) =>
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

/// Go's `url.Values.Get` over a raw query: the first value of an exact-case
/// key, where [Uri.queryParameters] keeps the last. A pair that does not
/// decode, or holds a `;`, is dropped as `url.ParseQuery` drops it.
Map<String, String> firstQueryValues(String rawQuery) {
  final values = <String, String>{};
  for (final pair in rawQuery.split('&')) {
    if (pair.isEmpty || pair.contains(';')) continue;
    final equals = pair.indexOf('=');
    try {
      final key = Uri.decodeQueryComponent(
        equals < 0 ? pair : pair.substring(0, equals),
      );
      final value =
          equals < 0
              ? ''
              : Uri.decodeQueryComponent(pair.substring(equals + 1));
      values.putIfAbsent(key, () => value);
    } on ArgumentError {
      continue;
    } on FormatException {
      continue;
    }
  }
  return values;
}

/// `url.Parse` refuses a space or a control character in the authority, a
/// `%` not followed by two hex digits, and an escape of an ASCII byte in the
/// host (see [hostHasAsciiEscape]); [Uri] takes all three.
bool hasWellFormedAuthority(String link) {
  final start = link.indexOf('://');
  if (start < 0) return false;
  final rest = link.substring(start + 3);
  final end = rest.indexOf(RegExp(r'[/?#]'));
  final authority = end < 0 ? rest : rest.substring(0, end);
  return !_badAuthority.hasMatch(authority) &&
      !hostHasAsciiEscape(authority.substring(authority.lastIndexOf('@') + 1));
}

/// Whether [hostPart], the text after the last `@` of an authority, holds a
/// `%XX` that Go's `url.Parse` refuses in a host: an ASCII byte (first digit
/// 0 to 7) other than `%25`, which a zone id uses. [Uri.host] would decode
/// `%3A%3A1` to `::1` and `%31` to `1`, hiding what the link wrote, so this
/// reads the raw text.
bool hostHasAsciiEscape(String hostPart) => _asciiEscape.hasMatch(hostPart);

final _asciiEscape = RegExp(r'%(?!25)[0-7][0-9A-Fa-f]');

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
