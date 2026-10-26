// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:convert';

import 'flexible_base64.dart';

/// A `vmess://` link in either form the core reads (`internal/vmesslink`,
/// v0.2.0): v2rayN's base64 JSON and the URI form `vmess://uuid@host:port?…`.
/// [params] holds the transport and TLS settings under the URI form's keys
/// whichever form the link came in, as the core does, so the engine checks read
/// one shape.
class VmessLink {
  const VmessLink({
    required this.name,
    required this.host,
    required this.port,
    required this.id,
    required this.alterId,
    required this.cipher,
    required this.params,
  });

  final String name;
  final String host;

  /// Zero when the link's port is unreadable.
  final int port;
  final String id;
  final int alterId;

  /// The link's own value, `auto` when it names none.
  final String cipher;
  final Map<String, String> params;
}

/// Null where the core's reader would refuse the link outright: an unreadable
/// payload, a bad port or an alterId that is not a number.
VmessLink? readVmessLink(String link) {
  final trimmed = link.trim();
  if (trimmed.length < _scheme.length ||
      trimmed.substring(0, _scheme.length).toLowerCase() != _scheme) {
    return null;
  }

  final body = trimmed.substring(_scheme.length);
  final hash = body.indexOf('#');
  final payload = hash < 0 ? body : body.substring(0, hash);
  return payload.contains('@') ? _readUri(trimmed) : _readJson(payload.trim());
}

const _scheme = 'vmess://';

/// The core bounds the payload the same way: a real one is well under 2 KiB.
const _maxSharedJson = 64 * 1024;

VmessLink? _readUri(String link) {
  final uri = Uri.tryParse(link);
  if (uri == null || !uri.hasPort || uri.port <= 0 || uri.port > 65535) {
    return null;
  }

  final params = {...uri.queryParameters};
  final cipher = params['encryption']?.trim() ?? '';
  _normalise(params);

  return VmessLink(
    name: _decodeRemark(uri.fragment),
    host: uri.host,
    port: uri.port,
    id: uri.userInfo.split(':').first,
    alterId: 0,
    cipher: cipher.isEmpty ? 'auto' : cipher,
    params: params,
  );
}

VmessLink? _readJson(String payload) {
  if (payload.length > _maxSharedJson) return null;
  final decoded = decodeBase64Flexible(payload);
  if (decoded == null) return null;

  final Object? document;
  try {
    document = jsonDecode(decoded);
  } on FormatException {
    return null;
  }
  if (document is! Map<String, Object?>) return null;
  final Map<String, Object?> fields = document;

  // v2rayN writes numbers as strings or as numbers, depending on version.
  String field(String key) {
    final value = fields[key];
    return value is String || value is num ? value.toString().trim() : '';
  }

  final port = int.tryParse(field('port'));
  if (port == null || port <= 0 || port > 65535) return null;

  final aid = field('aid');
  final alterId = aid.isEmpty ? 0 : int.tryParse(aid);
  if (alterId == null || alterId < 0) return null;

  final network = _canonicalNetwork(field('net'));
  final params = <String, String>{};
  void set(String key, String value) {
    if (value.isNotEmpty) params[key] = value;
  }

  // `type`, `host` and `path` mean different things per network.
  switch (network) {
    case 'grpc':
      set('serviceName', field('path'));
      set('authority', field('host'));
      set('mode', field('type'));
    case 'kcp':
      set('seed', field('path'));
      set('headerType', field('type'));
    case 'xhttp':
      set('host', field('host'));
      set('path', field('path'));
      set('mode', field('type'));
    default:
      set('headerType', field('type'));
      set('host', field('host'));
      set('path', field('path'));
  }
  set('security', field('tls'));
  set('sni', field('sni'));
  set('alpn', field('alpn'));
  set('fp', field('fp'));
  set('allowInsecure', field('insecure'));
  set('pcs', field('pcs'));
  set('vcn', field('vcn'));
  params['type'] = network;
  _normalise(params);

  final cipher = field('scy');
  return VmessLink(
    name: field('ps'),
    host: field('add'),
    port: port,
    id: field('id'),
    alterId: alterId,
    cipher: cipher.isEmpty ? 'auto' : cipher,
    params: params,
  );
}

/// The URI form's remark is form-encoded by some panels, where a `+` is a
/// space; the JSON form's `ps` is plain text.
String _decodeRemark(String fragment) {
  if (fragment.trim().isEmpty) return '';
  try {
    return Uri.decodeComponent(fragment.replaceAll('+', ' ')).trim();
  } on ArgumentError {
    return fragment.trim();
  } on FormatException {
    return fragment.trim();
  }
}

void _normalise(Map<String, String> params) {
  params['type'] = _canonicalNetwork(params['type'] ?? '');
  for (final key in const ['headerType', 'security']) {
    final value = params[key];
    if (value != null && value.isNotEmpty) {
      params[key] = value.trim().toLowerCase();
    }
  }
}

/// Folds the aliases both forms use: raw is tcp, and http means HTTP/2.
String _canonicalNetwork(String network) => switch (network
    .trim()
    .toLowerCase()) {
  '' || 'raw' => 'tcp',
  'http' => 'h2',
  'mkcp' => 'kcp',
  'websocket' => 'ws',
  'splithttp' => 'xhttp',
  final other => other,
};
