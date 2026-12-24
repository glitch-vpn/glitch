// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'clash_document.dart';
import 'entry_reader.dart';
import 'link_parser.dart';
import 'parse_failure.dart';
import 'payload_limit.dart';
import 'share_link_server.dart' show isBareHttpAddress, unreadHttpEntry;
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
/// core's `splitEngineLinks`. Among links it ends where the next one starts.
List<String> splitBlobEntries(String blob) {
  final trimmed = blob.trim();
  if (trimmed.isEmpty) return const [];
  if (isRawWireguardConfig(trimmed)) return [trimmed];

  final entries = <List<String>>[];
  List<String>? config;
  for (final raw in trimmed.split('\n')) {
    final line = raw.trim();
    if (line.isEmpty) continue;
    final entry = [line];
    if (isRawWireguardConfig(line)) {
      config = entry;
    } else if (line.contains('://')) {
      config = null;
    } else if (config != null && !line.startsWith('#')) {
      config.add(line);
      continue;
    }
    entries.add(entry);
  }
  return [for (final lines in entries) lines.join('\n')];
}
