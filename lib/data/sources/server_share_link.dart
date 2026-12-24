// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:convert';

import 'config_blob.dart';
import 'deep_link_schemes.dart';
import 'incoming_link.dart' show maximumIncomingLinkLength;
import 'mihomo_document.dart';
import 'stored_document.dart';

/// Whether [serverLink] reads as exactly one server, the only text
/// [serverShareLink] takes.
bool isOneServerLink(String serverLink) =>
    parseConfigBlob(serverLink).servers.length == 1;

/// The link a phone's camera opens into Add configuration for one server:
/// `glitch://import/<base64url of the server's own link>`, the form
/// `incomingLinkFrom` reads as an `IncomingServer`. The server's link, key
/// included, travels whole, so whoever sees the code holds the server.
///
/// [serverLink] is one server's link: text that reads as several servers, a
/// subscription address or nothing is an [ArgumentError], since the reader
/// would take it for something else than the one server the screen shows.
String serverShareLink(String serverLink) {
  final link = serverShareLinkOrNull(serverLink);
  if (link == null) {
    // The link carries a key, so the error names its length, not the link.
    throw ArgumentError.value(
      serverLink.length,
      'serverLink',
      'not one server',
    );
  }
  return link;
}

/// [serverShareLink], or null where [serverLink] is not one server's.
String? serverShareLinkOrNull(String serverLink) =>
    isOneServerLink(serverLink)
        ? '$ownDeepLinkScheme://import/'
            '${base64Url.encode(utf8.encode(serverLink.trim()))}'
        : null;

/// The text a server is copied and shared as, readable wherever a configuration
/// is pasted. A chain needs all of its dependencies: the import link carries
/// them as one server, without inventing names or turning them into separate
/// rows. One too long for the system to open is given as it is stored, which is
/// never past what a paste reads.
String? sharedServerText(String link) {
  if (!isDocumentLink(link)) return link;
  final document = StoredDocument.read(link);
  if (document == null || !isOneServerLink(link)) return null;
  if (document.chain.length > 1) {
    final shared = serverShareLink(link);
    return shared.length <= maximumIncomingLinkLength ? shared : link;
  }
  final outbound = document.chain.single;
  if (document.mihomo) {
    final json = documentJson([
      {...outbound, 'name': document.name},
    ], mihomo: true);
    return 'proxies: $json';
  }
  return documentJson({
    'remarks': document.name,
    'outbounds': [outbound],
  }, mihomo: false);
}
