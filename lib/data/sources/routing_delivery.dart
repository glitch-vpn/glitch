// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'flexible_base64.dart';

/// The raw JSON of a routing profile, peeled from whichever carrier delivered
/// it, or null when the input is not a routing payload at all.
///
/// A `routing` header or a subscription-body line is either base64 of the JSON
/// or a link; a deep link is the link form. The link is `<scheme>://routing/`
/// followed by `add/` or `onadd/` and the base64 — the two differ only in
/// whether the client activates the profile, which is not this layer's call.
String? routingPayloadFrom(String raw) {
  final trimmed = raw.trim();
  if (trimmed.isEmpty) return null;

  return _decodeProfilePayload(_peelRoutingLink(trimmed) ?? trimmed);
}

/// The base64 after a routing link's `add/` or `onadd/`, or null for any other
/// link. The payload is cut by offset rather than read as a URI path segment:
/// standard base64 carries `/`, which a URI would split, and `Uri.fragment`
/// would arrive still percent-encoded.
String? _peelRoutingLink(String value) {
  final schemeEnd = value.indexOf('://');
  if (schemeEnd <= 0) return null;
  if (!_schemes.contains(value.substring(0, schemeEnd).toLowerCase())) {
    return null;
  }

  final rest = value.substring(schemeEnd + 3);
  final lower = rest.toLowerCase();
  for (final action in const ['routing/add/', 'routing/onadd/']) {
    if (lower.startsWith(action)) return rest.substring(action.length);
  }
  return null;
}

String? _decodeProfilePayload(String payload) {
  final trimmed = payload.trim();
  if (trimmed.startsWith('{')) return trimmed;

  final decoded = decodeBase64Flexible(trimmed.replaceAll(_whitespace, ''));
  return decoded != null && decoded.trimLeft().startsWith('{') ? decoded : null;
}

const _schemes = {'glitchvpn', 'glitch', 'happ', 'incy'};

final _whitespace = RegExp(r'\s');
