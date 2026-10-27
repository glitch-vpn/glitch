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
/// decode. Never log [link]: it carries credentials.
String relabelLink(String link, String name) {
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
