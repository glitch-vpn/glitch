// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'flexible_base64.dart';
import 'parse_failure.dart';
import 'payload_limit.dart';

typedef AmneziaTunnel = ({String config, String? name});

/// Counts inflated bytes across all the AmneziaVPN keys in one import.
class AmneziaExportBudget {
  var _remaining = maximumPayloadBytes;

  void _take(int length) {
    if (length > _remaining) throw const FormatException();
    _remaining -= length;
  }
}

/// An AmneziaVPN export contains a JSON document framed by Qt's qCompress.
/// 3x-ui uses the same scheme for a plain WireGuard config.
({List<AmneziaTunnel> tunnels, List<ParseFailure> failures}) readAmneziaVpnKey(
  String payload,
  String entry,
  AmneziaExportBudget? budget,
) {
  try {
    final bytes = decodeBase64Bytes(payload);
    if (bytes == null || bytes.isEmpty) throw const FormatException();
    // A qCompress frame within the export limit starts with a zero byte.
    if (bytes.first != 0) {
      final config = utf8.decode(bytes);
      if (config.trimLeft().startsWith('{')) return _readExport(config, entry);
      return (tunnels: [_panelTunnel(config)], failures: []);
    }
    return _readExport(_inflateExport(bytes, budget), entry);
  } on FormatException {
    return (
      tunnels: const [],
      failures: [MalformedLink(entry, 'undecodable payload')],
    );
  }
}

({List<AmneziaTunnel> tunnels, List<ParseFailure> failures}) _readExport(
  String text,
  String entry,
) {
  final export = _readObject(text);
  final containers = export['containers'];
  // Telegram and Amnezia Gateway keys must be redeemed by their own client.
  if (const {1, 2}.contains(export['config_version']) ||
      export.containsKey('api_config') ||
      containers == null && export.containsKey('hostName') ||
      containers is List && containers.isEmpty) {
    return (tunnels: const [], failures: [UnsupportedServer(entry)]);
  }
  if (containers is! List || containers.length > _maximumContainers) {
    throw const FormatException();
  }

  final tunnels = <AmneziaTunnel>[];
  final failures = <ParseFailure>[];
  final description = export['description'];
  final name = description is String ? description.trim() : null;
  final defaultContainer = export['defaultContainer'];
  final ordered = [
    for (final container in containers)
      if (container is Map && container['container'] == defaultContainer)
        container,
    for (final container in containers)
      if (container is! Map || container['container'] != defaultContainer)
        container,
  ];
  for (final container in ordered) {
    try {
      if (container is! Map || container['container'] is! String) {
        throw const FormatException();
      }
      final protocol = switch (container['container']) {
        'amnezia-awg' || 'amnezia-awg2' => container['awg'],
        'amnezia-wireguard' => container['wireguard'],
        _ => null,
      };
      final lastConfig = protocol is Map ? protocol['last_config'] : null;
      if (lastConfig == null || lastConfig == '') {
        failures.add(UnsupportedServer(entry));
        continue;
      }
      if (lastConfig is! String) throw const FormatException();
      final config = _readObject(lastConfig)['config'];
      if (config is! String || config.isEmpty) throw const FormatException();
      tunnels.add((config: config, name: name == '' ? null : name));
    } on FormatException {
      failures.add(MalformedLink(entry, 'undecodable payload'));
    }
  }
  return (tunnels: tunnels, failures: failures);
}

/// Moving 3x-ui's comment above the first peer to the link name keeps the
/// stored config's identity stable when the panel changes its remark.
AmneziaTunnel _panelTunnel(String config) {
  final lines = config.split('\n');
  int? previous;
  for (var index = 0; index < lines.length; index++) {
    final line = lines[index].trim();
    if (line == '[Peer]') {
      if (previous == null) break;
      final comment = lines[previous].trim();
      if (!comment.startsWith('#')) break;
      final remark = comment.substring(1).trim();
      // Commented-out settings can carry key material.
      if (_commentedSetting.hasMatch(remark)) break;
      lines.removeAt(previous);
      return (config: lines.join('\n'), name: remark.isEmpty ? null : remark);
    }
    if (line.isNotEmpty) previous = index;
  }
  return (config: config, name: null);
}

final _commentedSetting = RegExp(r'^[#;\s]*[A-Za-z][A-Za-z0-9_.-]*\s*=');

const _maximumExportBytes = 1024 * 1024;
const _maximumContainers = 32;
const _maximumExportDepth = 32;

String _inflateExport(Uint8List bytes, AmneziaExportBudget? budget) {
  // Qt prefixes the zlib stream with its decoded size in big-endian order.
  const headerLength = 4;
  const checksumLength = 4;
  if (bytes.length <= headerLength + checksumLength ||
      (bytes[headerLength] & 0xf) != 8) {
    throw const FormatException();
  }
  final frame = ByteData.sublistView(bytes);
  final length = frame.getUint32(0);
  if (length == 0 || length > _maximumExportBytes) {
    throw const FormatException();
  }
  budget?._take(length);

  final output = _ExportBytes(length);
  ZLibDecoder()
      .startChunkedConversion(output)
      .addSlice(bytes, headerLength, bytes.length, true);
  // The streaming decoder can return all the bytes before seeing the trailer.
  final checksum = frame.getUint32(bytes.length - checksumLength);
  if (output.bytes.length != length || output.checksum != checksum) {
    throw const FormatException();
  }
  return utf8.decode(output.bytes.takeBytes());
}

class _ExportBytes extends ByteConversionSink {
  _ExportBytes(this.length);

  final int length;
  final bytes = BytesBuilder(copy: false);
  var _sum = 1;
  var _sumOfSums = 0;

  int get checksum => (_sumOfSums << 16) | _sum;

  @override
  void add(List<int> chunk) {
    if (bytes.length + chunk.length > length) throw const FormatException();
    bytes.add(chunk);
    // Adler-32, the checksum in a zlib trailer.
    const modulus = 65521;
    for (final byte in chunk) {
      _sum += byte;
      _sumOfSums += _sum;
    }
    _sum %= modulus;
    _sumOfSums %= modulus;
  }

  @override
  void close() {}
}

Map<String, Object?> _readObject(String text) {
  var depth = 0;
  var inString = false;
  for (var index = 0; index < text.length; index++) {
    final character = text.codeUnitAt(index);
    if (character == 0x22) {
      inString = !inString;
    } else if (inString) {
      if (character == 0x5c) index++;
    } else if (character == 0x7b || character == 0x5b) {
      if (++depth > _maximumExportDepth) throw const FormatException();
    } else if (character == 0x7d || character == 0x5d) {
      if (--depth < 0) throw const FormatException();
    }
  }
  final parsed = jsonDecode(text);
  if (parsed is! Map<String, Object?>) throw const FormatException();
  return parsed;
}
