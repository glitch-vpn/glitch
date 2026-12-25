// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'clash_document.dart';
import 'entry_reader.dart';
import 'link_parser.dart';
import 'parse_failure.dart';
import 'payload_limit.dart';
import 'share_link_server.dart' show isBareHttpAddress, unreadHttpEntry;
import 'wireguard_config.dart' show opensDeviceSection;
import 'xray_document.dart';

Future<BlobParseResult?> readConfigBlob(
  String blob, {
  String? wireguardConfigName,
}) => parseOnWorker(
  blob,
  (text) => parseConfigBlob(text, wireguardConfigName: wireguardConfigName),
);

/// The servers of a Clash or an Xray configuration, null for any other text.
BlobParseResult? parseConfiguration(String text) =>
    parseClashProxies(text) ?? parseXrayConfigurations(text);

BlobParseResult parseConfigBlob(String blob, {String? wireguardConfigName}) {
  // A configuration is one thing rather than a list of links, so it is read
  // whole before the blob is split into entries.
  if (parseConfiguration(blob) case final document?) return document;

  final reader = EntryReader();
  final exportBudget = ImportExpansionBudget();

  final entries =
      wireguardConfigName != null && isRawWireguardConfig(blob)
          ? [blob]
          : splitBlobEntries(blob);
  for (final entry in entries) {
    reader.read(
      () => parseLinkEntries(
        entry,
        wireguardConfigName: wireguardConfigName,
        exportBudget: exportBudget,
      ).map(
        (result) => switch (result) {
          // A pasted `http(s)://host:port` alone is a subscription address.
          LinkParsed() when isBareHttpAddress(entry) => LinkFailed(
            unreadHttpEntry(entry),
          ),
          _ => result,
        },
      ),
      MalformedLink(redactEntry(entry), 'unreadable link'),
    );
  }

  return reader.result;
}

/// A raw AmneziaWG INI stays one entry despite spanning lines, matching the
/// core's `splitEngineLinks`. Among links it ends where the next one starts, and
/// each config keeps its own `[Device]`, before its `[Interface]` or after.
List<String> splitBlobEntries(String blob) {
  final trimmed = blob.trim();
  if (trimmed.isEmpty) return const [];
  if (isRawWireguardConfig(trimmed)) return [trimmed];

  final entries = <List<String>>[];
  List<String>? config;
  bool? runEndsWithDevice;
  final lines = [for (final raw in trimmed.split('\n')) raw.trim()];
  for (final (index, line) in lines.indexed) {
    if (line.isEmpty) continue;
    final entry = [line];
    final bool opensConfig;
    if (opensDeviceSection(line)) {
      final next = lines
          .skip(index + 1)
          .takeWhile((line) => !line.contains('://'))
          .where((line) => line.startsWith('['));
      // Between two configs it is the first one's when the last of the run ends
      // with a [Device] too.
      opensConfig =
          next.isNotEmpty &&
          isRawWireguardConfig(next.first) &&
          (config == null ||
              config.any(opensDeviceSection) ||
              !(runEndsWithDevice ??= opensDeviceSection(next.last)));
    } else {
      // A config whose [Device] came first is open already.
      opensConfig =
          isRawWireguardConfig(line) &&
          (config == null || config.any(isRawWireguardConfig));
    }
    if (opensConfig) {
      config = entry;
    } else if (line.contains('://')) {
      config = null;
      runEndsWithDevice = null;
    } else if (config != null && !line.startsWith('#')) {
      config.add(line);
      continue;
    }
    entries.add(entry);
  }
  return [for (final lines in entries) lines.join('\n')];
}
