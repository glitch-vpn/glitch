// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import 'untrusted_input.dart';

/// Hands [url] to the system browser, and only then. A subscription's support
/// and site links are provider-supplied, so scheme and host are checked before
/// the launcher sees it: a `javascript:`, `file:` or `intent:` address never
/// reaches the platform, an authority-less `http:foo` is dropped for parity with
/// `isFetchableUrl`, and malformed text is dropped rather than thrown. Answers
/// whether a browser took it.
Future<bool> openExternalUrl(String url) async {
  final uri = _browsable(url);
  if (uri == null) return false;
  try {
    return await launchUrl(uri, mode: LaunchMode.externalApplication);
  } on PlatformException {
    return false;
  }
}

/// Whether [openExternalUrl] opens [url]; an action over an address it drops
/// would do nothing.
bool opensInBrowser(String? url) => url != null && _browsable(url) != null;

/// [url] as a person reads it to type it elsewhere, without its `https://`.
String readableAddress(String url) => displayedText(
  url.replaceFirst(RegExp('^https?://', caseSensitive: false), ''),
);

Uri? _browsable(String url) {
  final uri = Uri.tryParse(url.trim());
  return uri != null &&
          uri.host.isNotEmpty &&
          (uri.isScheme('http') || uri.isScheme('https'))
      ? uri
      : null;
}
