// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:convert';

import 'deep_link_schemes.dart';

/// The link a phone's camera opens into Add configuration for one server:
/// `glitchvpn://import/<base64url of the server's own link>`, the form
/// `incomingLinkFrom` reads as an `IncomingServer`. The server's link, key
/// included, travels whole, so whoever sees the code holds the server.
String serverShareLink(String serverLink) =>
    '$ownDeepLinkScheme://import/${base64Url.encode(utf8.encode(serverLink.trim()))}';
