// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:io' show InternetAddress;

import '../sources/clash_yaml.dart' show ClashMap;
import '../sources/flexible_base64.dart';
import '../sources/link_parser.dart' show isRawWireguardConfig;
import '../sources/link_syntax.dart';
import '../sources/mieru_link.dart';
import '../sources/mihomo_document.dart';
import '../sources/share_link.dart' show splitHostPort;
import '../sources/stored_document.dart';
import '../sources/vmess_link.dart';
import '../sources/wireguard_config.dart';
import 'host_spelling.dart';

/// What a stored link says of its server besides the [address]. `hosts` are the
/// transport's Host and authority, the TLS server name, the certificate names to
/// check and the hosts of a second server. `paths` are the segments of a path or
/// a gRPC service name, and a path's query. For masking text, so a link that
/// does not read gives nothing and never throws.
///
/// The server name of a REALITY link is a site the server borrows. A masked host
/// is masked wherever it stands, which would hide the user's own connections to
/// that site, so the name is given only where it shares its registrable domain
/// with the server's other hosts and is therefore the provider's own.
({Set<String> hosts, Set<String> paths}) serverTransportNames(
  String rawLink, {
  required String address,
}) {
  if (StoredDocument.read(rawLink) case final document?) {
    final names =
        _TransportNames()
          ..addDocument(document.chain, mihomo: document.mihomo)
          ..addOwnBorrowed(address);
    return (hosts: names.hosts, paths: names.paths);
  }
  final lower = rawLink.toLowerCase();
  if (lower.startsWith('mieru://')) {
    return (hosts: mieruHosts(rawLink), paths: <String>{});
  }
  const prefix = 'awg://';
  if (lower.startsWith(prefix)) {
    final payload = rawLink.substring(prefix.length).split('#').first;
    final ini = decodeBase64Flexible(payload);
    return (
      hosts: ini == null ? <String>{} : wireguardPeerHosts(ini),
      paths: <String>{},
    );
  }
  if (isRawWireguardConfig(rawLink)) {
    return (hosts: wireguardPeerHosts(rawLink), paths: <String>{});
  }
  final params =
      readVmessLink(rawLink)?.params ?? firstQueryValues(rawLinkQuery(rawLink));
  final names = _TransportNames();
  if (params.isEmpty) return (hosts: names.hosts, paths: names.paths);
  if (lower.startsWith('tuic://')) names.addHosts(params['ip']);
  if (lower.startsWith('ss://')) names.addPlugin(params['plugin']);

  final isReality =
      trimLikeGo(params['security'] ?? '').toLowerCase() == 'reality' &&
      carriesReality(params['type'] ?? '');
  names
    ..addHosts(params['host'])
    ..addHosts(params['authority'])
    ..addHosts(params['vcn']);
  if (isReality) {
    names.borrowed.add(params['sni']);
  } else {
    names
      ..addHosts(params['sni'])
      ..addHosts(params['peer']);
  }
  // `ech` may be `<domain>+<DNS server>`, the name whose record is asked for.
  final ech = params['ech'] ?? '';
  final domainEnd = ech.indexOf('+');
  if (domainEnd > 0 && ech.contains('://')) {
    names.addHosts(ech.substring(0, domainEnd));
  }
  names
    ..addPath(params['path'])
    ..addPath(params['serviceName'])
    ..addXhttpExtra(params['extra'])
    ..addOwnBorrowed(address);
  return (hosts: names.hosts, paths: names.paths);
}

class _TransportNames {
  final hosts = <String>{};
  final paths = <String>{};

  /// The REALITY server names, judged once every host of the link is known.
  final borrowed = <String?>[];

  /// One host or a comma-separated list, each in [asciiHost]'s spelling.
  void addHosts(String? value) {
    if (value == null) return;
    for (final entry in value.split(',')) {
      if (hosts.length >= _mostNames) return;
      final host = _hostIn(entry);
      if (host != null) hosts.add(host);
    }
  }

  void addPlugin(String? plugin) {
    if (plugin == null) return;
    for (final field in _pluginField.allMatches(plugin).skip(1)) {
      final setting = field[0]!.replaceAll(r'\', '');
      final equals = setting.indexOf('=');
      if (equals < 0) continue;
      final key = trimLikeGo(setting.substring(0, equals));
      if (key == 'host' || key == 'obfs-host') {
        addHosts(setting.substring(equals + 1));
      }
    }
  }

  void addPath(String? value) {
    if (value == null) return;
    final queryStart = value.indexOf('?');
    final path = queryStart < 0 ? value : value.substring(0, queryStart);
    path.split(_segmentEnd).forEach(_addPathPart);
    if (queryStart >= 0) _addPathPart(value.substring(queryStart + 1));
    // xray reads a service name whole, a question mark included.
    if (queryStart >= 0) value.split(_segmentEnd).forEach(_addPathPart);
  }

  void _addPathPart(String part) {
    if (part.isEmpty ||
        part.length > _longestPathPart ||
        paths.length >= _mostNames ||
        _prefixLength.hasMatch(part)) {
      return;
    }
    paths.add(part);
  }

  void addOwnBorrowed(String address) {
    final ownDomains = {
      for (final host in [...hosts, _hostIn(address)].nonNulls)
        _registrableDomain(host),
    }..remove(null);
    for (final name in borrowed) {
      final host = name == null ? null : _hostIn(name);
      if (host != null && ownDomains.contains(_registrableDomain(host))) {
        addHosts(host);
      }
    }
  }

  /// XHTTP's `extra` may name a second server for the download, with a host, a
  /// path and TLS settings of its own.
  void addXhttpExtra(String? extra) {
    if (extra == null || extra.isEmpty) return;
    addDocument(readXhttpExtra(extra));
  }

  void addDocument(Object? document, {bool mihomo = false}) {
    // A list in place of recursion: the depth is the provider's to choose.
    final pending = [document];
    final borrowers = Set<Object?>.identity();
    if (mihomo && document is List<ClashMap>) {
      for (final proxy in document) {
        if (proxy.runsReality) borrowers.add(proxy);
        if (proxy.downloadProxy case final download?) {
          if (download.runsReality) {
            borrowers.add(proxy.downloadSettings);
          } else if (download['servername'] case final String name) {
            // It may be the server's own, which the download then takes for TLS.
            addHosts(name);
          }
        }
      }
    }
    while (pending.isNotEmpty) {
      switch (pending.removeLast()) {
        case final List<Object?> items:
          pending.addAll(items);
        case final Map<String, Object?> written:
          final fields = _foldedKeys(written, mihomo: mihomo);
          _addRealityName(fields);
          if (borrowers.contains(written)) {
            borrowed.addAll([
              for (final key in const ['servername', 'sni'])
                if (fields.remove(key) case final String name) name,
            ]);
          }
          for (final MapEntry(:key, :value) in fields.entries) {
            _addExtraField(key, value, pending);
          }
      }
    }
  }

  void _addExtraField(String key, Object? value, List<Object?> pending) {
    if (key == 'realitysettings') return;
    final isHost = _extraHostKeys.contains(key);
    final isPath = _extraPathKeys.contains(key);
    for (final text in value is List<Object?> ? value : [value]) {
      if (text is! String) {
        pending.add(text);
      } else if (isHost) {
        addHosts(text);
      } else if (isPath) {
        addPath(text);
      }
    }
  }

  /// With no host of its own, xray writes the download's REALITY server name as
  /// the host it downloads from. A stream that runs no REALITY borrows no name.
  void _addRealityName(Map<String, Object?> settings) {
    final reality = settings['realitysettings'];
    if (reality is! Map<String, Object?>) return;
    final name = _foldedKeys(reality)['servername'];
    if (name is! String) return;
    final transport =
        settings['xhttpsettings'] ?? settings['splithttpsettings'];
    final host =
        transport is Map<String, Object?>
            ? _foldedKeys(transport)['host']
            : null;
    if (settings.isRealityStream && host is String && host.isNotEmpty) {
      borrowed.add(name);
    } else {
      addHosts(name);
    }
  }
}

/// The names as the engine matches them.
Map<String, Object?> _foldedKeys(
  Map<String, Object?> fields, {
  bool mihomo = false,
}) => {
  for (final MapEntry(:key, :value) in fields.entries)
    documentKey(key, mihomo: mihomo): value,
};

/// The host in [written], which may be a URL, carry a port or start with a
/// wildcard; null where it is no address and no name under a public suffix, so
/// that a Host of `tcp` or `com` masks no word and no whole zone.
String? _hostIn(String written) {
  var host = trimLikeGo(written);
  final schemeEnd = host.indexOf('://');
  if (schemeEnd >= 0) host = host.substring(schemeEnd + 3);
  host = host.split(_authorityEnd).first;
  host = host.substring(host.lastIndexOf('@') + 1);
  host = splitHostPort(host)?.$1 ?? host;
  if (host.startsWith('[') && host.endsWith(']')) {
    host = host.substring(1, host.length - 1);
  }
  if (host.startsWith('*.')) host = host.substring(2);
  if (host.endsWith('.')) host = host.substring(0, host.length - 1);
  if (host.isEmpty || host.length > _longestPathPart) return null;
  if (InternetAddress.tryParse(host) != null) return host;

  final name = asciiHost(host);
  if (name.length > _longestHost || !_hostName.hasMatch(name)) return null;
  return _registrableDomain(name) == null ? null : name;
}

/// The part of [host] its owner registered, null for an address and for a
/// public suffix alone. Two labels, or three under a two-letter zone's own
/// second level (`co.uk`): the public suffix list is not carried, and an
/// owner read too widely only masks one name more.
String? _registrableDomain(String host) {
  if (!_hostName.hasMatch(host)) return null;
  final labels = host.split('.');
  final hasSecondLevelZone =
      labels.last.length == 2 &&
      _secondLevelZones.contains(labels[labels.length - 2]);
  final ownedCount = hasSecondLevelZone ? 3 : 2;
  if (labels.length < ownedCount) return null;
  return labels.sublist(labels.length - ownedCount).join('.');
}

const _extraHostKeys = {
  'address',
  'server',
  'endpoint',
  'authority',
  'sni',
  'host',
  'servername',
  'verifypeercertbyname',
  'name-cert-verify',
  'query-server-name',
  'grpc-authority',
  'ip',
};

const _extraPathKeys = {'path', 'servicename', 'grpc-service-name'};

const _secondLevelZones = {
  'ac', 'co', 'com', 'edu', 'gob', 'gov', 'ltd', 'mil', 'ne', 'net', 'or', //
  'org',
};

final _authorityEnd = RegExp('[/?#]');
// SIP002 lets a backslash quote a semicolon inside a setting.
final _pluginField = RegExp(r'(?:\\.|[^;\\])+');
final _segmentEnd = RegExp('[/|]');

/// Dotted labels whose last is not a number, so a version is no host.
final _hostName = RegExp(
  r'^(?:[a-z0-9_-]{1,63}\.)+(?![0-9]+$)[a-z0-9_-]{1,63}$',
);

/// Digits after a slash that an address range ends in.
final _prefixLength = RegExp(r'^[0-9]{1,3}$');

/// The longest name DNS carries.
const _longestHost = 253;

const _longestPathPart = 1024;

/// The most hosts, and the most path parts, taken from one link: its length is
/// the provider's choice, and every name costs memory for the process's life.
const _mostNames = 32;
