// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:convert';
import 'dart:io' show InternetAddress;
import 'dart:typed_data';

import 'flexible_base64.dart';
import 'link_syntax.dart';
import 'payload_limit.dart';
import 'share_link.dart' show hasControlCharacter;

typedef MieruEndpoint =
    ({String host, int port, String? transport, String profile});

/// The first binding supplies the row's port and transport.
MieruEndpoint? readMieruEndpoint(String link, {required bool simple}) {
  if (hasControlCharacter(link)) return null;

  if (simple) {
    final uri = Uri.tryParse(link);
    if (uri == null || uri.host.isEmpty || !hasWellFormedAuthority(link)) {
      return null;
    }
    final host = hostInCoreSpelling(uri.host);
    if (!_isHost(host)) return null;
    final delimiter = uri.userInfo.indexOf(':');
    if (delimiter <= 0 || delimiter == uri.userInfo.length - 1) {
      return null;
    }
    final query = firstQueryValues(rawLinkQuery(link));
    final port = firstPortInList(query['port'] ?? '');
    final profile = query['profile'];
    if (port == null || profile == null || profile.isEmpty) return null;
    return (
      host: host,
      port: port,
      transport: _transport(query['protocol']),
      profile: profile,
    );
  }

  try {
    final (_, profile) = _clientProfile(link);
    return _endpoint(profile);
  } on FormatException {
    return null;
  }
}

String? _transport(String? protocol) => switch (protocol?.toLowerCase()) {
  'tcp' => 'tcp',
  'udp' => 'udp',
  _ => null,
};

// ClientConfig.activeProfile (2) selects a ClientProfile (1) by profileName (1).
_MieruMessage _clientConfig(String link) {
  final fragment = link.indexOf('#');
  final payload = decodeBase64Bytes(
    link.substring('mieru://'.length, fragment < 0 ? null : fragment),
  );
  if (payload == null) throw const FormatException();
  return _MieruMessage(payload);
}

(_MieruMessage, _MieruMessage) _clientProfile(String link) {
  final config = _clientConfig(link);
  final active = config.text(2);
  final profiles = config.messages(1);
  final profile =
      active == null
          ? profiles.singleOrNull
          : profiles.where((profile) => profile.text(1) == active).singleOrNull;
  if (profile == null) throw const FormatException();
  return (config, profile);
}

String? relabelMieru(String link, String name, {required bool simple}) {
  if (simple) {
    final start = link.indexOf('?') + 1;
    if (start == 0) return null;
    final pairs = link.substring(start).split('&');
    for (var index = 0; index < pairs.length; index++) {
      final pair = pairs[index];
      final equals = pair.indexOf('=');
      if (equals < 0 ||
          unescapeShareText(pair.substring(0, equals), plusIsSpace: true) !=
              'profile') {
        continue;
      }
      pairs[index] =
          pair.substring(0, equals + 1) + Uri.encodeQueryComponent(name);
      return link.substring(0, start) + pairs.join('&');
    }
    return null;
  }
  try {
    final (config, profile) = _clientProfile(link);
    final encoded = utf8.encode(name);
    final renamed = profile.replace({1: encoded});
    final payload = config.replace({1: renamed, 2: encoded});
    return 'mieru://${base64.encode(payload)}';
  } on FormatException {
    return null;
  }
}

/// A shareable row contains the selected server and all its port bindings.
/// Keep the rest of the profile, including fields the app does not interpret.
Iterable<String> mieruServerLinks(
  String link,
  ImportExpansionBudget budget,
) sync* {
  if (hasControlCharacter(link)) throw const FormatException();
  final (config, profile) = _clientProfile(link);
  final servers = profile._strings[3];
  if (servers == null || servers.length == 1) {
    yield link;
    return;
  }
  final settings = profile.replace({3: null});
  final fragment = link.indexOf('#');
  final suffix = fragment < 0 ? '' : link.substring(fragment);
  for (final server in servers) {
    final single = [...settings, ..._fieldBytes(3, server)];
    final payload = config.replace({1: single});
    final entry = 'mieru://${base64.encode(payload)}$suffix';
    budget.take(utf8.encode(entry).length);
    yield entry;
  }
}

Set<String> mieruHosts(String link) {
  final hosts = <String>{};
  try {
    for (final profile in _clientConfig(link).messages(1)) {
      for (final server in profile.messages(3)) {
        for (final host in [server.text(1), server.text(2)].nonNulls) {
          if (_isHost(host)) hosts.add(host);
        }
      }
    }
  } on FormatException {
    // Keep any names already read from a damaged stored link.
  }
  return hosts;
}

final _hostLabel = RegExp(
  r'^[\p{L}\p{N}](?:[\p{L}\p{M}\p{N}-]{0,61}[\p{L}\p{M}\p{N}])?$',
  unicode: true,
);

bool _isHost(String host) {
  if (host.isEmpty ||
      host.length > 254 ||
      host.contains('%') ||
      hasControlCharacter(host)) {
    return false;
  }
  if (InternetAddress.tryParse(host) != null) return true;
  final domain = host.endsWith('.') ? host.substring(0, host.length - 1) : host;
  return domain.length <= 253 && domain.split('.').every(_hostLabel.hasMatch);
}

MieruEndpoint? _endpoint(_MieruMessage profile) {
  final server = profile.messages(3).singleOrNull;
  final binding = server?.messages(3).firstOrNull;
  if (server == null || binding == null) return null;

  final domain = server.text(2);
  final ip = server.text(1);
  if (ip != null && ip.isNotEmpty && InternetAddress.tryParse(ip) == null) {
    return null;
  }
  final host = domain == null || domain.isEmpty ? ip : domain;
  final port = binding.number(1) ?? firstPortInList(binding.text(3) ?? '');
  if (host == null || !_isHost(host) || port == null || !isValidPort(port)) {
    return null;
  }
  return (
    host: host,
    port: port,
    transport: switch (binding.number(2)) {
      1 => 'udp',
      2 => 'tcp',
      _ => null,
    },
    profile: profile.text(1) ?? '',
  );
}

// All fields written here have one-byte tags and length-delimited values.
List<int> _fieldBytes(int field, List<int> value) {
  final bytes = [(field << 3) | 2];
  var length = value.length;
  while (length >= 128) {
    bytes.add((length & 127) | 128);
    length >>= 7;
  }
  return bytes
    ..add(length)
    ..addAll(value);
}

class _MieruMessage {
  _MieruMessage(this.bytes) {
    var offset = 0;

    int readVarint() {
      var value = 0;
      for (var shift = 0; offset < bytes.length && shift < 64; shift += 7) {
        final next = bytes[offset++];
        if (shift == 63 && next > 1) break;
        value |= (next & 0x7f) << shift;
        if (next < 0x80) return value;
      }
      throw const FormatException('invalid protobuf varint');
    }

    while (offset < bytes.length) {
      final start = offset;
      final tag = readVarint();
      final field = tag >> 3;
      final wire = tag & 7;
      if (field <= 0 || field >= 1 << 29) {
        throw const FormatException('invalid protobuf field');
      }
      if (wire == 0) {
        _numbers[field] = readVarint();
        continue;
      }
      final length = switch (wire) {
        1 => 8,
        2 => readVarint(),
        5 => 4,
        _ => throw const FormatException('invalid protobuf wire type'),
      };
      if (length < 0 || length > bytes.length - offset) {
        throw const FormatException('truncated protobuf field');
      }
      final end = offset + length;
      if (wire == 2) {
        _fields.add((field, start, end));
        (_strings[field] ??= []).add(Uint8List.sublistView(bytes, offset, end));
      }
      offset = end;
    }
  }

  final Uint8List bytes;
  final _fields = <(int, int, int)>[];

  List<int> replace(Map<int, List<int>?> replacements) {
    final result = <int>[];
    var offset = 0;
    final written = <int>{};
    for (final (field, start, end) in _fields) {
      if (!replacements.containsKey(field)) continue;
      result.addAll(Uint8List.sublistView(bytes, offset, start));
      final value = replacements[field];
      if (value != null && written.add(field)) {
        result.addAll(_fieldBytes(field, value));
      }
      offset = end;
    }
    result.addAll(Uint8List.sublistView(bytes, offset));
    for (final MapEntry(:key, :value) in replacements.entries) {
      if (value != null && !written.contains(key)) {
        result.addAll(_fieldBytes(key, value));
      }
    }
    return result;
  }

  final _numbers = <int, int>{};
  final _strings = <int, List<Uint8List>>{};

  int? number(int field) => _numbers[field];

  String? text(int field) {
    final bytes = _strings[field]?.last;
    return bytes == null ? null : utf8.decode(bytes);
  }

  Iterable<_MieruMessage> messages(int field) =>
      (_strings[field] ?? const []).map(_MieruMessage.new);
}
