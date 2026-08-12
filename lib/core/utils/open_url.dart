// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:url_launcher/url_launcher.dart';

/// Hands [url] to the system browser, and only then. A subscription's support
/// and site links are provider-supplied, so scheme and host are checked before
/// the launcher sees it: a `javascript:`, `file:` or `intent:` address never
/// reaches the platform, an authority-less `http:foo` is dropped for parity with
/// `isFetchableUrl`, and malformed text is dropped rather than thrown.
Future<void> openExternalUrl(String url) async {
  final uri = Uri.tryParse(url.trim());
  if (uri == null ||
      uri.host.isEmpty ||
      (!uri.isScheme('http') && !uri.isScheme('https'))) {
    return;
  }
  await launchUrl(uri, mode: LaunchMode.externalApplication);
}
