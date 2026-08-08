// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:convert';

import 'package:yaml/yaml.dart';

import 'flexible_base64.dart';
import 'link_parser.dart';
import 'parse_failure.dart';
import 'parsed_server.dart';
import 'subscription_metadata.dart';

typedef SubscriptionBody =
    ({
      List<ParsedServer> servers,
      List<ParseFailure> failures,
      SubscriptionMetadata metadata,
    });

/// Reads a subscription response body in whichever of the four documented
/// shapes it arrived in. Metadata comes back even when nothing parsed, so a
/// body that carries only `#` lines still names and dates the subscription.
SubscriptionBody parseSubscriptionBody(String raw) {
  final body = _decodedWholeBody(raw) ?? raw;

  if (body.contains('[Interface]')) {
    final blob = parseConfigBlob(body);
    return (
      servers: blob.servers,
      failures: blob.failures,
      metadata: SubscriptionMetadata.empty,
    );
  }

  final proxies = _clashProxies(body);
  return proxies == null ? _readLines(body) : _readClash(proxies);
}

/// A base64 body is the whole body, so it is decoded before anything else
/// reads it; a body that is not base64 falls through untouched. Line breaks go
/// first because panels wrap the payload and `base64.decode` refuses them.
///
/// Decoding is only accepted when it produced something that could be a body:
/// short plain text is valid base64 surprisingly often.
String? _decodedWholeBody(String raw) {
  final packed = raw.replaceAll(_whitespace, '');
  if (packed.isEmpty) return null;

  final decoded = decodeBase64Flexible(packed);
  if (decoded == null) return null;

  return decoded.contains('://') || decoded.contains('[Interface]')
      ? decoded
      : null;
}

SubscriptionBody _readLines(String body) {
  final servers = <ParsedServer>[];
  final failures = <ParseFailure>[];
  final hashLines = <String>[];

  for (final raw in body.split('\n')) {
    final line = raw.trim();
    if (line.isEmpty) continue;

    if (line.startsWith('#')) {
      hashLines.add(line);
      continue;
    }

    switch (parseLink(line)) {
      case LinkParsed(:final server):
        servers.add(server);
      case LinkFailed(:final failure):
        failures.add(failure);
    }
  }

  return (
    servers: servers,
    failures: failures,
    metadata: parseMetadataLines(hashLines),
  );
}

/// A Clash document is recognised by a top-level `proxies` key. `rules` and
/// `proxy-groups` are not translated — routing arrives as a routing profile.
List<Object?>? _clashProxies(String body) {
  if (!_proxiesKey.hasMatch(body)) return null;

  final Object? document;
  try {
    document = loadYaml(body);
  } on YamlException {
    return null;
  }

  if (document is! YamlMap || !document.containsKey('proxies')) return null;

  final proxies = document['proxies'];
  return proxies is YamlList ? proxies.toList() : const [];
}

SubscriptionBody _readClash(List<Object?> proxies) {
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

  return (
    servers: servers,
    failures: failures,
    metadata: SubscriptionMetadata.empty,
  );
}

/// A proxy the app cannot carry is reported under its own name rather than
/// dropped, which is the same contract a bad line in a plain body gets. The
/// name is what the server list would have shown and carries no credentials.
LinkParseResult _clashProxy(Object? proxy) {
  if (proxy is! Map<Object?, Object?>) {
    return const LinkFailed(MalformedLink(_unnamed, 'not a proxy mapping'));
  }

  final name = _text(proxy['name']);
  final type = _text(proxy['type'])?.toLowerCase() ?? '';

  return switch (type) {
    'vless' => _vless(proxy, name),
    'trojan' => _trojan(proxy, name),
    'ss' => _shadowsocks(proxy, name),
    'hysteria2' || 'hy2' => _hysteria2(proxy, name),
    'wireguard' => _wireguard(proxy, name),
    _ => LinkFailed(UnsupportedScheme(name ?? _unnamed, type)),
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

  return parseLink('awg://${_base64Url(ini.toString())}${_tag(name)}');
}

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

  return host.contains(':') ? '[$host]:$port' : '$host:$port';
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

String? _text(Object? value) {
  if (value == null) return null;
  final text = value.toString().trim();
  return text.isEmpty ? null : text;
}

int? _port(Object? value) {
  final port = value is int ? value : int.tryParse(_text(value) ?? '');
  return port != null && port > 0 && port <= 65535 ? port : null;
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

final _whitespace = RegExp(r'\s');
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
