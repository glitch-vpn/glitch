// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import '../../core/utils/untrusted_input.dart';
import 'deep_link_schemes.dart';
import 'flexible_base64.dart';

/// What a routing carrier asked for.
sealed class RoutingDelivery {
  const RoutingDelivery();
}

/// A profile to attach, as the raw JSON peeled from the carrier.
final class RoutingProfileDelivered extends RoutingDelivery {
  const RoutingProfileDelivered(this.json);

  final String json;
}

/// A profile to fetch rather than one delivered inline: `autorouting` names the
/// address it lives at. The address is the caller's to dial — nothing here goes
/// to the network.
final class RoutingProfileAt extends RoutingDelivery {
  const RoutingProfileAt(this.url);

  final String url;
}

/// The provider taking its rules back. It is not the same as sending no carrier
/// at all: absence leaves what was delivered standing, this asks for it to go.
final class RoutingWithdrawn extends RoutingDelivery {
  const RoutingWithdrawn();
}

/// What a `routing` header, the subscription-body line of the same name or a
/// deep link asked for, or null when the value carries neither a profile nor a
/// withdrawal.
///
/// A carrier holds base64 of the JSON, the JSON itself, or a link. The link is
/// `routing/` after the scheme, followed by `add/` or `onadd/` and the base64 —
/// the two differ only in whether the client activates the profile, which is not
/// this layer's call — or by `off`, which a header spells as the bare word.
/// `autorouting/` carries an address instead of a payload. A link's payload may
/// be percent-encoded, which is resolved before it is read.
RoutingDelivery? routingDeliveryFrom(String raw) {
  final trimmed = raw.trim();
  if (trimmed.isEmpty) return null;
  if (trimmed.toLowerCase() == 'off') return const RoutingWithdrawn();

  final action = afterDeepLinkScheme(trimmed);
  return action == null ? _profileFrom(trimmed) : _fromRoutingAction(action);
}

/// The payload is cut by offset rather than read as a URI path segment: standard
/// base64 carries `/`, which a URI would split, and `Uri.fragment` would arrive
/// still percent-encoded.
RoutingDelivery? _fromRoutingAction(String action) {
  final lower = action.toLowerCase();
  if (lower == 'routing/off') return const RoutingWithdrawn();

  for (final prefix in const ['routing/add/', 'routing/onadd/']) {
    if (lower.startsWith(prefix)) {
      return _profileFrom(percentDecoded(action.substring(prefix.length)));
    }
  }
  for (final prefix in const ['autorouting/add/', 'autorouting/onadd/']) {
    if (lower.startsWith(prefix)) {
      final url = action.substring(prefix.length).trim();
      return url.isEmpty ? null : RoutingProfileAt(url);
    }
  }
  return null;
}

RoutingDelivery? _profileFrom(String payload) {
  final trimmed = payload.trim();
  if (trimmed.startsWith('{')) return RoutingProfileDelivered(trimmed);

  final decoded = decodeBase64Flexible(trimmed.replaceAll(_whitespace, ''));
  return decoded != null && decoded.trimLeft().startsWith('{')
      ? RoutingProfileDelivered(decoded)
      : null;
}

final _whitespace = RegExp(r'\s');
