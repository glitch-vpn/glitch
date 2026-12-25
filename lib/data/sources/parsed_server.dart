// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'share_link_server.dart'
    show isUnencryptedProxyLink, proxyLinkProtection;

enum ServerProtocol {
  vless('vless'),
  shadowsocks('ss'),
  trojan('trojan'),
  vmess('vmess'),
  hysteria2('hysteria2'),
  tuic('tuic'),
  anytls('anytls'),
  wireguard('wg'),
  amneziaWg('awg'),
  socks('socks'),
  http('http'),
  hysteria('hysteria'),
  mieru('mieru'),
  shadowsocksR('ssr');

  const ServerProtocol(this.label);

  final String label;
}

/// Carries no engine: which engine runs a config is decided per group by
/// [selectEngine], not per link, because one link can be carried by several
/// engines and the group has to agree on one.
class ParsedServer {
  const ParsedServer({
    required this.rawLink,
    required this.protocol,
    required this.name,
    required this.host,
    required this.port,
    this.transport,
    this.countryCode,
    this.formerLink,
  });

  final String rawLink;
  final ServerProtocol protocol;
  final String name;
  final String host;
  final int port;
  final String? transport;

  /// ISO 3166-1 alpha-2, lowercase.
  final String? countryCode;

  /// The link a store of schema 52 or older holds for the same entry, where it
  /// is another one. A refresh finds the saved server by it.
  final String? formerLink;

  ParsedServer savedAs(String? link) =>
      link == null || link == rawLink
          ? this
          : ParsedServer(
            rawLink: rawLink,
            protocol: protocol,
            name: name,
            host: host,
            port: port,
            transport: transport,
            countryCode: countryCode,
            formerLink: link,
          );

  /// Whether this is no server but a panel's words in the place of one:
  /// Remnawave's at `0.0.0.0:1`, and 3x-ui's to a blocked device.
  bool get isNote =>
      port == 1 &&
      (protocol == ServerProtocol.vless && host == '0.0.0.0' ||
          protocol == ServerProtocol.socks && host == '192.0.2.1');

  /// The address of 3x-ui's words on a subscription that is over. A proxy of
  /// the computer's own has it too, so it is a note only once that is known.
  bool get isLocalNote =>
      protocol == ServerProtocol.socks && host == '127.0.0.1' && port == 1080;

  String? get security => proxyLinkProtection(protocol, rawLink).security;

  bool get isUnencrypted => isUnencryptedProxyLink(protocol, rawLink);

  String get badgeLabel =>
      transport == null ? protocol.label : '${protocol.label} • $transport';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ParsedServer &&
          other.rawLink == rawLink &&
          other.protocol == protocol &&
          other.name == name &&
          other.host == host &&
          other.port == port &&
          other.transport == transport &&
          other.countryCode == countryCode;

  @override
  int get hashCode =>
      Object.hash(rawLink, protocol, name, host, port, transport, countryCode);

  @override
  String toString() =>
      'ParsedServer($badgeLabel, $name, $host:$port, country: $countryCode)';
}
