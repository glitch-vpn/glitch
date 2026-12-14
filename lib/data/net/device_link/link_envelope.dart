// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:typed_data';

/// What a TV puts on the link: a report, its logs or its connections.
enum LinkDocumentKind { report, logs, connections }

/// Writes what a TV sends: the kind's name, a line feed, then the body, which is
/// exactly what the phone's Save or Share of the same thing writes. Every
/// sender writes through here and the receiver reads through [readLinkEnvelope],
/// so neither tells one kind from another by what the body looks like.
Uint8List writeLinkEnvelope(LinkDocumentKind kind, List<int> body) {
  final head = kind.name.codeUnits;
  final bytes =
      Uint8List(head.length + 1 + body.length)
        ..setRange(0, head.length, head)
        ..[head.length] = _lineFeed
        ..setRange(head.length + 1, head.length + 1 + body.length, body);
  return bytes;
}

/// The kind and the body of what [writeLinkEnvelope] wrote, or null for bytes
/// that do not start with a kind's name and a line feed. The body is returned
/// as it came: nothing of it is read here.
({LinkDocumentKind kind, Uint8List body})? readLinkEnvelope(Uint8List bytes) {
  final longestName = _kindsByName.keys.fold(
    0,
    (longest, name) => name.length > longest ? name.length : longest,
  );
  final header = Uint8List.sublistView(
    bytes,
    0,
    (longestName + 1).clamp(0, bytes.length),
  );
  final end = header.indexOf(_lineFeed);
  if (end < 0) return null;
  final kind = _kindsByName[String.fromCharCodes(bytes.sublist(0, end))];
  if (kind == null) return null;
  return (kind: kind, body: Uint8List.sublistView(bytes, end + 1));
}

const _lineFeed = 0x0a;

final _kindsByName = LinkDocumentKind.values.asNameMap();
