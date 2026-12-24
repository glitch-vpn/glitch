// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:convert';

import 'package:yaml/yaml.dart';

import '../../core/utils/untrusted_input.dart';
import 'link_parser.dart';
import 'link_syntax.dart';
import 'parse_failure.dart';
import 'parsed_server.dart';
import 'share_link_server.dart' show parseReservedBytes;

/// Reads the `proxies` of a Clash or mihomo document, or answers null where the
/// text is not one.
BlobParseResult? parseClashProxies(String text) {
  final proxies = _clashProxies(text);
  if (proxies == null) return null;

  final servers = <ParsedServer>[];
  final failures = <ParseFailure>[];

  for (final proxy in proxies) {
    switch (_clashProxy(proxy)) {
      case LinkParsed(:final server):
        servers.add(server);
      case LinkFailed(:final failure):
        failures.add(failure);
    }
  }

  return BlobParseResult(servers: servers, failures: failures);
}

/// The deepest indentation, in columns, a Clash document may reach. Real
/// panels stay under thirty; the cost of reading block mappings grows with the
/// square of their depth, so a body indented past this is refused unread.
const clashMaxIndentation = 1000;

/// The deepest nesting of sequences and mappings a Clash document may reach.
/// Real panels stay under twenty; `loadYaml` recurses once per level and
/// overflows the stack at a depth that differs by host, so the same depth is
/// refused on every host here, whether or not the host's stack held it.
const clashMaxNesting = 4096;

final _overIndentedLine = RegExp(
  '^ {${clashMaxIndentation + 1}}',
  multiLine: true,
);

/// A Clash document is recognised by a top-level `proxies` key. `rules` and
/// `proxy-groups` are not translated — routing arrives as a routing profile.
List<Object?>? _clashProxies(String body) {
  if (!_proxiesKey.hasMatch(body)) return null;
  if (_overIndentedLine.hasMatch(body)) return null;

  final Object? document;
  try {
    document = loadYaml(body);
  } on YamlException {
    return null;
  } on StackOverflowError {
    // `loadYaml` recurses once per level, so a document nested thousands of
    // levels deep overflows the stack rather than failing to parse.
    return null;
  }

  if (document is! YamlMap || !document.containsKey('proxies')) return null;
  if (_nestsPast(document, clashMaxNesting)) return null;

  final proxies = document['proxies'];
  return proxies is YamlList ? proxies.toList() : const [];
}

/// Whether [root] holds a sequence or mapping more than [limit] levels deep,
/// measured without recursion so the check cannot overflow as the parse did.
bool _nestsPast(Object? root, int limit) {
  final visited = Set<Object>.identity();
  final pending = <(Object?, int)>[(root, 1)];

  while (pending.isNotEmpty) {
    final (node, depth) = pending.removeLast();
    final Iterable<Object?> children;
    if (node is YamlMap) {
      children = [...node.keys, ...node.values];
    } else if (node is YamlList) {
      children = node;
    } else {
      continue;
    }
    if (depth > limit) return true;
    if (!visited.add(node as Object)) continue;
    for (final child in children) {
      pending.add((child, depth + 1));
    }
  }
  return false;
}

/// A proxy the app cannot carry is reported under its own name rather than
/// dropped, which is the same contract a bad line in a plain body gets. The
/// name is what the server list would have shown and carries no credentials.
LinkParseResult _clashProxy(Object? proxy) {
  if (proxy is! Map<Object?, Object?>) {
    return const LinkFailed(MalformedLink(_unnamed, 'not a proxy mapping'));
  }

  if (_isPastLinkLength(proxy)) {
    final name = proxy['name'];
    return LinkFailed(
      MalformedLink(
        _text(
              name is String
                  ? clippedToLength(name, maximum: maximumDisplayedText)
                  : name,
            ) ??
            _unnamed,
        'too long',
      ),
    );
  }

  final name = _text(proxy['name']);
  final type = _text(proxy['type'])?.toLowerCase() ?? '';

  return switch (type) {
    'vless' => _vless(proxy, name),
    'trojan' => _trojan(proxy, name),
    'vmess' => _vmess(proxy, name),
    'tuic' => _tuic(proxy, name),
    'anytls' => _anytls(proxy, name),
    'ss' => _shadowsocks(proxy, name),
    'hysteria2' || 'hy2' => _hysteria2(proxy, name),
    'wireguard' => _wireguard(proxy, name),
    'socks5' || 'http' => _proxyServer(proxy, name, type),
    _ => LinkFailed(UnsupportedScheme(name ?? _unnamed, schemeOrEmpty(type))),
  };
}

LinkParseResult _vless(Map<Object?, Object?> proxy, String? name) {
  final endpoint = _endpoint(proxy);
  if (endpoint == null) return LinkFailed(MissingEndpoint(name ?? _unnamed));

  final uuid = _text(proxy['uuid']);
  if (uuid == null) {
    return LinkFailed(MalformedLink(name ?? _unnamed, 'no uuid'));
  }

  final query = <String, String>{'encryption': 'none'};
  final reality = _mapping(proxy['reality-opts']);
  if (reality != null) {
    query['security'] = 'reality';
    query.addAllPresent({
      'pbk': _text(reality['public-key']),
      'sid': _text(reality['short-id']),
    });
  } else if (_flag(proxy['tls'])) {
    query['security'] = 'tls';
  }
  query.addAll(_transport(proxy));
  query.addAllPresent({'flow': _text(proxy['flow'])});

  return parseLink('vless://$uuid@$endpoint${_query(query)}${_tag(name)}');
}

LinkParseResult _trojan(Map<Object?, Object?> proxy, String? name) {
  final endpoint = _endpoint(proxy);
  if (endpoint == null) return LinkFailed(MissingEndpoint(name ?? _unnamed));

  final password = _text(proxy['password']);
  if (password == null) {
    return LinkFailed(MalformedLink(name ?? _unnamed, 'no password'));
  }

  return parseLink(
    'trojan://${Uri.encodeComponent(password)}@$endpoint'
    '${_query(_transport(proxy))}${_tag(name)}',
  );
}

/// Written as v2rayN's base64 JSON, the one form that carries an alterId, which
/// only mihomo runs.
LinkParseResult _vmess(Map<Object?, Object?> proxy, String? name) {
  final host = _text(proxy['server']);
  final port = _port(proxy['port']);
  if (host == null || port == null) {
    return LinkFailed(MissingEndpoint(name ?? _unnamed));
  }

  final uuid = _text(proxy['uuid']);
  if (uuid == null) {
    return LinkFailed(MalformedLink(name ?? _unnamed, 'no uuid'));
  }

  if (_mapping(proxy['reality-opts']) != null) {
    return LinkFailed(MalformedLink(name ?? _unnamed, 'reality'));
  }

  final network = _text(proxy['network'])?.toLowerCase() ?? 'tcp';
  final ws = _mapping(proxy['ws-opts']);
  final h2 = _mapping(proxy['h2-opts']);
  final http = _mapping(proxy['http-opts']);
  final grpc = _mapping(proxy['grpc-opts']);

  final fields = <String, Object?>{
    'v': '2',
    'ps': name,
    'add': host,
    'port': port,
    'id': uuid,
    'aid': _text(proxy['alterId']) ?? '0',
    'scy': _text(proxy['cipher']) ?? 'auto',
    'net': network,
    'tls': _flag(proxy['tls']) ? 'tls' : '',
    'sni': _text(proxy['servername']) ?? _text(proxy['sni']),
    'alpn': _joined(proxy['alpn']),
    'fp': _text(proxy['client-fingerprint']),
    'insecure': _flag(proxy['skip-cert-verify']) ? '1' : null,
  };
  switch (network) {
    case 'ws':
      if (_flag(ws?['v2ray-http-upgrade'])) fields['net'] = 'httpupgrade';
      fields['path'] = _text(ws?['path']);
      fields['host'] = _text(_mapping(ws?['headers'])?['Host']);
    case 'h2':
      fields['path'] = _text(h2?['path']);
      fields['host'] = _joined(h2?['host']);
    case 'http':
      fields['net'] = 'tcp';
      fields['type'] = 'http';
      fields['path'] = _joined(http?['path']);
      fields['host'] = _joined(_mapping(http?['headers'])?['Host']);
    case 'grpc':
      fields['path'] = _text(grpc?['grpc-service-name']);
  }

  return parseLink(
    'vmess://${base64.encode(utf8.encode(jsonEncode(fields)))}${_tag(name)}',
  );
}

LinkParseResult _anytls(Map<Object?, Object?> proxy, String? name) {
  final endpoint = _endpoint(proxy);
  if (endpoint == null) return LinkFailed(MissingEndpoint(name ?? _unnamed));

  final password = _text(proxy['password']);
  if (password == null) {
    return LinkFailed(MalformedLink(name ?? _unnamed, 'no password'));
  }

  final query = <String, String>{};
  query.addAllPresent({
    'sni': _text(proxy['sni']),
    'fp': _text(proxy['client-fingerprint']),
    'alpn': _joined(proxy['alpn']),
  });
  if (_flag(proxy['skip-cert-verify'])) query['insecure'] = '1';

  return parseLink(
    'anytls://${Uri.encodeComponent(password)}@$endpoint'
    '${_query(query)}${_tag(name)}',
  );
}

/// A v5 proxy has a uuid and a password, a v4 one a token.
LinkParseResult _tuic(Map<Object?, Object?> proxy, String? name) {
  final endpoint = _endpoint(proxy);
  if (endpoint == null) return LinkFailed(MissingEndpoint(name ?? _unnamed));

  final uuid = _text(proxy['uuid']);
  final password = _text(proxy['password']);
  final token = _text(proxy['token']);
  final userInfo =
      uuid != null && password != null
          ? '${Uri.encodeComponent(uuid)}:${Uri.encodeComponent(password)}'
          : token == null
          ? null
          : Uri.encodeComponent(token);
  if (userInfo == null) {
    return LinkFailed(MalformedLink(name ?? _unnamed, 'no uuid or token'));
  }

  final query = <String, String>{};
  query.addAllPresent({
    'sni': _text(proxy['sni']),
    'alpn': _joined(proxy['alpn']),
    'congestion_control': _text(proxy['congestion-controller']),
    'udp_relay_mode': _text(proxy['udp-relay-mode']),
    'pcs': _text(proxy['fingerprint']),
  });
  if (_flag(proxy['disable-sni'])) query['disable_sni'] = '1';
  if (_flag(proxy['skip-cert-verify'])) query['allow_insecure'] = '1';

  return parseLink('tuic://$userInfo@$endpoint${_query(query)}${_tag(name)}');
}

/// The base64 userinfo form rather than the plain one: it is what every panel
/// emits and what the core's own reader is written against.
LinkParseResult _shadowsocks(Map<Object?, Object?> proxy, String? name) {
  if (_text(proxy['plugin']) != null) {
    return LinkFailed(UnsupportedServer(name ?? _unnamed));
  }
  final endpoint = _endpoint(proxy);
  if (endpoint == null) return LinkFailed(MissingEndpoint(name ?? _unnamed));

  final cipher = _text(proxy['cipher']);
  final password = _text(proxy['password']);
  if (cipher == null || password == null) {
    return LinkFailed(MalformedLink(name ?? _unnamed, 'no cipher or password'));
  }

  final userInfo = _base64Url('$cipher:$password');
  return parseLink('ss://$userInfo@$endpoint${_tag(name)}');
}

LinkParseResult _hysteria2(Map<Object?, Object?> proxy, String? name) {
  final endpoint = _endpoint(proxy);
  if (endpoint == null) return LinkFailed(MissingEndpoint(name ?? _unnamed));

  final password = _text(proxy['password']) ?? _text(proxy['auth']);
  if (password == null) {
    return LinkFailed(MalformedLink(name ?? _unnamed, 'no password'));
  }

  final query = <String, String>{};
  query.addAllPresent({
    'sni': _text(proxy['sni']),
    'obfs': _text(proxy['obfs']),
    'obfs-password': _text(proxy['obfs-password']),
    'alpn': _joined(proxy['alpn']),
  });
  if (_flag(proxy['skip-cert-verify'])) query['insecure'] = '1';

  return parseLink(
    'hysteria2://${Uri.encodeComponent(password)}@$endpoint'
    '${_query(query)}${_tag(name)}',
  );
}

/// A `socks5` or `http` proxy as the link the core reads. `tls` makes an http
/// proxy an `https://` one, pinned by `fingerprint`; the core's SOCKS has no TLS.
LinkParseResult _proxyServer(
  Map<Object?, Object?> proxy,
  String? name,
  String type,
) {
  final endpoint = _endpoint(proxy);
  if (endpoint == null) return LinkFailed(MissingEndpoint(name ?? _unnamed));

  final isTls = _flag(proxy['tls']);
  if (isTls && type == 'socks5') {
    return LinkFailed(MalformedLink(name ?? _unnamed, 'tls'));
  }

  final username = _text(proxy['username']);
  final password = _text(proxy['password']);
  final userInfo =
      username == null && password == null
          ? ''
          : '${Uri.encodeComponent(username ?? '')}:'
              '${Uri.encodeComponent(password ?? '')}@';

  final query = <String, String>{};
  if (isTls) {
    query.addAllPresent({
      'sni': _text(proxy['sni']) ?? _text(proxy['servername']),
      'pcs': _text(proxy['fingerprint']),
    });
    if (_flag(proxy['skip-cert-verify'])) query['insecure'] = '1';
  }

  final scheme = type == 'socks5' ? 'socks5' : (isTls ? 'https' : 'http');
  return parseLink('$scheme://$userInfo$endpoint${_query(query)}${_tag(name)}');
}

/// Wrapped as `awg://` rather than left as a bare INI so the proxy keeps its
/// name: a raw `.conf` has nowhere to carry one, and the core reads both.
LinkParseResult _wireguard(Map<Object?, Object?> proxy, String? name) {
  final peers = _list(proxy['peers']);
  final peer =
      peers == null || peers.isEmpty ? proxy : _mapping(peers.first) ?? proxy;

  final endpoint = _endpoint(peer) ?? _endpoint(proxy);
  if (endpoint == null) return LinkFailed(MissingEndpoint(name ?? _unnamed));

  final ini = StringBuffer('[Interface]\n');
  final addresses =
      [_text(proxy['ip']), _text(proxy['ipv6'])].whereType<String>();

  _write(ini, 'PrivateKey', _text(proxy['private-key']));
  _write(ini, 'Address', addresses.isEmpty ? null : addresses.join(', '));
  _write(ini, 'DNS', _joined(proxy['dns']));
  _write(ini, 'MTU', _text(proxy['mtu']));

  final obfuscation = _mapping(proxy['amnezia-wg-option']);
  if (obfuscation != null) {
    for (final key in _amneziaKeys.entries) {
      _write(ini, key.value, _text(obfuscation[key.key]));
    }
  }

  ini.write('\n[Peer]\n');
  _write(ini, 'PublicKey', _text(peer['public-key']));
  _write(ini, 'PresharedKey', _text(peer['pre-shared-key']));
  _write(ini, 'AllowedIPs', _joined(peer['allowed-ips']) ?? '0.0.0.0/0, ::/0');
  _write(ini, 'Endpoint', endpoint);
  final reserved = _joined(peer['reserved']) ?? _joined(proxy['reserved']);
  if (reserved != null && parseReservedBytes(reserved) == null) {
    return LinkFailed(MalformedLink(name ?? _unnamed, 'reserved'));
  }
  _write(ini, 'Reserved', reserved);

  return parseLink(awgLinkFor(ini.toString(), name: name));
}

/// The vless and trojan options; `_vmess` keeps its own copy under the JSON
/// form's keys.
Map<String, String> _transport(Map<Object?, Object?> proxy) {
  final query = <String, String>{
    'type': _text(proxy['network'])?.toLowerCase() ?? 'tcp',
  };

  final ws = _mapping(proxy['ws-opts']);
  final grpc = _mapping(proxy['grpc-opts']);
  final h2 = _mapping(proxy['h2-opts']);

  query.addAllPresent({
    'sni': _text(proxy['servername']) ?? _text(proxy['sni']),
    'fp': _text(proxy['client-fingerprint']),
    'alpn': _joined(proxy['alpn']),
    'path': _text(ws?['path']) ?? _text(h2?['path']),
    'host': _text(_mapping(ws?['headers'])?['Host']) ?? _joined(h2?['host']),
    'serviceName': _text(grpc?['grpc-service-name']),
  });
  if (_flag(proxy['skip-cert-verify'])) query['allowInsecure'] = '1';

  return query;
}

/// An IPv6 literal has to be bracketed before it meets [Uri], and the same
/// form is what a WireGuard `Endpoint` takes.
String? _endpoint(Map<Object?, Object?> source) {
  final host = _text(source['server']);
  final port = _port(source['port']);
  if (host == null || port == null) return null;

  return hostAndPort(host, port);
}

void _write(StringBuffer ini, String key, String? value) {
  if (value != null) ini.write('$key = $value\n');
}

String _query(Map<String, String> parameters) {
  if (parameters.isEmpty) return '';

  final pairs = [
    for (final parameter in parameters.entries)
      '${parameter.key}=${Uri.encodeComponent(parameter.value)}',
  ];
  return '?${pairs.join('&')}';
}

/// The name goes back through [Uri.decodeComponent] on the way out, so a `+`
/// or an emoji in it survives the round trip only if it is encoded here. A
/// proxy without one gets no fragment, which is what makes the parser fall
/// back to `host:port` rather than to a placeholder.
String _tag(String? name) =>
    name == null ? '' : '#${Uri.encodeComponent(name)}';

String _base64Url(String value) =>
    base64Url.encode(utf8.encode(value)).replaceAll('=', '');

/// Whether [proxy], written out, is longer than a link may be. Every alias
/// counts in full, since the link repeats the text it stands for, and a
/// collection counts its entries before they are walked, so the walk ends at
/// the limit.
bool _isPastLinkLength(Map<Object?, Object?> proxy) {
  final pending = <Object?>[proxy];
  var length = 0;

  while (pending.isNotEmpty) {
    final node = pending.removeLast();
    length += switch (node) {
      String() => node.length,
      List() => node.length,
      Map() => node.length,
      _ => 0,
    };
    if (length > maximumLinkLength) return true;
    if (node is Map) {
      pending.addAll(node.values);
    } else if (node is List) {
      pending.addAll(node);
    }
  }
  return false;
}

/// Null for a sequence or a mapping: its aliases share one node, and writing it
/// out repeats that node for every alias.
String? _text(Object? value) => switch (value) {
  String() || num() || bool() => value.toString().trim().nullIfEmpty,
  _ => null,
};

int? _port(Object? value) {
  final port = value is int ? value : int.tryParse(_text(value) ?? '');
  return port != null && isValidPort(port) ? port : null;
}

bool _flag(Object? value) =>
    value is bool ? value : _text(value)?.toLowerCase() == 'true';

Map<Object?, Object?>? _mapping(Object? value) =>
    value is Map<Object?, Object?> ? value : null;

List<Object?>? _list(Object? value) => value is List ? value : null;

String? _joined(Object? value) {
  final list = _list(value);
  return list == null
      ? _text(value)
      : list.map(_text).whereType<String>().join(',').nullIfEmpty;
}

const _unnamed = '<unnamed proxy>';

const _amneziaKeys = {
  'jc': 'Jc',
  'jmin': 'Jmin',
  'jmax': 'Jmax',
  's1': 'S1',
  's2': 'S2',
  's3': 'S3',
  's4': 'S4',
  'h1': 'H1',
  'h2': 'H2',
  'h3': 'H3',
  'h4': 'H4',
};

final _proxiesKey = RegExp(r'^proxies\s*:', multiLine: true);

extension on Map<String, String> {
  void addAllPresent(Map<String, String?> entries) {
    for (final entry in entries.entries) {
      if (entry.value != null) this[entry.key] = entry.value!;
    }
  }
}

extension on String {
  String? get nullIfEmpty => isEmpty ? null : this;
}
