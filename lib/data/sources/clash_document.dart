// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:convert';

import '../../core/utils/untrusted_input.dart';
import 'clash_yaml.dart';
import 'entry_reader.dart';
import 'link_parser.dart';
import 'link_syntax.dart';
import 'mihomo_document.dart';
import 'parse_failure.dart';
import 'parsed_server.dart';
import 'share_link_server.dart' show parseReservedBytes;

export 'clash_yaml.dart' show clashMaxNesting;

const clashMaxIndentation = 1000;

final _overIndentedLine = RegExp(
  '^ {${clashMaxIndentation + 1}}',
  multiLine: true,
);

/// Whether [text] has the list a Clash configuration holds its servers in.
bool namesClashProxies(String text) => _proxiesKey.hasMatch(text);

BlobParseResult? parseClashProxies(String text) {
  if (!namesClashProxies(text) || _overIndentedLine.hasMatch(text)) {
    return null;
  }
  final root = readClashYaml(text);
  if (root is! ClashMap || !root.containsKey('proxies')) return null;
  final listed = root['proxies'];
  final reader = EntryReader();
  final proxies = _list(listed) ?? const [];
  if (listed != null && listed is! List) {
    reader.failures.add(const MalformedLink(_unnamed, 'not a list of proxies'));
  }
  // A null target is a group or an ambiguous name.
  final targets = <String, ClashMap?>{};
  for (final list in [proxies, _list(root['proxy-groups']) ?? const []]) {
    for (final proxy in list.whereType<ClashMap>()) {
      final name = _nameOf(proxy);
      if (name.isNotEmpty) {
        targets[name] =
            list == proxies && !targets.containsKey(name) ? proxy : null;
      }
    }
  }

  final hops = _Hops(targets);
  for (final proxy in proxies) {
    if (proxy is! ClashMap) {
      reader.failures.add(const MalformedLink(_unnamed, 'not a proxy mapping'));
      continue;
    }
    if (_isBuiltIn(proxy)) continue;
    final label = cleanMihomoName(_nameOf(proxy));
    reader.read(() {
      mihomoName(_field(proxy, 'name'));
      checkMihomoEntry(proxy);
      return [
        switch (_clashProxy(proxy, label, hops)) {
          LinkParsed(:final server) => LinkParsed(
            server.savedAs(_formerLink(proxy)),
          ),
          final refused => refused,
        },
      ];
    }, UnsupportedServer(displayedText(label).nullIfEmpty ?? _unnamed));
  }
  // A key written twice may have held the servers.
  if (reader.servers.isEmpty &&
      (root.containsKey(unreadableKey) ||
          root.keys.where((key) => mihomoKey(key) == 'proxies').length > 1)) {
    reader.failures.add(const MalformedLink(_unnamed, 'a key written twice'));
  }
  return reader.result;
}

/// Whether [proxy] is one of mihomo's own outbounds and can be nothing else: an
/// entry that says its type twice, or names a server, is a broken server.
bool _isBuiltIn(ClashMap proxy) =>
    const {'direct', 'reject', 'dns'}.contains(_type(proxy)) &&
    !proxy.containsKey(unreadableKey) &&
    proxy.keys.where((key) => mihomoKey(key) == 'type').length == 1 &&
    _field(proxy, 'server') == null &&
    _field(proxy, 'peers') == null;

/// The name others dial [proxy] by, empty when it has none that can be one.
String _nameOf(ClashMap proxy) {
  try {
    return mihomoName(_field(proxy, 'name'));
  } on FormatException {
    return '';
  }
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
  final proxy = _optionsRead(source);
  if (type == 'wireguard') return _wireguard(proxy, name);
  if (_uncheckedHttp(type, proxy)) {
    return LinkFailed(MalformedLink(name ?? _unnamed, 'skips verification'));
  }
  final protocol = _protocols[type];
  if (protocol == null) {
    return LinkFailed(UnsupportedScheme(name ?? _unnamed, schemeOrEmpty(type)));
  }
  if (_fitsLink(type, proxy)) return _asLink(type, proxy, name);
  if (type == 'http') {
    if (_httpOutbound(proxy) case final outbound?) {
      return parseLink(outboundLink([outbound], label, mihomo: false));
    }
  }
  final link = documentLink(hops.chainFrom(source), label, mihomo: true);
  return LinkParsed(mihomoServer([source], label, link));
}

LinkParseResult _asLink(
  String type,
  ClashMap proxy,
  String? name, {
  bool former = false,
}) => switch (type) {
  'vless' => _vless(proxy, name, former: former),
  'trojan' => _trojan(proxy, name, former: former),
  'vmess' => _vmess(proxy, name, former: former),
  'tuic' => _tuic(proxy, name),
  'anytls' => _anytls(proxy, name),
  'ss' => _shadowsocks(proxy, name),
  'hysteria2' => _hysteria2(proxy, name),
  'socks5' || 'http' => _proxyServer(proxy, name, type),
  _ => LinkFailed(UnsupportedServer(name ?? _unnamed)),
};

/// The link a store of schema 52 or older holds for [source]: the one written of
/// what those versions read, whatever else stands in the entry. It is compared
/// with saved links (`pairRefreshedServers`) and never stored or run.
String? _formerLink(ClashMap source) {
  final type = _type(source);
  if (type == 'vmess' && source['reality-opts'] is ClashMap ||
      type == 'socks5' && source['tls'] == true) {
    return null;
  }
  final proxy = {
    ..._readBefore(source, _keysBefore),
    for (final MapEntry(key: options, value: keys) in _optionsBefore.entries)
      if (source[options] case final ClashMap held)
        options: _readBefore(held, keys),
    if (_list(source['peers']) case [final ClashMap first, ...])
      'peers': [_readBefore(first, _keysBefore)],
    if (const {'tuic', 'http'}.contains(type))
      'fingerprint': source['fingerprint'],
  };
  if (_text(proxy['uuid']) != null && _text(proxy['password']) != null) {
    proxy.remove('token');
  }
  final name = _text(proxy['name']);
  final result =
      type == 'wireguard'
          ? _wireguard(proxy, name)
          : _asLink(type, proxy, name, former: true);
  return result is LinkParsed ? result.server.rawLink : null;
}

/// Those versions knew an option by its exact spelling, took a number for no
/// switch and wrote a fraction as text.
ClashMap _readBefore(ClashMap options, Iterable<String> keys) => {
  for (final key in keys)
    if (options[key] case final value?
        when value is! num || !_switchesBefore.contains(key))
      key.toLowerCase(): value is ClashDecimal ? value.number : value,
};

const _switchesBefore = {
  'tls',
  'skip-cert-verify',
  'disable-sni',
  'v2ray-http-upgrade',
};
const _keysBefore = {
  ..._switchesBefore,
  ...{'name', 'server', 'port', 'uuid', 'password', 'username', 'token'},
  ...{'auth', 'alterId', 'cipher', 'flow', 'network', 'servername', 'sni'},
  ...{'alpn', 'client-fingerprint', 'obfs', 'obfs-password', 'reserved'},
  ...{'congestion-controller', 'udp-relay-mode', 'ip', 'ipv6', 'dns', 'mtu'},
  ...{'private-key', 'public-key', 'pre-shared-key', 'allowed-ips'},
};
final _optionsBefore = {
  'ws-opts': ['path', 'headers', 'v2ray-http-upgrade'],
  'h2-opts': ['path', 'host'],
  'http-opts': ['path', 'headers'],
  'grpc-opts': ['grpc-service-name'],
  'reality-opts': ['public-key', 'short-id'],
  'amnezia-wg-option': _amneziaKeys.keys.take(11),
};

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

/// The core runs an HTTP proxy on Xray alone, so what its link has no word for
/// is said in Xray's terms.
ClashMap? _httpOutbound(ClashMap proxy) {
  const own = {'headers', 'name-cert-verify'};
  final headers = proxy['headers'] ?? const <String, Object?>{};
  final port = _port(proxy['port']);
  if (headers is! ClashMap ||
      headers.values.any((value) => value is! String) ||
      port == null ||
      !_fitsLink(
        'http',
        {...proxy}..removeWhere((key, _) => own.contains(key)),
      )) {
    return null;
  }
  return {
    'protocol': 'http',
    'settings': {
      'address': _text(proxy['server']),
      'port': port,
      if (_text(proxy['username']) case final user?) 'user': user,
      if (_text(proxy['password']) case final password?) 'pass': password,
      if (headers.isNotEmpty) 'headers': headers,
    },
    if (_flag(proxy['tls']))
      'streamSettings': {
        'security': 'tls',
        'tlsSettings': {
          if ((_text(proxy['sni']) ?? _text(proxy['servername']))
              case final name?)
            'serverName': name,
          if (_text(proxy['fingerprint']) case final pin?)
            'pinnedPeerCertSha256': pin,
          if (_text(proxy['name-cert-verify']) case final name?)
            'verifyPeerCertByName': name,
        },
      },
  };
}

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

/// The options of each transport, which mihomo reads for that one alone.
const _transportOptions = {
  'ws': 'ws-opts',
  'http': 'http-opts',
  'h2': 'h2-opts',
  'grpc': 'grpc-opts',
  'xhttp': 'xhttp-opts',
  'mkcp': 'mkcp-opts',
  'kcp': 'mkcp-opts',
};

/// [source] under mihomo's names, without what mihomo leaves unread: the
/// options of a transport the entry does not name, and a REALITY without a key,
/// which it takes for none.
ClashMap _optionsRead(ClashMap source) {
  final proxy = _foldedKeys(source);
  final network = _text(proxy['network'])?.toLowerCase() ?? 'tcp';
  return {
    for (final MapEntry(:key, :value) in proxy.entries)
      if (!(_transportOptions.containsValue(key) &&
              key != _transportOptions[network]) &&
          !(key == 'reality-opts' &&
              value is ClashMap &&
              value.values.every(_isUnset)))
        key: value,
  };
}

bool _uncheckedHttp(String type, ClashMap proxy) =>
    type == 'http' && _flag(proxy['tls']) && _flag(proxy['skip-cert-verify']);

int? _documentPort(ClashMap proxy) {
  final port = proxy['port'];
  if (port == null) {
    final ports = _text(proxy['ports'] ?? proxy['port-range']);
    return ports == null ? null : firstPortInList(ports.split('/').first);
  }
  final number = port is String ? clashNumber(port.trim()) : port;
  return _port(number is ClashDecimal ? number.number.toInt() : number);
}

/// Words every link over TLS has, whatever its protocol.
const _certificateKeys = {'fingerprint', 'name-cert-verify', 'ech-opts'};
const _tlsKeys = {
  ..._certificateKeys,
  'sni',
  'alpn',
  'skip-cert-verify',
  'client-fingerprint',
};
const _streamKeys = {
  ..._tlsKeys,
  'servername',
  'network',
  'ws-opts',
  'h2-opts',
  'grpc-opts',
};
const _hysteria2Words = {
  'hop-interval',
  'up',
  'down',
  'obfs-min-packet-size',
  'obfs-max-packet-size',
  'bbr-profile',
};
const _linkKeys = {
  'vless': {..._streamKeys, 'uuid', 'tls', 'flow', 'encryption', 'http-opts'},
  'vmess': {
    ..._streamKeys,
    'uuid',
    'tls',
    'alterid',
    'cipher',
    'http-opts',
    'mkcp-opts',
  },
  'trojan': {..._streamKeys, 'password'},
  'ss': {'cipher', 'password', 'udp-over-tcp', 'udp-over-tcp-version'},
  'anytls': {..._tlsKeys, 'password'},
  'tuic': {
    ..._certificateKeys,
    'uuid',
    'token',
    'password',
    'sni',
    'alpn',
    'congestion-controller',
    'udp-relay-mode',
    'disable-sni',
    'skip-cert-verify',
  },
  'hysteria2': {
    ..._certificateKeys,
    ..._hysteria2Words,
    'ports',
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

/// Options that make no document whatever they say: the app has its own way, or
/// mihomo has none of the name for the type.
const _silentKeys = {'type', 'name', 'udp', 'serverdescription'};

/// Options of this device alone: the server answers the same without them. A
/// link leaves them out, since a document would cost the server an engine.
const _deviceKeys = {
  // How the socket is opened, and through which interface.
  ...{'tfo', 'fast-open', 'mptcp', 'interface-name', 'routing-mark'},
  // Which family of the server's addresses is tried first.
  'ip-version',
  // When an idle session is probed or closed, and how long an answer is awaited.
  ...{'heartbeat-interval', 'idle-session-check-interval', 'ping-interval'},
  ...{'idle-session-timeout', 'request-timeout', 'handshake-timeout'},
  // How many connections and streams the client spreads its flows over.
  ...{'min-idle-session', 'max-open-streams', 'max-connections'},
  ...{'min-streams', 'max-streams'},
  // How much the client sends at once and buffers of what it receives.
  ...{'cwnd', 'recv-window', 'recv-window-conn'},
  ...{'initial-stream-receive-window', 'max-stream-receive-window'},
  ...{'initial-connection-receive-window', 'max-connection-receive-window'},
  // How large a packet the client sends.
  ...{'udp-mtu', 'max-udp-relay-packet-size', 'max-datagram-frame-size'},
  'disable-mtu-discovery',
};
const _silentKeysOfType = {
  'vless': {
    ...{'alterid', 'cipher', 'xudp', 'sni'},
    ...{'tcp-opts', 'raw-opts', 'ws-headers'},
  },
  'vmess': {'sni', 'tcp-opts', 'raw-opts'},
  'trojan': {'tls', 'tcp-opts', 'raw-opts'},
  'ss': {'network', 'tls', 'servername', 'client-fingerprint'},
  'hysteria2': {'client-fingerprint'},
  // How fast this device sends, and the version of what another key turns on.
  'tuic': {'bbr-profile', 'udp-over-stream-version'},
  // The core runs an HTTP proxy on Xray, which has none of these for it.
  'http': {'client-fingerprint', 'smux'},
};
const _tlsOnlyKeys = {..._tlsKeys, 'servername'};

/// Whether the link of [type] has a REALITY that the engines run on the
/// transport of [proxy].
bool _saysReality(String type, ClashMap proxy) => switch (type) {
  'vless' => proxy['tls'] != false && proxy['tls'] != 'false',
  'vmess' || 'trojan' =>
    (type == 'trojan' || _flag(proxy['tls'])) &&
        const {
          'tcp',
          'raw',
          'grpc',
        }.contains(_text(proxy['network'])?.toLowerCase() ?? 'tcp'),
  _ => false,
};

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
      return _saysReality(type, proxy) &&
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
        _deviceKeys.contains(key) ||
        (_silentKeysOfType[type]?.contains(key) ?? false) ||
        isProxyServer && !_flag(proxy['tls']) && _tlsOnlyKeys.contains(key)) {
      return true;
    }
    return switch (key) {
      'packet-encoding' => value == 'xudp',
      'smux' || 'ss-opts' => value is ClashMap && !_flag(value['enabled']),
      'server' || 'port' => _plain(value),
      'ech-opts' when value is ClashMap && !_flag(value['enable']) => true,
      _ when !keys.contains(key) => false,
      'ech-opts' => _options(value, {
        'enable': _boolean,
        'config': (config) => config is String && _base64.hasMatch(config),
      }),
      'fingerprint' ||
      'name-cert-verify' => _plain(value) && !'$value'.contains(','),
      'udp-over-tcp' => _boolean(value),
      'udp-over-tcp-version' => value == 1 || !_flag(proxy['udp-over-tcp']),
      'ports' => _portList.hasMatch(_hoppingPorts(proxy) ?? ''),
      'hop-interval' => _seconds.hasMatch('$value'),
      'up' || 'down' => value is int || value is String && value.length < 32,
      'bbr-profile' => const {
        'standard',
        'aggressive',
        'conservative',
      }.contains(value),
      'tls' => _boolean(value) && (type != 'socks5' || !_flag(value)),
      'disable-sni' || 'skip-cert-verify' => _boolean(value),
      'alpn' => _joinedText(value),
      'ws-opts' when value is ClashMap => _options(value, {
        'path': _plain,
        'headers': (headers) => _options(headers, {'Host': _plain}),
        // Both engines send the early data of a link in this header.
        'max-early-data':
            (size) =>
                size is int &&
                (_flag(value['v2ray-http-upgrade']) ||
                    value['early-data-header-name'] == _earlyDataHeader),
        'early-data-header-name': _anything,
        'v2ray-http-upgrade': _boolean,
        'v2ray-http-upgrade-fast-open': _boolean,
      }),
      'h2-opts' => _options(value, {'path': _plain, 'host': _joinedText}),
      'grpc-opts' => _options(value, {'grpc-service-name': _plain}),
      'http-opts' => _options(value, {
        'method': (method) => method == 'GET',
        // One of several is drawn for each request, and a link has one.
        'path':
            (path) => _joinedText(path) && !(_joined(path) ?? '').contains(','),
        'headers': (headers) => _options(headers, {'Host': _joinedText}),
        // Panels put it here, where mihomo does not look for it.
        'host': _anything,
      }),
      // The rest only paces this device.
      'mkcp-opts' =>
        value is ClashMap &&
            _plain(value['seed'] ?? '') &&
            _plain(value['header'] ?? ''),
      _ => _plain(value),
    };
  });
}

final _base64 = RegExp(r'^[A-Za-z0-9+/]+={0,2}$');
final _portList = RegExp(r'^\d{1,5}(-\d{1,5})?(,\d{1,5}(-\d{1,5})?){0,27}$');
final _seconds = RegExp(r'^\d{1,9}(-\d{1,9})?$');

/// A rate as mihomo reads one. Any other text is no limit to it.
final _rate = RegExp(r'^0*[1-9]\d{0,8}(\s*[kmgtKMGT]?[Bb]ps)?$');

/// mihomo takes a slash between port ranges as well.
String? _hoppingPorts(ClashMap proxy) =>
    _text(proxy['ports'])?.replaceAll('/', ',');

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
          isUnset(entry.value) ||
          _deviceKeys.contains(entry.key) ||
          (keys[entry.key]?.call(entry.value) ?? false),
    );

/// The headers mihomo puts on an mKCP packet. It takes any other name for none.
const _kcpHeaders = {
  'srtp',
  'utp',
  'wechat',
  'wechat-video',
  'dtls',
  'wireguard',
};

LinkParseResult _vless(ClashMap proxy, String? name, {bool former = false}) {
  final endpoint = _endpoint(proxy);
  if (endpoint == null) return LinkFailed(MissingEndpoint(name ?? _unnamed));

  final uuid = _text(proxy['uuid']);
  if (uuid == null) {
    return LinkFailed(MalformedLink(name ?? _unnamed, 'no uuid'));
  }

  final query = <String, String>{
    'encryption': _text(proxy['encryption']) ?? 'none',
  };
  final reality = _realityWords(proxy);
  // Those versions took a REALITY without a key for one.
  if (former && proxy['reality-opts'] != null) query['security'] = 'reality';
  query.addAll(reality);
  if (_flag(proxy['tls'])) query.putIfAbsent('security', () => 'tls');
  query.addAll(_transport(proxy, former: former));
  query.addAllPresent({'flow': _text(proxy['flow'])});

  return parseLink('vless://$uuid@$endpoint${_query(query)}${_tag(name)}');
}

LinkParseResult _trojan(ClashMap proxy, String? name, {bool former = false}) {
  final endpoint = _endpoint(proxy);
  if (endpoint == null) return LinkFailed(MissingEndpoint(name ?? _unnamed));

  final password = _text(proxy['password']);
  if (password == null) {
    return LinkFailed(MalformedLink(name ?? _unnamed, 'no password'));
  }

  return parseLink(
    'trojan://${Uri.encodeComponent(password)}@$endpoint'
    '${_query({if (!former) ..._realityWords(proxy), ..._transport(proxy, former: former)})}${_tag(name)}',
  );
}

Map<String, String> _realityWords(ClashMap proxy) {
  final words = <String, String>{};
  final reality = _mapping(proxy['reality-opts']);
  if (_text(reality?['public-key']) case final key?) {
    words['security'] = 'reality';
    words.addAllPresent({'pbk': key, 'sid': _text(reality!['short-id'])});
  }
  return words;
}

/// The checks of the server's certificate, and the name kept out of sight.
Map<String, String> _certificateWords(ClashMap proxy, {String pin = 'pcs'}) {
  final ech = _mapping(proxy['ech-opts']);
  return <String, String>{}..addAllPresent({
    pin: _text(proxy['fingerprint']),
    'vcn': _text(proxy['name-cert-verify']),
    if (_flag(ech?['enable'])) 'ech': _text(ech?['config']) ?? '1',
  });
}

const _earlyDataHeader = 'Sec-WebSocket-Protocol';

/// The path of `ws-opts` with the early data as Xray writes it, `?ed=`.
String? _webSocketPath(ClashMap? ws) {
  final path = _text(ws?['path']);
  final size = switch (ws?['max-early-data']) {
    final int size when size > 0 => size,
    _
        when _flag(ws?['v2ray-http-upgrade']) &&
            _flag(ws?['v2ray-http-upgrade-fast-open']) =>
      // HTTPUpgrade has no size: any stands for the switch.
      2560,
    _ => null,
  };
  if (size == null || (path?.contains(_earlyDataInPath) ?? false)) return path;
  return '${path ?? '/'}${path?.contains('?') ?? false ? '&' : '?'}ed=$size';
}

final _earlyDataInPath = RegExp('[?&]ed=');

/// Written as v2rayN's base64 JSON, the one form that carries an alterId, which
/// only mihomo runs. mKCP is always said here: the core runs it on Xray alone,
/// which reads no document of mihomo's.
LinkParseResult _vmess(ClashMap proxy, String? name, {bool former = false}) {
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
    'sni': _serverName(proxy),
    'alpn': _joined(proxy['alpn']),
    'fp': _text(proxy['client-fingerprint']),
    'insecure': _flag(proxy['skip-cert-verify']) ? '1' : null,
    ..._certificateWords(proxy),
  };
  final reality = _realityWords(proxy);
  if (reality.isNotEmpty) {
    fields['tls'] = 'reality';
    fields.addAll(reality..remove('security'));
  }
  switch (network) {
    case 'ws':
      if (_flag(ws?['v2ray-http-upgrade'])) fields['net'] = 'httpupgrade';
      fields['path'] = _webSocketPath(ws);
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
    case 'mkcp' || 'kcp' when !former:
      final kcp = _mapping(proxy['mkcp-opts']);
      final seed = _text(kcp?['seed']);
      final header = _text(kcp?['header'])?.toLowerCase();
      final hasHeader = _kcpHeaders.contains(header);
      fields.addAll({
        'net': 'kcp',
        'path': seed,
        'type': hasHeader ? header : 'none',
        // Beside neither a seed nor a header the core reads the sizes as those
        // of a server that does not seal its packets.
        if (seed != null || hasHeader) ...{
          'mtu': _text(kcp?['mtu']),
          'tti': _text(kcp?['tti']),
        },
      });
  }
  if (!former) {
    fields.addAll(
      _impliedNames(proxy, network, host: fields['host'] as String?),
    );
  }

  return parseLink(
    'vmess://${base64.encode(utf8.encode(jsonEncode(fields)))}${_tag(name)}',
  );
}

LinkParseResult _anytls(ClashMap proxy, String? name) {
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
  query.addAll(_certificateWords(proxy));

  return parseLink(
    'anytls://${Uri.encodeComponent(password)}@$endpoint'
    '${_query(query)}${_tag(name)}',
  );
}

/// A v5 proxy has a uuid and a password, a v4 one a token, which mihomo goes by
/// wherever it is set.
LinkParseResult _tuic(ClashMap proxy, String? name) {
  final endpoint = _endpoint(proxy);
  if (endpoint == null) return LinkFailed(MissingEndpoint(name ?? _unnamed));

  final uuid = _text(proxy['uuid']);
  final password = _text(proxy['password']);
  final token = _text(proxy['token']);
  final userInfo =
      token != null
          ? Uri.encodeComponent(token)
          : uuid != null && password != null
          ? '${Uri.encodeComponent(uuid)}:${Uri.encodeComponent(password)}'
          : null;
  if (userInfo == null) {
    return LinkFailed(MalformedLink(name ?? _unnamed, 'no uuid or token'));
  }

  final query = <String, String>{};
  query.addAllPresent({
    'sni': _text(proxy['sni']),
    'alpn': _joined(proxy['alpn']),
    'congestion_control': _text(proxy['congestion-controller']),
    'udp_relay_mode': _text(proxy['udp-relay-mode']),
    ..._certificateWords(proxy),
  });
  if (_flag(proxy['disable-sni'])) query['disable_sni'] = '1';
  if (_flag(proxy['skip-cert-verify'])) query['allow_insecure'] = '1';

  return parseLink('tuic://$userInfo@$endpoint${_query(query)}${_tag(name)}');
}

/// The base64 userinfo form rather than the plain one: it is what every panel
/// emits and what the core's own reader is written against.
LinkParseResult _shadowsocks(ClashMap proxy, String? name) {
  final endpoint = _endpoint(proxy);
  if (endpoint == null) return LinkFailed(MissingEndpoint(name ?? _unnamed));

  final cipher = _text(proxy['cipher']);
  final password = _text(proxy['password']);
  if (cipher == null || password == null) {
    return LinkFailed(MalformedLink(name ?? _unnamed, 'no cipher or password'));
  }

  final userInfo = _base64Url('$cipher:$password');
  final query = {if (_flag(proxy['udp-over-tcp'])) 'uot': '1'};
  return parseLink('ss://$userInfo@$endpoint${_query(query)}${_tag(name)}');
}

LinkParseResult _hysteria2(ClashMap proxy, String? name) {
  final endpoint = _endpoint({...proxy, 'port': _documentPort(proxy)});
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
  query.addAll(_certificateWords(proxy, pin: 'pinSHA256'));
  query.addAllPresent({
    'mport': _hoppingPorts(proxy),
    for (final word in _hysteria2Words)
      if (!_isUnset(proxy[word]) &&
          (word != 'up' && word != 'down' || _rate.hasMatch('${proxy[word]}')))
        word: _text(proxy[word]),
  });

  return parseLink(
    'hysteria2://${Uri.encodeComponent(password)}@$endpoint'
    '${_query(query)}${_tag(name)}',
  );
}

/// A `socks5` or `http` proxy as the link the core reads. `tls` makes an http
/// proxy an `https://` one, pinned by `fingerprint`; the core's SOCKS has no TLS.
LinkParseResult _proxyServer(ClashMap proxy, String? name, String type) {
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
Map<String, String> _transport(ClashMap proxy, {required bool former}) {
  final network = _text(proxy['network'])?.toLowerCase() ?? 'tcp';
  if (former) return _transportBefore(proxy, network);
  final options = _mapping(proxy[_transportOptions[network]]);
  final headers = _mapping(options?['headers']);
  final hasHttpHeader = network == 'http';

  final query = <String, String>{
    'type':
        network == 'ws' && _flag(options?['v2ray-http-upgrade'])
            ? 'httpupgrade'
            : hasHttpHeader
            ? 'tcp'
            : network,
    if (hasHttpHeader) 'headerType': 'http',
  };
  query.addAllPresent({
    'sni': _serverName(proxy),
    'fp': _text(proxy['client-fingerprint']),
    'alpn': _joined(proxy['alpn']),
    ...switch (network) {
      'ws' => {
        'path': _webSocketPath(options),
        'host': _text(headers?['Host']),
      },
      'h2' => {
        'path': _text(options?['path']),
        'host': _joined(options?['host']),
      },
      'http' => {
        'path': _joined(options?['path']),
        'host': _joined(headers?['Host']),
      },
      'grpc' => {'serviceName': _text(options?['grpc-service-name'])},
      _ => const <String, String?>{},
    },
  });
  if (_flag(proxy['skip-cert-verify'])) query['allowInsecure'] = '1';
  query.addAll(_impliedNames(proxy, network, host: query['host']));

  return query..addAll(_certificateWords(proxy));
}

/// Those versions wrote the options of every transport, used or not.
Map<String, String> _transportBefore(ClashMap proxy, String network) {
  final ws = _mapping(proxy['ws-opts']);
  final h2 = _mapping(proxy['h2-opts']);
  return {'type': network}..addAllPresent({
    'sni': _serverName(proxy),
    'fp': _text(proxy['client-fingerprint']),
    'alpn': _joined(proxy['alpn']),
    'path': _text(ws?['path']) ?? _text(h2?['path']),
    'host': _text(_mapping(ws?['headers'])?['Host']) ?? _joined(h2?['host']),
    'serviceName': _text(_mapping(proxy['grpc-opts'])?['grpc-service-name']),
    'allowInsecure': _flag(proxy['skip-cert-verify']) ? '1' : null,
  });
}

String? _serverName(ClashMap proxy) =>
    _text(proxy['servername']) ?? _text(proxy['sni']);

/// The name mihomo fills in where [proxy] leaves out its TLS name or the
/// transport's [host], when the core's reader of a link would take another.
Map<String, String> _impliedNames(
  ClashMap proxy,
  String network, {
  required String? host,
}) {
  final isTrojan = _type(proxy) == 'trojan';
  if (!isTrojan && !_flag(proxy['tls'])) return const {};
  final name = _serverName(proxy);
  if (name == null) {
    return host == null || network == 'ws' && !isTrojan
        ? const {}
        : {'sni': _text(proxy['server'])!};
  }
  return host == null && network == (isTrojan ? 'ws' : 'xhttp')
      ? {'host': name}
      : const {};
}

/// An IPv6 literal has to be bracketed before it meets [Uri], and the same
/// form is what a WireGuard `Endpoint` takes.
String? _endpoint(ClashMap source) {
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
  final port = value is String ? clashNumber(value.trim()) : value;
  return port is int && isValidPort(port) ? port : null;
}

bool _flag(Object? value) => switch (value) {
  bool() => value,
  num() => value != 0,
  _ => _text(value)?.toLowerCase() == 'true',
};

ClashMap? _mapping(Object? value) => value is ClashMap ? value : null;

List<Object?>? _list(Object? value) => value is List ? value : null;

String? _joined(Object? value) {
  final list = _list(value);
  return list == null
      ? _text(value)
      : list.map(_text).whereType<String>().join(',').nullIfEmpty;
}

const _unnamed = '<unnamed proxy>';

/// The first eleven are those of schema 52 ([_formerLink]).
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
