// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'deep_link_schemes.dart';
import 'flexible_base64.dart';

/// The raw JSON of a routing profile, peeled from whichever carrier delivered
/// it — a `routing` header, the subscription-body line of the same name, or a
/// deep link — or null when the value is not a profile at all.
///
/// A carrier holds base64 of the JSON, the JSON itself, or a link. The link is
/// `routing/` after the scheme, followed by `add/` or `onadd/` and the base64 —
/// the two differ only in whether the client activates the profile, which is not
/// this layer's call.
String? routingPayloadFrom(String raw) {
  final trimmed = raw.trim();
  if (trimmed.isEmpty) return null;

  final action = afterDeepLinkScheme(trimmed);
  return action == null ? _profileFrom(trimmed) : _fromRoutingAction(action);
}

/// The payload is cut by offset rather than read as a URI path segment: standard
/// base64 carries `/`, which a URI would split, and `Uri.fragment` would arrive
/// still percent-encoded.
String? _fromRoutingAction(String action) {
  final lower = action.toLowerCase();
  for (final prefix in const ['routing/add/', 'routing/onadd/']) {
    if (lower.startsWith(prefix)) {
      return _profileFrom(action.substring(prefix.length));
    }
  }
  return null;
}

String? _profileFrom(String payload) {
  final trimmed = payload.trim();
  if (trimmed.startsWith('{')) return trimmed;

  final decoded = decodeBase64Flexible(trimmed.replaceAll(_whitespace, ''));
  return decoded != null && decoded.trimLeft().startsWith('{') ? decoded : null;
}

final _whitespace = RegExp(r'\s');
