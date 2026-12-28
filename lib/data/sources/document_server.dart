// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'clash_document.dart';
import 'clash_yaml.dart';
import 'link_parser.dart';
import 'link_syntax.dart';
import 'mihomo_document.dart';
import 'parse_failure.dart';
import 'parsed_server.dart';
import 'share_link.dart' show splitHostPort;
import 'stored_document.dart';

LinkParseResult readDocumentServer(String link) {
  final document = StoredDocument.read(link);
  if (document == null) {
    return LinkFailed(MalformedLink(redactEntry(link), 'invalid document'));
  }
  final read = document.mihomo ? mihomoServer : xrayServer;
  try {
    return LinkParsed(read(document.chain, document.name, document.link));
  } on FormatException {
    return LinkFailed(UnsupportedServer(redactEntry(link)));
  }
}

/// The row of the document [link], which holds [chain].
ParsedServer xrayServer(List<ClashMap> chain, String label, String link) {
  final first = chain.map(_xrayEndpoint).toList().first;
  final display = splitCountryFlag(label);
  return ParsedServer(
    rawLink: link,
    protocol: first.protocol,
    host: first.host,
    port: first.port,
    transport: first.transport,
    name:
        display.name.isEmpty
            ? hostAndPort(first.host, first.port)
            : display.name,
    countryCode: display.countryCode,
  );
}

ClashMap _endpoint(ClashMap settings) {
  for (final key in ['vnext', 'servers']) {
    if (settings.field(key) != null) return settings.object(key);
  }
  return settings;
}

({ServerProtocol protocol, String host, int port, String? transport})
_xrayEndpoint(ClashMap hop) {
  final protocol = switch (hop.field('protocol')?.toString().toLowerCase()) {
    'vless' => ServerProtocol.vless,
    'vmess' => ServerProtocol.vmess,
    'trojan' => ServerProtocol.trojan,
    'shadowsocks' => ServerProtocol.shadowsocks,
    'wireguard' => ServerProtocol.wireguard,
    'socks' => ServerProtocol.socks,
    'http' => ServerProtocol.http,
    'hysteria2' || 'hysteria' => ServerProtocol.hysteria2,
    _ => throw const FormatException(),
  };
  final settings = hop.object('settings');
  final endpoint = _endpoint(settings);
  var host = endpoint.field('address');
  var port = endpoint.field('port');
  if (protocol == ServerProtocol.wireguard) {
    final peer = settings.object('peers').field('endpoint');
    if (peer is! String) throw const FormatException();
    final split = splitHostPort(peer);
    host = split?.$1;
    port = split?.$2;
  }
  if (port is ClashDecimal && port.number == port.number.truncate()) {
    port = port.number.toInt();
  }
  if (port is String) port = parseDecimal(port);
  if (host is! String ||
      host.trim().isEmpty ||
      port is! int ||
      !isValidPort(port)) {
    throw const FormatException();
  }
  final stream = hop.object('streamsettings');
  final network = stream.field('method') ?? stream.field('network');
  final transport =
      network is String && network.isNotEmpty
          ? network.toLowerCase()
          : switch (protocol) {
            ServerProtocol.vless ||
            ServerProtocol.vmess ||
            ServerProtocol.trojan => 'tcp',
            _ => null,
          };
  return (protocol: protocol, host: host, port: port, transport: transport);
}

bool _present(Object? value) => value is String && value.trim().isNotEmpty;

DocumentProtection? documentProtection(ServerProtocol protocol, String link) {
  final document = StoredDocument.read(link);
  if (document == null) return null;
  final first = document.chain.first;
  if (document.mihomo) return _mihomoProtection(protocol, first);
  final stream = first.object('streamsettings');
  final endpoint = _endpoint(first.object('settings'));
  final encryption =
      endpoint.field('encryption') ??
      endpoint.object('users').field('encryption');
  return _streamProtection(
    protocol,
    stream,
    encryption,
  ).withDownload(streamDownloadProtection(protocol, stream, encryption));
}

/// The cipher of the Shadowsocks server of a document [link], empty where it
/// names none. Null for a link that is no document.
String? documentCipher(String link) {
  final document = StoredDocument.read(link);
  if (document == null) return null;
  final first = document.chain.first;
  final cipher =
      document.mihomo
          ? first.field('cipher', mihomo: true)
          : _endpoint(first.object('settings')).field('method');
  return cipher?.toString() ?? '';
}

/// What protects the connection that the Xray [stream] downloads over, null
/// where it has none of its own.
DocumentProtection? streamDownloadProtection(
  ServerProtocol protocol,
  ClashMap stream,
  Object? encryption,
) => switch (stream.downloadStream) {
  final download? => _streamProtection(protocol, download, encryption),
  null => null,
};

DocumentProtection _streamProtection(
  ServerProtocol protocol,
  ClashMap stream,
  Object? encryption,
) {
  final tls = stream.object('tlssettings');
  // Said twice, it is whichever the engine meets last.
  final isSaidOnce = stream.saysOnce('security');
  return _protection(
    protocol,
    reality: isSaidOnce && stream.isRealityStream,
    secure: isSaidOnce && '${stream.field('security')}'.toLowerCase() == 'tls',
    encryption: encryption,
    skip:
        isSwitchedOn(tls.field('allowinsecure')) &&
        !['pinnedpeercertsha256', 'verifypeercertbyname'].any(
          (key) => switch (tls.field(key)) {
            final List values => values.any(_present),
            final value => _present(value),
          },
        ),
  );
}

typedef DocumentProtection =
    ({String? security, bool isUnencrypted, bool skipsCheck});

extension DownloadProtection on DocumentProtection {
  /// This, and no more than what protects the [download] beside it.
  DocumentProtection withDownload(DocumentProtection? download) =>
      download == null
          ? this
          : (
            security: download.security == null ? null : security,
            isUnencrypted: isUnencrypted || download.isUnencrypted,
            skipsCheck: skipsCheck || download.skipsCheck,
          );
}

/// What protects [proxy], and no more than what protects the connection it
/// downloads over.
DocumentProtection _mihomoProtection(ServerProtocol protocol, ClashMap proxy) {
  Object? option(String key) => proxy.field(key, mihomo: true);
  final own = _protection(
    protocol,
    reality: proxy.runsReality,
    secure:
        isSwitchedOn(option('tls')) ||
        const {
          ServerProtocol.trojan,
          ServerProtocol.hysteria,
          ServerProtocol.hysteria2,
          ServerProtocol.anytls,
          ServerProtocol.tuic,
        }.contains(protocol),
    encryption: option('encryption'),
    skip:
        (isSwitchedOn(option('skip-cert-verify')) ||
            protocol == ServerProtocol.tuic &&
                isSwitchedOn(option('disable-sni'))) &&
        !_present(option('fingerprint')) &&
        !_present(option('name-cert-verify')),
  );
  return own.withDownload(switch (proxy.downloadProxy) {
    final download? => _mihomoProtection(protocol, download),
    null => null,
  });
}

DocumentProtection _protection(
  ServerProtocol protocol, {
  required bool reality,
  required bool secure,
  required Object? encryption,
  required bool skip,
}) {
  final plain =
      !secure &&
      !reality &&
      switch (protocol) {
        ServerProtocol.socks ||
        ServerProtocol.http ||
        // Trojan leaves the hiding to the layer below.
        ServerProtocol.trojan => true,
        ServerProtocol.vless => const {
          '',
          'none',
        }.contains(encryption?.toString().toLowerCase() ?? ''),
        _ => false,
      };
  return (
    security:
        reality
            ? 'reality'
            : secure && protocol != ServerProtocol.http
            ? 'tls'
            : null,
    isUnencrypted: plain,
    skipsCheck: secure && !reality && skip,
  );
}

/// What the import sheet shows of the first outbound of [document], under the
/// names a link's parameters have.
Map<String, String> documentDetails(StoredDocument document) {
  final first = document.chain.first;
  String? text(Object? value) => value is String ? value : null;
  final Map<String, String?> details;
  if (document.mihomo) {
    Object? option(String key) => first.field(key, mihomo: true);
    final transport = option('${option('network')}-opts');
    details = {
      'sni': text(option('servername')) ?? text(option('sni')),
      'path':
          transport is ClashMap
              ? text(transport.field('path', mihomo: true))
              : null,
      'fp': text(option('client-fingerprint')),
    };
  } else {
    final stream = first.object('streamsettings');
    final layer = stream.object(
      '${stream.field('security')}settings'.toLowerCase(),
    );
    final network = stream.field('method') ?? stream.field('network');
    details = {
      'sni': text(layer.field('servername')),
      'path': text(
        stream.object('${network}settings'.toLowerCase()).field('path'),
      ),
      'fp': text(layer.field('fingerprint')),
    };
  }
  return {
    for (final MapEntry(:key, :value) in details.entries)
      if (value != null) key: value,
  };
}
