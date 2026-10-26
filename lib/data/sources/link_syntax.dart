// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

// What the core's Go readers take of a link, which Dart's own `Uri` and
// `String.trim` do not: a link the core refuses is never saved here, and a
// link it takes is never lost.

bool isValidPort(int port) => port > 0 && port <= 65535;

/// Go's `strconv.Atoi` for a base-10 text: an optional sign and digits, where
/// Dart's [int.tryParse] also takes `0x`.
int? parseDecimal(String text) =>
    _decimal.hasMatch(text) ? int.tryParse(text) : null;

final _decimal = RegExp(r'^[+-]?[0-9]+$');

/// Go's `strings.TrimSpace`, which leaves a byte order mark where [String.trim]
/// strips it.
String trimLikeGo(String text) => text.replaceAll(_edgeSpace, '');

const _space = r'\t\n\u000B\f\r \u0085   -     　';

final _edgeSpace = RegExp('^[$_space]+|[$_space]+\$');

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

/// `url.Parse` refuses a space or a control character in the authority, and a
/// `%` not followed by two hex digits; [Uri] takes both.
bool hasWellFormedAuthority(String link) {
  final start = link.indexOf('://');
  if (start < 0) return false;
  final rest = link.substring(start + 3);
  final end = rest.indexOf(RegExp(r'[/?#]'));
  final authority = end < 0 ? rest : rest.substring(0, end);
  return !_badAuthority.hasMatch(authority);
}

final _badAuthority = RegExp(r'[\u0000- \u007F]|%(?![0-9A-Fa-f]{2})');
