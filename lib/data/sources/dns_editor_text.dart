// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:convert';

/// Decodes a stored DNS resolver list — a JSON array of strings — into the
/// lines the editor shows, one resolver per line. A null, blank, malformed, or
/// non-array value yields no lines, so the field opens empty rather than
/// surfacing raw JSON.
List<String> dnsResolverLines(String? stored) {
  if (stored == null || stored.trim().isEmpty) return const [];
  try {
    final decoded = jsonDecode(stored);
    if (decoded is! List) return const [];
    return [for (final entry in decoded) '$entry'];
  } on FormatException {
    return const [];
  }
}

/// Encodes the editor's text back to a JSON array of strings: each line is
/// trimmed and blank lines are dropped. An empty result is `null`, so the column
/// clears rather than persisting an empty array.
String? encodeDnsResolvers(String text) {
  final lines = [
    for (final line in text.split('\n'))
      if (line.trim().isNotEmpty) line.trim(),
  ];
  return lines.isEmpty ? null : jsonEncode(lines);
}

/// Whether the custom-hosts text is a value the store accepts: empty (which
/// clears the column) or a JSON object. A JSON array, a bare string, or
/// malformed text is refused so the editor can block the write and mark itself
/// invalid — the user's raw text is never reformatted.
bool isValidDnsHosts(String text) {
  if (text.trim().isEmpty) return true;
  try {
    return jsonDecode(text) is Map;
  } on FormatException {
    return false;
  }
}
