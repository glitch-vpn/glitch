// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'vmess_link.dart';

/// [link] with its name replaced by [name], the rest as stored: the
/// `#fragment` of every URI scheme `parseLink` reads, and `ps` inside a VMess
/// base64 JSON payload. The result parses back to [name], except that the URI
/// form of VMess reads every `+` of a name as a space.
///
/// A link the parser would not read as a link, such as a raw INI or an unknown
/// scheme, is returned unchanged, and so is a VMess payload that does not
/// decode. A [countryCode] puts its flag and a space before the name, which
/// `splitCountryFlag` reads back as the country. Never log [link]: it carries credentials.
String relabelLink(String link, String name, {String? countryCode}) {
  final flag = _flagOf(countryCode);
  return _relabel(link, flag == null ? name : '$flag $name');
}

/// [link] with its name part removed and nothing else: the `#fragment`, or a
/// VMess JSON payload's `ps` set empty. Links of one server that differ only
/// by name give the same text. The query keeps the order it came in, so a
/// provider reordering parameters reads as another server and gets a new row:
/// a reordering is not a rename, and a refresh must not guess that a
/// normalised query carries the same credential. Never log [link]: it carries
/// credentials.
String linkWithoutName(String link) => _relabel(link, '');

/// The regional-indicator flag of a two-letter [countryCode], the pair
/// `splitCountryFlag` takes back out of a name; null for anything else.
String? _flagOf(String? countryCode) {
  final code = countryCode?.toLowerCase();
  if (code == null || !_countryCode.hasMatch(code)) return null;
  return String.fromCharCodes([
    for (final unit in code.codeUnits) unit - 0x61 + 0x1F1E6,
  ]);
}

final _countryCode = RegExp(r'^[a-z]{2}$');

String _relabel(String link, String name) {
  final schemeEnd = link.indexOf('://');
  if (schemeEnd <= 0) return link;

  final scheme = link.substring(0, schemeEnd).toLowerCase();
  if (!_schemes.contains(scheme)) return link;

  if (scheme == 'vmess' && isVmessJsonForm(link)) {
    return relabelVmessJsonLink(link, name) ?? link;
  }

  final hash = link.indexOf('#');
  final head = hash < 0 ? link : link.substring(0, hash);
  return name.isEmpty ? head : '$head#${Uri.encodeComponent(name)}';
}

/// The schemes `parseLink` reads (`link_parser.dart`, its `switch`); a scheme
/// added there is added here.
const _schemes = {
  'vless',
  'vmess',
  'trojan',
  'hysteria2',
  'hy2',
  'tuic',
  'anytls',
  'ss',
  'awg',
};
