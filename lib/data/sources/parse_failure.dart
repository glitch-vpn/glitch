// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

sealed class ParseFailure {
  const ParseFailure(this.entry);

  final String entry;

  @override
  String toString() => '$runtimeType($entry)';
}

final class UnsupportedScheme extends ParseFailure {
  const UnsupportedScheme(super.entry, this.scheme);

  final String scheme;
}

final class MalformedLink extends ParseFailure {
  const MalformedLink(super.entry, this.reason);

  final String reason;
}

final class MissingEndpoint extends ParseFailure {
  const MissingEndpoint(super.entry);
}

/// Failures reach error banners, logs and the log share sheet, so an excerpt
/// identifying the failed entry must never include the credentials it carried.
String redactEntry(String input) {
  final trimmed = input.trim();
  if (trimmed.isEmpty) return '<empty>';
  if (trimmed.contains('[Interface]')) return '[Interface] …';

  final schemeEnd = trimmed.indexOf('://');
  if (schemeEnd <= 0) return '<unrecognised input>';
  final scheme = trimmed.substring(0, schemeEnd);

  final uri = Uri.tryParse(trimmed);
  if (uri == null || uri.host.isEmpty) return '$scheme://…';

  final port = uri.hasPort ? ':${uri.port}' : '';
  final userInfo = uri.userInfo.isEmpty ? '' : '…@';
  return '$scheme://$userInfo${uri.host}$port';
}
