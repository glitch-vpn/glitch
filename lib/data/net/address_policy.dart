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

/// A resolver is held to the subscription's transport as its other addresses
/// are: a cleartext resolver named by an `https` subscription lowers the
/// security the user chose, so it is refused. Cleartext is `http` and `h2c`
/// (HTTP/2 without TLS), each with or without a `+local` suffix; `https`,
/// `tls`, `quic`, `h3`, `tcp`, `udp` and a plain address are kept.
bool resolverTransportAllowed(Uri origin, String entry) =>
    origin.scheme != 'https' || !_isCleartextHttpResolver(entry);

bool _isCleartextHttpResolver(String entry) {
  final trimmed = entry.trim().toLowerCase();
  final colon = trimmed.indexOf(':');
  if (colon <= 0) return false;

  final family = trimmed.substring(0, colon).split('+').first;
  return family == 'http' || family == 'h2c';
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
