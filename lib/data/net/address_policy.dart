// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import '../../core/utils/untrusted_input.dart';

/// Whether a redirect may be followed. A hop may keep or raise the transport's
/// security but never lower it: `https→http` would send the URL's token and
/// `x-hwid` in cleartext by our own hand. It may only land on a scheme the app
/// dials — `file:` and `data:` are not fetches.
bool redirectAllowed(Uri from, Uri to) => switch (to.scheme) {
  'https' => true,
  'http' => from.scheme == 'http',
  _ => false,
};

/// Whether an address that arrived over the wire may be dialled at all. The
/// addresses inside the user's own network are the ones a subscription had no
/// business naming — a router, a printer, a debug listener — and they are
/// allowed only when the subscription is itself served from there, which is the
/// case where the user stood that server up on purpose.
bool localTargetAllowed(Uri origin, Uri to) =>
    !isLocalHost(to.host) || isLocalHost(origin.host);

/// The same rule for a DNS resolver, which is not a URL: a public subscription
/// keeps only the entries positively known to be public, because one this cannot
/// read is one the engine would still take verbatim.
bool localResolverAllowed(Uri origin, String entry) =>
    isLocalHost(origin.host) || resolverIsLocal(entry) == false;

/// The origin an address is judged against when nothing vouches for it: https,
/// and not in the user's own network. A pasted routing link and a provider with
/// no known subscription are held to it.
final strictestOrigin = Uri.parse('https://origin.invalid');

/// A resolver is held to the subscription's transport as its other addresses
/// are: a resolver that is cleartext and dialled from the device itself,
/// outside the tunnel, lowers the security the user chose, so an `https`
/// subscription may not name it. That is `http` and `h2c` (HTTP/2 without TLS)
/// with or without a `+local` suffix, `tcp+local`, `udp+local` and `localhost`.
/// The encrypted ones (`https`, `tls`, `quic`, `h3`) and the ones that travel
/// through the tunnel (`tcp`, `udp`, a plain address) are kept.
bool resolverTransportAllowed(Uri origin, String entry) =>
    origin.scheme != 'https' || !_isCleartextDirectResolver(entry);

bool _isCleartextDirectResolver(String entry) {
  final trimmed = entry.trim().toLowerCase();
  if (trimmed == 'localhost') return true;

  final colon = trimmed.indexOf(':');
  if (colon <= 0) return false;

  final parts = trimmed.substring(0, colon).split('+');
  final family = parts.first;
  if (family == 'http' || family == 'h2c' || family == 'localhost') return true;
  return (family == 'tcp' || family == 'udp') && parts.contains('local');
}

/// The address a redirect points at, or null when it must not be followed:
/// there is no `Location`, or one of the two policies refused it.
///
/// The scheme is judged against [from], the hop that answered. The address is
/// judged against both [origin], the address the app already trusted, and [from]
/// — a chain may not walk from a public host into the user's network one
/// `Location` at a time, and a local subscription that redirects out to a public
/// host does not lend that host its own freedom to name local addresses.
Uri? redirectTarget({
  required Uri origin,
  required Uri from,
  required String? location,
}) {
  if (location == null) return null;

  final to = Uri.tryParse(location);
  if (to == null) return null;

  final target = from.resolveUri(to);
  return redirectAllowed(from, target) &&
          localTargetAllowed(origin, target) &&
          localTargetAllowed(from, target)
      ? target
      : null;
}
