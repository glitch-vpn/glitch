// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:convert';

import '../../core/utils/untrusted_input.dart';
import 'clash_yaml.dart';
import 'link_parser.dart';
import 'link_syntax.dart';
import 'mihomo_document.dart';
import 'parse_failure.dart';
import 'parsed_server.dart';
import 'payload_limit.dart';
import 'share_link_server.dart' show parseReservedBytes;
import 'stored_document.dart';

export 'clash_yaml.dart' show clashMaxNesting;

const clashMaxIndentation = 1000;

final _overIndentedLine = RegExp(
  '^ {${clashMaxIndentation + 1}}',
  multiLine: true,
);

BlobParseResult? parseClashProxies(String text) {
  if (!_proxiesKey.hasMatch(text) || _overIndentedLine.hasMatch(text)) {
    return null;
  }
  final root = readClashYaml(text);
  if (root is! ClashMap || !root.containsKey('proxies')) return null;
  final proxies = _list(root['proxies']) ?? const [];
  final servers = <ParsedServer>[];
  final failures = <ParseFailure>[];
  // A null target is a group or an ambiguous name.
  final targets = <String, ClashMap?>{};
  for (final list in [proxies, _list(root['proxy-groups']) ?? const []]) {
    for (final proxy in list.whereType<ClashMap>()) {
      try {
        final name = mihomoName(_field(proxy, 'name'));
        if (name.isNotEmpty) {
          targets[name] =
              list == proxies && !targets.containsKey(name) ? proxy : null;
        }
      } on FormatException {
        continue;
      }
    }
  }

  final hops = _Hops(targets);
  final budget = ImportExpansionBudget();
  for (final proxy in proxies) {
    if (proxy is! ClashMap) {
      failures.add(const MalformedLink(_unnamed, 'not a proxy mapping'));
      continue;
    }
    if (const {'direct', 'reject', 'dns'}.contains(_type(proxy))) continue;
    var name = _unnamed;
    try {
      final label = cleanMihomoName(mihomoName(_field(proxy, 'name')));
      name = displayedText(label).nullIfEmpty ?? _unnamed;
      checkMihomoEntry(proxy);
      final result = _clashProxy(proxy, label, hops);
      switch (result) {
        case LinkParsed(:final server):
          budget.take(utf8.encode(server.rawLink).length);
          servers.add(server);
        case LinkFailed(:final failure):
          failures.add(failure);
      }
    } on FormatException catch (error) {
      failures.add(
        error.message == 'too long'
            ? MalformedLink(name, 'too long')
            : UnsupportedServer(name),
      );
    }
  }
  return BlobParseResult(servers: servers, failures: failures);
}

Object? _field(ClashMap proxy, String key) {
  if (proxy.containsKey(key)) return proxy[key];
  for (final entry in proxy.entries) {
    if (mihomoKey(entry.key) == key) return entry.value;
  }
  return null;
}

const _protocols = {
  'vless': ServerProtocol.vless,
  'vmess': ServerProtocol.vmess,
  'trojan': ServerProtocol.trojan,
  'tuic': ServerProtocol.tuic,
  'anytls': ServerProtocol.anytls,
  'ss': ServerProtocol.shadowsocks,
  'ssr': ServerProtocol.shadowsocksR,
  'hysteria2': ServerProtocol.hysteria2,
  'hysteria': ServerProtocol.hysteria,
  'mieru': ServerProtocol.mieru,
  'socks5': ServerProtocol.socks,
  'http': ServerProtocol.http,
};

LinkParseResult _clashProxy(ClashMap source, String label, _Hops hops) {
  final name = label.trim().nullIfEmpty;
  final type = _type(source);
  final proxy = _foldedKeys(source);
  if (type == 'wireguard') return _wireguard(proxy, name);
  if (_uncheckedHttp(type, proxy)) {
    return LinkFailed(
      MalformedLink(displayedText(name ?? _unnamed), 'skips verification'),
    );
  }
  final protocol = _protocols[type];
  if (protocol == null) {
    return LinkFailed(
      UnsupportedScheme(displayedText(name ?? _unnamed), schemeOrEmpty(type)),
    );
  }
  if (_fitsLink(type, proxy)) return _asLink(type, proxy, name);
  final link = documentLink(hops.chainFrom(source), label, mihomo: true);
  return LinkParsed(mihomoServer([source], label, link));
}

LinkParseResult _asLink(String type, ClashMap proxy, String? name) =>
    switch (type) {
      'vless' => _vless(proxy, name),
      'trojan' => _trojan(proxy, name),
      'vmess' => _vmess(proxy, name),
      'tuic' => _tuic(proxy, name),
      'anytls' => _anytls(proxy, name),
      'ss' => _shadowsocks(proxy, name),
      'hysteria2' => _hysteria2(proxy, name),
      'socks5' || 'http' => _proxyServer(proxy, name, type),
      _ => LinkFailed(UnsupportedServer(name ?? _unnamed)),
    };

/// The same projection used for a plain link. Only a pairing key, never a
/// configuration to hand to an engine.
String clashRefreshLink(String link) {
  if (!link.startsWith('mihomo://')) return link;
  final document = StoredDocument.read(link);
  if (document == null) return link;
  final proxy = document.chain.first;
  if (_asLink(_type(proxy), _foldedKeys(proxy), null) case LinkParsed(
    :final server,
  )) {
    return server.rawLink;
  }
  return link;
}

/// The row of the document [link], which holds [chain].
ParsedServer mihomoServer(List<ClashMap> chain, String label, String link) {
  final folded = [for (final hop in chain) _foldedKeys(hop)];
  for (final hop in folded) {
    if (!_isDocumentServer(_type(hop), hop)) throw const FormatException();
  }
  final proxy = folded.first;
  final protocol = _protocols[_type(proxy)]!;
  final host = _text(proxy['server'])!;
  final port = _documentPort(proxy)!;
  final display = splitCountryFlag(label);
  final transport = switch (protocol) {
    ServerProtocol.hysteria => _text(proxy['protocol']) ?? 'udp',
    ServerProtocol.mieru =>
      _text(proxy['transport']) ?? _text(proxy['protocol']) ?? 'tcp',
    ServerProtocol.vless ||
    ServerProtocol.vmess ||
    ServerProtocol.trojan => _text(proxy['network']) ?? 'tcp',
    _ => _text(proxy['network']),
  };
  return ParsedServer(
    rawLink: link,
    protocol: protocol,
    host: host,
    port: port,
    name: display.name.nullIfEmpty ?? hostAndPort(host, port),
    countryCode: display.countryCode,
    transport: transport?.toLowerCase(),
  );
}

bool _isDocumentServer(String type, ClashMap proxy) =>
    _protocols.containsKey(type) &&
    !_uncheckedHttp(type, proxy) &&
    _text(proxy['server']) != null &&
    _documentPort(proxy) != null;

typedef _Hop = ({String outbound, String? next});

/// Every entry as one outbound of a chain, written once however many servers
/// dial through it.
class _Hops {
  _Hops(this.targets);
  final Map<String, ClashMap?> targets;
  final _written = Map<ClashMap, _Hop?>.identity();

  List<String> chainFrom(ClashMap proxy) {
    final chain = <String>[];
    ClashMap? entry = proxy;
    while (entry != null) {
      final hop = _written.putIfAbsent(entry, () => _write(entry!));
      if (hop == null || chain.length >= maximumDocumentHops) {
        throw const FormatException();
      }
      chain.add(hop.outbound);
      if (hop.next == null) return chain;
      entry = targets[hop.next];
    }
    throw const FormatException();
  }

  _Hop? _write(ClashMap entry) {
    try {
      checkMihomoEntry(entry);
      final type = _type(entry);
      final proxy = _foldedKeys(entry);
      if (!_isDocumentServer(type, proxy)) return null;
      final outbound = {
        for (final field in entry.entries)
          if (!const {'type', 'dialer-proxy'}.contains(mihomoKey(field.key)))
            field.key: field.value,
        'type': type,
      };
      return (
        outbound: outboundJson(outbound, mihomo: true),
        next:
            proxy.containsKey('dialer-proxy')
                ? mihomoName(proxy['dialer-proxy'])
                : null,
      );
    } on FormatException {
      return null;
    }
  }
}

/// The type as mihomo spells it.
String _type(ClashMap proxy) {
  final type = _text(_field(proxy, 'type'))?.toLowerCase() ?? '';
  return type == 'hy2' ? 'hysteria2' : type;
}

/// mihomo matches option names in any case and with `_` for `-`. The names in
/// `headers` are the provider's own.
ClashMap _foldedKeys(ClashMap options) => {
  for (final MapEntry(:key, :value) in options.entries)
    mihomoKey(key):
        value is ClashMap && mihomoKey(key) != 'headers'
            ? _foldedKeys(value)
            : value,
};

bool _uncheckedHttp(String type, ClashMap proxy) =>
    type == 'http' && _flag(proxy['tls']) && _flag(proxy['skip-cert-verify']);

int? _documentPort(ClashMap proxy) {
  final port = proxy['port'];
  if (port == null) {
    final ports = _text(proxy['ports'] ?? proxy['port-range']);
    return ports == null ? null : firstPortInList(ports.split('/').first);
  }
  final number = port is String ? clashNumber(port) : port;
  return _port(number is ClashDecimal ? number.number.toInt() : number);
}

const _tlsKeys = {'sni', 'alpn', 'skip-cert-verify', 'client-fingerprint'};
const _streamKeys = {
  ..._tlsKeys,
  'servername',
  'network',
  'ws-opts',
  'h2-opts',
  'grpc-opts',
};
const _linkKeys = {
  'vless': {
    ..._streamKeys,
    'uuid',
    'tls',
    'flow',
    'reality-opts',
    'encryption',
  },
  'vmess': {..._streamKeys, 'uuid', 'tls', 'alterid', 'cipher', 'http-opts'},
  'trojan': {..._streamKeys, 'password'},
  'ss': {'cipher', 'password'},
  'anytls': {..._tlsKeys, 'password'},
  'tuic': {
    'uuid',
    'token',
    'password',
    'sni',
    'alpn',
    'congestion-controller',
    'udp-relay-mode',
    'fingerprint',
    'disable-sni',
    'skip-cert-verify',
  },
  'hysteria2': {
    'password',
    'auth',
    'sni',
    'alpn',
    'skip-cert-verify',
    'obfs',
    'obfs-password',
  },
  'socks5': {'username', 'password', 'tls'},
  'http': {
    'username',
    'password',
    'tls',
    'sni',
    'servername',
    'fingerprint',
    'skip-cert-verify',
  },
};

/// Options that make no document whatever they say: only this device decides
/// them, mihomo has none of the name for the type, or they only save time, which
/// is not worth the Xray engine a document costs the server.
const _silentKeys = {
  'type',
  'name',
  'udp',
  'interface-name',
  'routing-mark',
  'serverdescription',
};
const _silentKeysOfType = {
  'vless': {'alterid', 'cipher', 'xudp', 'sni', 'tcp-opts', 'raw-opts'},
  'vmess': {'sni', 'tcp-opts', 'raw-opts'},
  'trojan': {'tls', 'tcp-opts', 'raw-opts'},
  'ss': {
    'network',
    'tls',
    'servername',
    'client-fingerprint',
    // Hiddify writes it for every server, and a document would lose Xray.
    'udp-over-tcp',
    'udp-over-tcp-version',
  },
  'tuic': {'reduce-rtt'},
  'hysteria2': {'client-fingerprint', 'up', 'down'},
  // The core runs an HTTP proxy from a link only.
  'http': {'tfo', 'mptcp', 'ip-version', 'client-fingerprint', 'smux'},
};
const _tlsOnlyKeys = {..._tlsKeys, 'servername', 'fingerprint'};

/// Whether the link of [type] says everything [proxy] sets.
bool _fitsLink(String type, ClashMap proxy) {
  final keys = _linkKeys[type];
  if (keys == null || proxy.containsKey('dialer-proxy')) return false;
  if (type == 'trojan' &&
      (_text(proxy['sni']) ?? _text(proxy['servername'])) !=
          (_text(proxy['servername']) ?? _text(proxy['sni']))) {
    return false;
  }
  final isProxyServer = type == 'socks5' || type == 'http';
  return proxy.entries.every((entry) {
    final MapEntry(:key, :value) = entry;
    if (key == 'reality-opts' && value != null) {
      return type == 'vless' &&
          proxy['tls'] != false &&
          proxy['tls'] != 'false' &&
          _options(value, {
            'public-key': _plain,
            'short-id': _plain,
            // The core sends the ML-KEM share unless told not to.
            'support-x25519mlkem768': (share) => share == true,
          }, isUnset: (value) => value == null || value == '') &&
          _text((value as ClashMap)['public-key']) != null;
    }
    if (_isUnset(value) ||
        _silentKeys.contains(key) ||
        (_silentKeysOfType[type]?.contains(key) ?? false) ||
        isProxyServer && !_flag(proxy['tls']) && _tlsOnlyKeys.contains(key)) {
      return true;
    }
    return switch (key) {
      'ip-version' => value == 'dual',
      'packet-encoding' => value == 'xudp',
      'smux' || 'ss-opts' => value is ClashMap && !_flag(value['enabled']),
      'ech-opts' => value is ClashMap && !_flag(value['enable']),
      'server' || 'port' => _plain(value),
      _ when !keys.contains(key) => false,
      'tls' => _boolean(value) && (type != 'socks5' || !_flag(value)),
      'disable-sni' || 'skip-cert-verify' => _boolean(value),
      'encryption' => value == 'none',
      'alpn' => _joinedText(value),
      'ws-opts' => _options(value, {
        'path': _plain,
        'headers': (headers) => _options(headers, {'Host': _plain}),
        'max-early-data': _anything,
        'early-data-header-name': _anything,
        if (type == 'vmess') 'v2ray-http-upgrade': _boolean,
        if (type == 'vmess') 'v2ray-http-upgrade-fast-open': _anything,
      }),
      'h2-opts' => _options(value, {'path': _plain, 'host': _joinedText}),
      'grpc-opts' => _options(value, {'grpc-service-name': _plain}),
      'http-opts' => _options(value, {
        'path': _joinedText,
        'headers': (headers) => _options(headers, {'Host': _joinedText}),
        // Panels put it here, where mihomo does not look for it.
        'host': _anything,
      }),
      _ => _plain(value),
    };
  });
}

/// A value mihomo reads as if the option were absent.
bool _isUnset(Object? value) => switch (value) {
  null || '' || false || 0 => true,
  Map(isEmpty: true) || List(isEmpty: true) => true,
  _ => false,
};

bool _anything(Object? value) => true;

bool _plain(Object? value) =>
    value is int || value is String && value == value.trim();
bool _boolean(Object? value) =>
    value is bool || value is int || value == 'true' || value == 'false';
bool _joinedText(Object? value) =>
    value is List ? value.every(_plain) : _plain(value);
bool _options(
  Object? value,
  Map<String, bool Function(Object?)> keys, {
  bool Function(Object?) isUnset = _isUnset,
}) =>
    value is ClashMap &&
    value.entries.every(
      (entry) =>
          isUnset(entry.value) || (keys[entry.key]?.call(entry.value) ?? false),
    );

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
    'aid': _text(proxy['alterid']) ?? '0',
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
  }

  final scheme = type == 'socks5' ? 'socks5' : (isTls ? 'https' : 'http');
  return parseLink('$scheme://$userInfo$endpoint${_query(query)}${_tag(name)}');
}

/// Only a dialer refuses the server. What the INI has no line for is the
/// session's own to decide, such as how the endpoint is looked up, or has no
/// effect on a UDP tunnel.
LinkParseResult _wireguard(ClashMap proxy, String? name) {
  if (proxy.containsKey('dialer-proxy')) throw const FormatException();
  final ini = StringBuffer('[Interface]\n');
  final addresses =
      [_text(proxy['ip']), _text(proxy['ipv6'])].whereType<String>();

  _write(ini, 'PrivateKey', proxy['private-key']);
  _write(ini, 'Address', addresses.isEmpty ? null : addresses.join(', '));
  _write(ini, 'DNS', proxy['dns']);
  _write(ini, 'MTU', proxy['mtu']);

  final options = proxy['amnezia-wg-option'];
  if (options != null) {
    if (options is! ClashMap ||
        !options.keys.every(
          (key) => key == 'version' || _amneziaKeys.containsKey(key),
        )) {
      throw const FormatException();
    }
    for (final MapEntry(:key, value: iniKey) in _amneziaKeys.entries) {
      final value = options[key];
      // The core picks the AmneziaWG 3 device by the presence of its keys.
      if (value == false || key == 'itime' && value == 0) continue;
      _write(ini, iniKey, value);
    }
  }

  final peers = proxy['peers'] ?? const [];
  if (peers is! List) throw const FormatException();
  for (final entry in peers.isEmpty ? [proxy] : peers) {
    if (entry is! ClashMap) throw const FormatException();
    final peer = _foldedKeys(entry);
    final endpoint =
        _endpoint(peer) ?? (peers.length == 1 ? _endpoint(proxy) : null);
    if (endpoint == null) return LinkFailed(MissingEndpoint(name ?? _unnamed));
    if (_text(peer['public-key']) == null) throw const FormatException();
    final routes = _joined(peer['allowed-ips']);
    if (peers.length > 1 && routes == null) throw const FormatException();
    ini.write('\n[Peer]\n');
    _write(ini, 'PublicKey', peer['public-key']);
    _write(ini, 'PresharedKey', peer['pre-shared-key']);
    _write(ini, 'AllowedIPs', routes ?? '0.0.0.0/0, ::/0');
    _write(ini, 'Endpoint', endpoint);
    final reserved = _joined(peer['reserved']) ?? _joined(proxy['reserved']);
    if (reserved != null && parseReservedBytes(reserved) == null) {
      return LinkFailed(MalformedLink(name ?? _unnamed, 'reserved'));
    }
    _write(ini, 'Reserved', reserved);
    final keepalive =
        peer['persistent-keepalive'] ?? proxy['persistent-keepalive'];
    if (keepalive != 0) _write(ini, 'PersistentKeepalive', keepalive);
  }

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

void _write(StringBuffer ini, String key, Object? value) {
  final text = _joined(value);
  if (text == null) return;
  // A line break would start a line of the provider's own.
  if (text.contains(RegExp(r'[\r\n]'))) throw const FormatException();
  ini.write('$key = $text\n');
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

String? _text(Object? value) => switch (value) {
  String() || num() || bool() => value.toString().trim().nullIfEmpty,
  _ => null,
};

int? _port(Object? value) {
  final port = value is int ? value : int.tryParse(_text(value) ?? '');
  return port != null && isValidPort(port) ? port : null;
}

bool _flag(Object? value) => switch (value) {
  bool() => value,
  num() => value != 0,
  _ => _text(value)?.toLowerCase() == 'true',
};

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
  'i1': 'I1',
  'i2': 'I2',
  'i3': 'I3',
  'i4': 'I4',
  'i5': 'I5',
  'j1': 'J1',
  'j2': 'J2',
  'j3': 'J3',
  'itime': 'Itime',
  'header-protection-key': 'HeaderProtectionKey',
  'content-padding-addition': 'ContentPaddingAddition',
  'rekey-after-time': 'RekeyAfterTime',
  'rekey-timeout': 'RekeyTimeout',
  'reject-after-time': 'RejectAfterTime',
  'keepalive-timeout': 'KeepaliveTimeout',
  'max-handshake-attempts': 'MaxHandshakeAttempts',
  'random-trailers': 'RandomTrailers',
  'disable-cookies': 'DisableCookies',
};

final _proxiesKey = RegExp(
  r'''^(?:proxies|"proxies"|'proxies')\s*:''',
  multiLine: true,
);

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
