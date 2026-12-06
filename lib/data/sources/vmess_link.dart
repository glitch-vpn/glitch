// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:convert';

import 'flexible_base64.dart';
import 'link_syntax.dart';

/// A `vmess://` link in either form the core reads (`internal/vmesslink`):
/// v2rayN's base64 JSON and the URI form `vmess://uuid@host:port?…`.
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
  final int port;
  final String id;
  final int alterId;

  /// The link's own value, `auto` when it names none.
  final String cipher;
  final Map<String, String> params;
}

/// Null where the core's reader would refuse the link outright: an unreadable
/// payload, a bad port, an alterId that is not a number, or a JSON field that
/// is neither a string nor a number.
VmessLink? readVmessLink(String link) {
  final trimmed = trimLikeGo(link);
  if (trimmed.length < _scheme.length ||
      trimmed.substring(0, _scheme.length).toLowerCase() != _scheme) {
    return null;
  }

  final body = trimmed.substring(_scheme.length);
  final hash = body.indexOf('#');
  final payload = hash < 0 ? body : body.substring(0, hash);
  return payload.contains('@')
      ? _readUri(trimmed)
      : _readJson(trimLikeGo(payload));
}

const _scheme = 'vmess://';

/// Whether [link] is v2rayN's base64 JSON form, told from the URI form by the
/// `@` of its authority, which only the URI form has. Only the part before a
/// fragment is looked at.
bool isVmessJsonLink(String link) {
  final trimmed = trimLikeGo(link);
  if (trimmed.length < _scheme.length ||
      trimmed.substring(0, _scheme.length).toLowerCase() != _scheme) {
    return false;
  }
  final hash = trimmed.indexOf('#');
  final body = trimmed.substring(
    _scheme.length,
    hash < 0 ? trimmed.length : hash,
  );
  return !body.contains('@');
}

/// The JSON-form [link] with its `fp` set to [fingerprint], or dropped when
/// that is null; the link itself when it does not read as one.
String vmessJsonLinkWithFingerprint(String link, String? fingerprint) {
  final trimmed = trimLikeGo(link);
  final hash = trimmed.indexOf('#');
  final payload = trimLikeGo(
    trimmed.substring(_scheme.length, hash < 0 ? trimmed.length : hash),
  );
  final fragment = hash < 0 ? '' : trimmed.substring(hash);

  final decoded = decodeBase64Flexible(payload);
  if (decoded == null) return link;
  final Object? document;
  try {
    document = jsonDecode(decoded);
  } on FormatException {
    return link;
  }
  if (document is! Map<String, Object?>) return link;

  final fields = {...document};
  if (fingerprint == null) {
    fields.remove('fp');
  } else {
    fields['fp'] = fingerprint;
  }
  return '$_scheme${base64Encode(utf8.encode(jsonEncode(fields)))}$fragment';
}

/// The core's `maxSharedJSON` (`internal/vmesslink/vmesslink.go`) bounds the
/// base64 payload.
const _maxPayloadLength = 64 * 1024;

VmessLink? _readUri(String link) {
  final uri = Uri.tryParse(link);
  if (uri == null || !hasWellFormedAuthority(link) || !uri.hasPort) return null;
  if (!isValidPort(uri.port)) return null;

  final params = firstQueryValues(rawLinkQuery(link));
  final cipher = trimLikeGo(params['encryption'] ?? '');
  _normalise(params);

  return VmessLink(
    name: _decodeRemark(uri.fragment),
    host: hostInCoreSpelling(uri.host),
    port: uri.port,
    id: uri.userInfo.split(':').first,
    alterId: 0,
    cipher: cipher.isEmpty ? 'auto' : cipher,
    params: params,
  );
}

VmessLink? _readJson(String payload) {
  if (payload.length > _maxPayloadLength) return null;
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

  // v2rayN writes numbers as strings or as numbers, depending on version; any
  // other JSON type in a field the reader takes is an error.
  var unreadable = false;
  String field(String key) {
    final value = fields[key];
    if (value == null) return '';
    if (value is String || value is num) return trimLikeGo(value.toString());
    unreadable = true;
    return '';
  }

  final id = field('id');
  final host = field('add');
  final name = field('ps');
  final cipher = field('scy');
  final network = _canonicalNetwork(field('net'));
  final portText = field('port');
  final alterIdText = field('aid');
  final params = <String, String>{};
  void putPresent(String key, String value) {
    if (value.isNotEmpty) params[key] = value;
  }

  // `type`, `host` and `path` mean different things per network.
  switch (network) {
    case 'grpc':
      putPresent('serviceName', field('path'));
      putPresent('authority', field('host'));
      putPresent('mode', field('type'));
    case 'kcp':
      putPresent('seed', field('path'));
      putPresent('headerType', field('type'));
    case 'xhttp':
      putPresent('host', field('host'));
      putPresent('path', field('path'));
      putPresent('mode', field('type'));
    default:
      putPresent('headerType', field('type'));
      putPresent('host', field('host'));
      putPresent('path', field('path'));
  }
  putPresent('security', field('tls'));
  putPresent('sni', field('sni'));
  putPresent('alpn', field('alpn'));
  putPresent('fp', field('fp'));
  putPresent('allowInsecure', field('insecure'));
  putPresent('pcs', field('pcs'));
  putPresent('vcn', field('vcn'));
  params['type'] = network;
  _normalise(params);

  final port = parseDecimal(portText);
  final alterId = alterIdText.isEmpty ? 0 : parseDecimal(alterIdText);
  if (unreadable ||
      port == null ||
      !isValidPort(port) ||
      alterId == null ||
      alterId < 0) {
    return null;
  }

  return VmessLink(
    name: name,
    host: host,
    port: port,
    id: id,
    alterId: alterId,
    cipher: cipher.isEmpty ? 'auto' : cipher,
    params: params,
  );
}

/// The core's `parseURI` (`internal/vmesslink/vmesslink.go`) reads every `+`
/// of the remark as a space, `%2B` included, unlike a name in the other links
/// (`_decodeFragment`); the JSON form's `ps` is plain text.
String _decodeRemark(String fragment) {
  try {
    return trimLikeGo(Uri.decodeComponent(fragment).replaceAll('+', ' '));
  } on ArgumentError {
    return trimLikeGo(fragment.replaceAll('+', ' '));
  } on FormatException {
    return trimLikeGo(fragment.replaceAll('+', ' '));
  }
}

void _normalise(Map<String, String> params) {
  params['type'] = _canonicalNetwork(params['type'] ?? '');
  for (final key in const ['headerType', 'security']) {
    final value = params[key];
    if (value != null && value.isNotEmpty) {
      params[key] = trimLikeGo(value).toLowerCase();
    }
  }
}

/// Folds the aliases both forms use: raw is tcp, and http means HTTP/2.
String _canonicalNetwork(String network) => switch (trimLikeGo(
  network,
).toLowerCase()) {
  '' || 'raw' => 'tcp',
  'http' => 'h2',
  'mkcp' => 'kcp',
  'websocket' => 'ws',
  'splithttp' => 'xhttp',
  final other => other,
};

/// Whether [link] is v2rayN's base64 JSON form rather than the URI form, the
/// test `readVmessLink` makes.
bool isVmessJsonForm(String link) {
  final body = trimLikeGo(link);
  final hash = body.indexOf('#');
  final payload = body.substring(_scheme.length, hash < 0 ? body.length : hash);
  return !payload.contains('@');
}

final _psField = RegExp(r'"ps"\s*:\s*("(?:[^"\\]|\\.)*"|[^,}\s]+)');

/// [link], a JSON-form link, with `ps` set to [name]. The JSON text is
/// rewritten in place, so every other byte of the payload survives, and
/// re-encoded in the alphabet and padding it arrived in; a fragment stays as
/// stored. Null where the payload does not decode.
String? relabelVmessJsonLink(String link, String name) {
  final hash = link.indexOf('#');
  final head = hash < 0 ? link : link.substring(0, hash);
  final fragment = hash < 0 ? '' : link.substring(hash);
  final payload = head.substring(_scheme.length);

  final json = decodeBase64Flexible(payload);
  if (json == null) return null;

  final quoted = jsonEncode(name);
  final String rewritten;
  if (_psField.hasMatch(json)) {
    rewritten = json.replaceFirstMapped(_psField, (_) => '"ps":$quoted');
  } else {
    final close = json.lastIndexOf('}');
    if (close < 0) return null;
    final body = json.substring(0, close).trimRight();
    final separator = body.endsWith('{') ? '' : ',';
    rewritten = '$body$separator"ps":$quoted${json.substring(close)}';
  }

  final bytes = utf8.encode(rewritten);
  final urlSafe = payload.contains('-') || payload.contains('_');
  final encoded = urlSafe ? base64Url.encode(bytes) : base64.encode(bytes);
  // A payload whose length is a multiple of four may be padded or need none.
  final unpadded = payload.trim().length % 4 != 0;
  return '${head.substring(0, _scheme.length)}'
      '${unpadded ? encoded.replaceAll('=', '') : encoded}$fragment';
}
