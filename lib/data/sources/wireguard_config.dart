// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.
import 'link_syntax.dart';

class WireguardConfig {
  const WireguardConfig({
    required this.host,
    required this.port,
    required this.isAmnezia,
  });

  final String host;
  final int port;
  final bool isAmnezia;
}

/// Mirrors the core's INI reader (`internal/awgconfig/awgconfig.go:130`).
const _amneziaOnlyKeys = {
  'jc',
  'jmin',
  'jmax',
  's1',
  's2',
  's3',
  's4',
  'h1',
  'h2',
  'h3',
  'h4',
  'i1',
  'i2',
  'i3',
  'i4',
  'i5',
  'itime',
};

/// Reads only the endpoint and the AmneziaWG marker rather than the whole INI:
/// the raw text goes to the core untouched, which does the complete parse.
WireguardConfig? readWireguardIni(String ini) {
  var section = '';
  var isAmnezia = false;
  String? host;
  int? port;

  for (final rawLine in ini.split('\n')) {
    final line = rawLine.trim();
    if (line.isEmpty || line.startsWith('#') || line.startsWith(';')) continue;

    if (line.startsWith('[')) {
      section = line.toLowerCase();
      continue;
    }

    final eq = line.indexOf('=');
    if (eq <= 0) continue;
    final key = line.substring(0, eq).trim().toLowerCase();
    final value = line.substring(eq + 1).trim();

    if (_amneziaOnlyKeys.contains(key)) {
      isAmnezia = true;
      continue;
    }

    if (key == 'endpoint' && section.contains('peer') && host == null) {
      final endpoint = _splitHostPort(value);
      if (endpoint != null) {
        host = endpoint.$1;
        port = endpoint.$2;
      }
    }
  }

  if (host == null || port == null) return null;
  return WireguardConfig(host: host, port: port, isAmnezia: isAmnezia);
}

(String, int)? _splitHostPort(String value) {
  final trimmed = value.trim();
  if (trimmed.isEmpty) return null;

  String hostPart;
  String portPart;

  if (trimmed.startsWith('[')) {
    final close = trimmed.indexOf(']');
    if (close < 0 || close + 2 > trimmed.length || trimmed[close + 1] != ':') {
      return null;
    }
    hostPart = trimmed.substring(1, close);
    portPart = trimmed.substring(close + 2);
  } else {
    final colon = trimmed.lastIndexOf(':');
    if (colon <= 0) return null;
    hostPart = trimmed.substring(0, colon);
    portPart = trimmed.substring(colon + 1);
  }

  final port = int.tryParse(portPart);
  if (hostPart.isEmpty || port == null || !isValidPort(port)) {
    return null;
  }
  return (hostPart, port);
}
