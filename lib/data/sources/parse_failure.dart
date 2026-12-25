// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import '../../core/utils/untrusted_input.dart';

sealed class ParseFailure {
  const ParseFailure(this._entry);

  final String _entry;

  /// What the failed entry is told by. A provider can put anything in a name, so
  /// one that holds a link ends at its scheme.
  String get entry => displayedText(
    _entry,
  ).replaceFirstMapped(_linkInName, (link) => '${link[1]}://…');

  @override
  String toString() => '$runtimeType($entry)';
}

final class UnsupportedScheme extends ParseFailure {
  const UnsupportedScheme(super.entry, this.scheme);

  final String scheme;
}

/// A server of a protocol the app reads that asks for something no engine
/// carries.
final class UnsupportedServer extends ParseFailure {
  const UnsupportedServer(super.entry);
}

final class FullAccessAmneziaKey extends UnsupportedServer {
  const FullAccessAmneziaKey(super.entry);
}

final class MalformedLink extends ParseFailure {
  const MalformedLink(super.entry, this.reason);

  final String reason;
}

final class MissingEndpoint extends ParseFailure {
  const MissingEndpoint(super.entry);
}

final _linkInName = RegExp(
  r'([A-Za-z][A-Za-z0-9+.-]*)\s*(?::|%3A)\s*(?:/|%2F){2}.*',
  caseSensitive: false,
);

/// Failures reach error banners, logs and the log share sheet, so an excerpt
/// naming the failed entry is its scheme and nothing after it: a link's
/// userinfo, host, port, path and payload are all credentials or addresses.
String redactEntry(String input) {
  final trimmed = input.trim();
  if (trimmed.isEmpty) return '<empty>';
  if (trimmed.contains('[Interface]')) return '[Interface] …';

  final schemeEnd = trimmed.indexOf('://');
  if (schemeEnd <= 0) return '<unrecognised input>';
  final scheme = trimmed.substring(0, schemeEnd);
  if (!_schemePattern.hasMatch(scheme)) return '<unrecognised input>';
  return '$scheme://…';
}

/// The text of [candidate] when it has the shape of a URI scheme, otherwise
/// empty: a scheme is shown to the user, and what is not one is a fragment of
/// the entry.
String schemeOrEmpty(String candidate) =>
    _schemePattern.hasMatch(candidate) ? candidate : '';

final _schemePattern = RegExp(r'^[A-Za-z][A-Za-z0-9+.-]{0,15}$');
