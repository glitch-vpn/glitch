// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'mieru_link.dart';
import 'vmess_link.dart';

/// [name] replaces the mieru profile name, VMess JSON `ps` or URI fragment.
/// The result parses back to [name], except that the URI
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

/// The identity of [link] across a rename. Query order and credentials matter.
/// Never log [link]: it carries credentials.
String linkWithoutName(String link) {
  // A VMess link made of a Clash entry says its name after `#` too.
  final hash = isVmessJsonLink(link) ? link.indexOf('#') : -1;
  return _relabel(hash < 0 ? link : link.substring(0, hash), '');
}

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

  if (scheme == 'vmess' && isVmessJsonLink(link)) {
    return relabelVmessJsonLink(link, name) ?? link;
  }

  final hash = link.indexOf('#');
  final head = hash < 0 ? link : link.substring(0, hash);
  if (scheme == 'mieru' || scheme == 'mierus') {
    return relabelMieru(head, name, simple: scheme == 'mierus') ?? link;
  }
  return name.isEmpty ? head : '$head#${Uri.encodeComponent(name)}';
}

/// The schemes stored links use. Imported AmneziaVPN and INCY links are
/// stored as `awg://`.
const _schemes = {
  'mihomo',
  'xray',
  'vless',
  'vmess',
  'trojan',
  'hysteria2',
  'hy2',
  'hysteria',
  'mieru',
  'mierus',
  'tuic',
  'anytls',
  'ss',
  'awg',
  'wireguard',
  'wg',
  'socks',
  'socks5',
  'socks5h',
  'http',
  'https',
};
