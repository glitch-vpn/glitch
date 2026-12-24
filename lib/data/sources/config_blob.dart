// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'amnezia_vpn_key.dart';
import 'clash_document.dart';
import 'link_parser.dart';
import 'parse_failure.dart';
import 'parsed_server.dart';
import 'payload_limit.dart';
import 'share_link_server.dart' show isBareHttpAddress, unreadHttpEntry;

Future<BlobParseResult?> readConfigBlob(
  String blob, {
  String? wireguardConfigName,
}) => parseOnWorker(
  blob,
  (text) => parseConfigBlob(text, wireguardConfigName: wireguardConfigName),
);

BlobParseResult parseConfigBlob(String blob, {String? wireguardConfigName}) {
  // A Clash document is one thing rather than a list of links, so it is read
  // whole before the blob is split into entries.
  final clash = parseClashProxies(blob);
  if (clash != null) return clash;

  final servers = <ParsedServer>[];
  final failures = <ParseFailure>[];
  final exportBudget = AmneziaExportBudget();

  final entries =
      wireguardConfigName != null && isRawWireguardConfig(blob)
          ? [blob]
          : splitBlobEntries(blob);
  for (final entry in entries) {
    for (final result in parseLinkEntries(
      entry,
      wireguardConfigName: wireguardConfigName,
      exportBudget: exportBudget,
    )) {
      switch (result) {
        // A pasted `http(s)://host:port` alone is a subscription address.
        case LinkParsed() when isBareHttpAddress(entry):
          failures.add(unreadHttpEntry(entry));
        case LinkParsed(:final server):
          servers.add(server);
        case LinkFailed(:final failure):
          failures.add(failure);
      }
    }
  }

  return BlobParseResult(servers: servers, failures: failures);
}

/// A raw AmneziaWG INI stays one entry despite spanning lines, matching the
/// core's `splitEngineLinks`.
List<String> splitBlobEntries(String blob) {
  final trimmed = blob.trim();
  if (trimmed.isEmpty) return const [];
  if (isRawWireguardConfig(trimmed)) return [trimmed];

  return trimmed
      .split('\n')
      .map((line) => line.trim())
      .where((line) => line.isNotEmpty)
      .toList();
}
