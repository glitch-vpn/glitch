// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:io' show HttpStatus;

import '../../core/utils/untrusted_input.dart';

/// Unlike `HttpClientResponse.isRedirect`, a `303` is not followed.
bool isFollowedRedirect(int status) =>
    status == HttpStatus.movedPermanently ||
    status == HttpStatus.found ||
    status == HttpStatus.temporaryRedirect ||
    status == HttpStatus.permanentRedirect;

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
///
/// A host written outside ASCII is refused: the dialler may map it to an
/// address this cannot read.
bool localTargetAllowed(Uri origin, Uri to) =>
    isAsciiHost(to.host) && (!isLocalHost(to.host) || isLocalHost(origin.host));

/// Whether a DNS resolver, which is not a URL, may be used under [origin], the
/// subscription that named it. An entry this cannot read is refused, because
/// the engine would still take it verbatim, and one dialled from the device in
/// cleartext lowers the security of an `https` origin. A null [origin] is the
/// strictest case: https, and not on the user's own network.
bool resolverAllowed(Uri? origin, String entry) {
  final inUsersNetwork = origin != null && isLocalHost(origin.host);
  return (inUsersNetwork || resolverIsLocal(entry) == false) &&
      resolverTransportAllowed(origin, entry);
}

/// Whether [entry] may be used under [origin]'s transport. A null [origin] is
/// held to https.
bool resolverTransportAllowed(Uri? origin, String entry) =>
    (origin != null && origin.scheme != 'https') ||
    !_isCleartextDirectResolver(entry);

bool _isCleartextDirectResolver(String entry) {
  final trimmed = entry.trim().toLowerCase();
  if (trimmed == 'localhost') return true;

  // An entry Uri cannot read, such as `http://[x`, is judged by what precedes
  // its first colon, which is what the engines take for its scheme.
  final colon = trimmed.indexOf(':');
  final scheme =
      Uri.tryParse(trimmed)?.scheme ??
      (colon > 0 ? trimmed.substring(0, colon) : '');
  final parts = scheme.split('+');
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
