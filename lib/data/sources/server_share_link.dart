// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:convert';

import 'config_blob.dart';
import 'deep_link_schemes.dart';

/// Whether [serverLink] reads as exactly one server, the only text
/// [serverShareLink] takes.
bool isOneServerLink(String serverLink) =>
    parseConfigBlob(serverLink).servers.length == 1;

/// The link a phone's camera opens into Add configuration for one server:
/// `glitchvpn://import/<base64url of the server's own link>`, the form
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
