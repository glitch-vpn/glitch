// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:math';

import '../db/tables.dart' show RuleKind;
import 'link_syntax.dart';
import 'rule_values.dart';
import 'share_link.dart';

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
  'j1',
  'j2',
  'j3',
  'itime',
  'headerprotectionkey',
  'contentpaddingaddition',
  'rekeyaftertime',
  'rekeytimeout',
  'rejectaftertime',
  'keepalivetimeout',
  'maxhandshakeattempts',
  'randomtrailers',
  'disablecookies',
};

/// INCY accepts AmneziaWG tuning in [Device]. The core reads these keys from
/// [Interface], where the device's tuning takes precedence on duplicate keys.
String wireguardIniFromShare(String config) {
  if (!_deviceSection.hasMatch(config)) return config;
  final tuning = <String, String>{};
  var inDevice = false;
  for (final raw in config.split('\n')) {
    final line = trimLikeGo(raw);
    if (line.startsWith('[') && line.endsWith(']')) {
      inDevice = _deviceSection.hasMatch(line);
      continue;
    }
    if (!inDevice) continue;
    final equals = line.indexOf('=');
    if (equals < 0) continue;
    final key = _lowerLikeGo(trimLikeGo(line.substring(0, equals)));
    if (_amneziaOnlyKeys.contains(key)) tuning[key] = line;
  }
  return tuning.isEmpty
      ? config
      : '$config\n[Interface]\n${tuning.values.join('\n')}\n';
}

final _deviceSection = RegExp(
  r'^[ \t]*\[Device\][ \t\r]*$',
  multiLine: true,
  caseSensitive: false,
);

/// Reads only the endpoint and the AmneziaWG marker rather than the whole INI:
/// the raw text goes to the core untouched, which does the complete parse. The
/// endpoint is the one the core connects to, read as its
/// `internal/awgconfig/awgconfig.go` does; the two must move together.
WireguardConfig? readWireguardIni(String ini) {
  final (:interface, :peers) = _readSections(ini);
  if (peers.isEmpty) return null;

  final endpoint = splitHostPort(_primaryPeer(peers)['endpoint'] ?? '');
  if (endpoint == null) return null;
  final (host, portText) = endpoint;
  final port = parseDecimal(portText);
  if (host.isEmpty || port == null || !isValidPort(port)) return null;
  return WireguardConfig(
    host: host,
    port: port,
    isAmnezia: _amneziaOnlyKeys.any(interface.containsKey),
  );
}

/// What names the first peer of [ini] as one server of one user: its endpoint
/// and keys. Never log it. Null where one of them is missing.
String? wireguardIdentity(String ini) {
  final (:interface, :peers) = _readSections(ini);
  if (peers.isEmpty) return null;
  final parts = [
    interface['privatekey'],
    peers.first['publickey'],
    peers.first['endpoint'],
  ];
  return parts.contains(null) ? null : parts.join('\n');
}

/// The core's `ParseINI`: a repeated key keeps its last value, and the keys of
/// a section that is neither `[Interface]` nor `[Peer]` are ignored.
({Map<String, String> interface, List<Map<String, String>> peers})
_readSections(String ini) {
  final interface = <String, String>{};
  final peers = <Map<String, String>>[];
  Map<String, String>? section;

  for (final rawLine in ini.split('\n')) {
    final line = trimLikeGo(rawLine);
    if (line.isEmpty || line.startsWith('#') || line.startsWith(';')) continue;

    if (line.startsWith('[') && line.endsWith(']')) {
      switch (_lowerLikeGo(line.replaceAll(_sectionEdges, ''))) {
        case 'interface':
          section = interface;
        case 'peer':
          peers.add(section = {});
        default:
          section = null;
      }
      continue;
    }

    final equals = line.indexOf('=');
    if (equals < 0) continue;
    final key = _lowerLikeGo(trimLikeGo(line.substring(0, equals)));
    section?[key] = trimLikeGo(line.substring(equals + 1));
  }
  return (interface: interface, peers: peers);
}

/// The core's `PrimaryPeer`: the peer with the widest IPv4 route wins, then
/// the one with the widest IPv6 route, a default route of either family coming
/// first; of equal peers it is the last.
Map<String, String> _primaryPeer(List<Map<String, String>> peers) {
  var primary = peers.first;
  var primaryRank = _routeRank(primary);
  for (final peer in peers.skip(1)) {
    final rank = _routeRank(peer);
    if (!_ranksAhead(primaryRank, rank)) {
      primary = peer;
      primaryRank = rank;
    }
  }
  return primary;
}

List<int> _routeRank(Map<String, String> peer) {
  var ipv4 = _noRoute;
  var ipv6 = _noRoute;
  for (final part in (peer['allowedips'] ?? '').split(',')) {
    final prefix = trimLikeGo(part);
    final slash = prefix.lastIndexOf('/');
    if (slash < 0 || !isWellFormedMatcher(RuleKind.ip, prefix)) continue;
    final bits = int.parse(prefix.substring(slash + 1));
    if (prefix.contains(':')) {
      ipv6 = min(ipv6, bits);
    } else {
      ipv4 = min(ipv4, bits);
    }
  }
  return [ipv4 == 0 ? 0 : 1, ipv6 == 0 ? 0 : 1, ipv4, ipv6];
}

bool _ranksAhead(List<int> rank, List<int> other) {
  for (var index = 0; index < rank.length; index++) {
    if (rank[index] != other[index]) return rank[index] < other[index];
  }
  return false;
}

/// Narrower than any prefix length.
const _noRoute = 1 << 29;

final _sectionEdges = RegExp(r'^[\[\] \t]+|[\[\] \t]+$');

/// Go lowers `İ` to a plain `i`, Dart to an `i` and a combining dot.
String _lowerLikeGo(String value) =>
    value.replaceAll('\u0130', 'i').toLowerCase();
