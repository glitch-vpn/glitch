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

/// [config] with the tuning of its `[Device]`, where AmneziaWG's documentation
/// and INCY write it, moved to the first `[Interface]`, the one section the core
/// reads it from. A key written in both keeps the value of `[Device]`. One with no
/// value there sets nothing.
String wireguardIniWithDevice(String config) {
  final lines = config.split('\n');
  if (!lines.any(opensDeviceSection)) return config;

  final tuning = <String, String>{};
  final kept = <({String line, String? section})>[];
  String? section;
  for (final line in lines) {
    section = _sectionOf(line) ?? section;
    if (section != 'device') {
      kept.add((line: line, section: section));
      continue;
    }
    final text = trimLikeGo(line);
    if (_isComment(text)) kept.add((line: line, section: section));
    if (_settingOf(text) case (:final key, :final value)?
        when value.isNotEmpty && _isTuning(key)) {
      tuning[key] = text;
    }
  }

  final header = kept.indexWhere(
    (entry) => _sectionOf(entry.line) == 'interface',
  );
  if (header < 0) return config;
  final lineEnd = kept[header].line.endsWith('\r') ? '\r' : '';
  return [
    for (final (index, (:line, :section)) in kept.indexed) ...[
      if (section != 'interface' || !tuning.containsKey(_settingOf(line)?.key))
        line,
      if (index == header)
        for (final setting in tuning.values) '$setting$lineEnd',
    ],
  ].join('\n').trim();
}

/// Whether [line] opens a `[Device]` section.
bool opensDeviceSection(String line) => _sectionOf(line) == 'device';

/// Whether [ini] sets a key of AmneziaWG's numbered families (`S5`, `H5`, `I6`,
/// `J4`) that no version read here has. One with no value, or a padding of zero,
/// sets nothing. Any other unknown key is passed over, since files written for
/// other clients carry keys of their own and connect.
bool holdsNewerTuning(String ini) => ini
    .split('\n')
    .map(_settingOf)
    .nonNulls
    .any(
      (setting) =>
          _numberedKey.hasMatch(setting.key) &&
          !_amneziaOnlyKeys.contains(setting.key) &&
          setting.value.isNotEmpty &&
          !(setting.key.startsWith('s') && setting.value == '0'),
    );

bool _isTuning(String key) =>
    _amneziaOnlyKeys.contains(key) || _numberedKey.hasMatch(key);

final _numberedKey = RegExp(r'^[shij][0-9]+$');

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

Set<String> wireguardPeerHosts(String ini) => {
  for (final peer in _readSections(ini).peers)
    if (splitHostPort(peer['endpoint'] ?? '') case (final host, _)) host,
};

/// The core's `ParseINI`: a repeated key keeps its last value, and the keys of
/// a section that is neither `[Interface]` nor `[Peer]` are ignored.
({Map<String, String> interface, List<Map<String, String>> peers})
_readSections(String ini) {
  final interface = <String, String>{};
  final peers = <Map<String, String>>[];
  Map<String, String>? section;

  for (final rawLine in ini.split('\n')) {
    if (_sectionOf(rawLine) case final name?) {
      switch (name) {
        case 'interface':
          section = interface;
        case 'peer':
          peers.add(section = {});
        default:
          section = null;
      }
      continue;
    }

    if (_settingOf(rawLine) case (:final key, :final value)?) {
      section?[key] = value;
    }
  }
  return (interface: interface, peers: peers);
}

/// The name of the section [rawLine] opens, null for any other line.
String? _sectionOf(String rawLine) {
  final line = trimLikeGo(rawLine);
  return line.startsWith('[') && line.endsWith(']')
      ? _lowerLikeGo(line.replaceAll(_sectionEdges, ''))
      : null;
}

({String key, String value})? _settingOf(String rawLine) {
  final line = trimLikeGo(rawLine);
  final equals = line.indexOf('=');
  if (equals < 0 || _isComment(line)) return null;
  return (
    key: _lowerLikeGo(trimLikeGo(line.substring(0, equals))),
    value: trimLikeGo(line.substring(equals + 1)),
  );
}

bool _isComment(String line) => line.startsWith('#') || line.startsWith(';');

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
