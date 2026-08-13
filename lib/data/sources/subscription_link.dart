// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import '../../core/utils/untrusted_input.dart';
import 'deep_link_schemes.dart';
import 'flexible_base64.dart';

/// The subscription address to fetch from what the user pasted or a deep link
/// handed over, or null when the input is not a subscription at all.
///
/// Two shapes qualify: a lone http(s) address, and an import deep link —
/// `<scheme>://import/<payload>` (incy) or `<scheme>://add/<payload>` (happ),
/// the scheme drawn from the set routing delivery already accepts. The payload
/// is the subscription URL, plain or base64. Everything else — a config scheme,
/// a multi-line paste, a raw INI — is not one, and belongs to the config parser.
String? subscriptionUrlFrom(String input) {
  final imported = _importedSubscriptionUrl(input.trim());
  if (imported != null) return imported;

  final lines = [
    for (final line in input.split('\n'))
      if (line.trim().isNotEmpty) line.trim(),
  ];
  return lines.length == 1 && isFetchableUrl(lines.single)
      ? lines.single
      : null;
}

String? _importedSubscriptionUrl(String value) {
  final schemeEnd = value.indexOf('://');
  if (schemeEnd <= 0) return null;
  if (!deepLinkSchemes.contains(value.substring(0, schemeEnd).toLowerCase())) {
    return null;
  }

  final rest = value.substring(schemeEnd + 3);
  final lower = rest.toLowerCase();
  for (final action in const ['import/', 'add/']) {
    if (lower.startsWith(action)) {
      return _resolvePayload(rest.substring(action.length));
    }
  }
  return null;
}

/// The payload is the address itself or base64 of it; the plain form is tried
/// first so a bare URL is never fed through the decoder. One that is neither a
/// fetchable address nor base64 of one is refused rather than dialled.
String? _resolvePayload(String payload) {
  final trimmed = payload.trim();
  if (isFetchableUrl(trimmed)) return trimmed;

  final decoded = decodeBase64Flexible(trimmed)?.trim();
  return decoded != null && isFetchableUrl(decoded) ? decoded : null;
}
