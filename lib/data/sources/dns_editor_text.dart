// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:convert';

import '../db/tables.dart';

/// The addresses Standard's presets name, which the migration to the schema
/// that stores the choice recognises the same way.
const standardDnsPresets = {
  StandardDns.cloudflare: '1.1.1.1',
  StandardDns.quad9: '9.9.9.9',
  StandardDns.adguard: '94.140.14.14',
  StandardDns.google: '8.8.8.8',
};

/// The choice in Standard that names [servers].
StandardDns standardDnsOf(List<String> servers) {
  if (servers.isEmpty) return StandardDns.automatic;
  if (servers.length > 1) return StandardDns.custom;
  return standardDnsPresets.keys.firstWhere(
    (preset) => standardDnsPresets[preset] == servers.single,
    orElse: () => StandardDns.custom,
  );
}

/// The resolvers typed into a field, separated by commas or line breaks:
/// trimmed, blanks dropped.
List<String> splitResolvers(String text) =>
    _resolversOf(text, RegExp(r'[,\r\n]'));

List<String> _resolversOf(String text, Pattern separator) => [
  for (final part in text.split(separator))
    if (part.trim().isNotEmpty) part.trim(),
];

/// The entries of a resolver list as the store keeps it, a JSON array of
/// strings. A null, malformed or non-array value yields none.
List<String> storedResolvers(String? encoded) {
  if (encoded == null) return const [];
  try {
    final decoded = jsonDecode(encoded);
    if (decoded is! List) return const [];
    return [
      for (final entry in decoded)
        if (entry is String && entry.trim().isNotEmpty) entry.trim(),
    ];
  } on FormatException {
    return const [];
  }
}

/// The resolvers of a stored list. An entry is one resolver, whatever it
/// carries, a comma in a query included; only a line break, which none holds,
/// ends one.
List<String> dnsResolvers(String? stored) => [
  for (final entry in storedResolvers(stored))
    ..._resolversOf(entry, RegExp(r'[\r\n]')),
];

/// Encodes a resolver field's text as the JSON array the store holds. An empty
/// result is `null`, so the column clears rather than persisting an empty array.
String? encodeDnsResolvers(String text) {
  final entries = splitResolvers(text);
  return entries.isEmpty ? null : jsonEncode(entries);
}

/// Whether the custom-hosts text is a value the store accepts: empty (which
/// clears the column) or a JSON object every one of whose entries the assembler
/// would keep. A JSON array, a bare string, or malformed text is refused so the
/// editor can block the write and mark itself invalid — the user's raw text is
/// never reformatted.
///
/// The per-entry check mirrors the assembler's `_addresses`: an entry whose
/// value is not a non-empty string or a list holding at least one non-empty
/// string is dropped there, so accepting it here would show the user a host pin
/// the core never applies.
bool isValidDnsHosts(String text) {
  if (text.trim().isEmpty) return true;
  try {
    final decoded = jsonDecode(text);
    if (decoded is! Map) return false;
    return decoded.entries.every(
      (entry) =>
          entry.key is String &&
          (entry.key as String).trim().isNotEmpty &&
          _isHostAddresses(entry.value),
    );
  } on FormatException {
    return false;
  }
}

bool _isHostAddresses(Object? value) {
  if (value is String) return value.trim().isNotEmpty;
  if (value is List) {
    return value.any((entry) => entry is String && entry.trim().isNotEmpty);
  }
  return false;
}
