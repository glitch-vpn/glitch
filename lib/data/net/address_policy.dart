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

/// Where the addresses a response names came from: the subscription's address
/// and what the fetch did on the way. The two facts about the hops are all the
/// transport reports, never an address, because the address a redirect ends on
/// is a credential's neighbour and stays inside the transport.
///
/// What a response names is judged against the strictest of the origin and the
/// hops. It may name the user's own network only when the origin and every hop
/// are on it, and it may name cleartext only when neither the origin nor any hop
/// used `https`.
class NamingSource {
  const NamingSource(
    this.origin, {
    required this.everyHopOnUsersNetwork,
    required this.anyHopHttps,
  });

  /// A fetch that went nowhere but to [origin].
  NamingSource.direct(this.origin)
    : everyHopOnUsersNetwork = true,
      anyHopHttps = false;

  final Uri origin;
  final bool everyHopOnUsersNetwork;
  final bool anyHopHttps;

  bool get onUsersNetwork => everyHopOnUsersNetwork && isLocalHost(origin.host);

  bool get https => origin.scheme == 'https' || anyHopHttps;

  /// The same source after a further fetch whose hops are described by the two
  /// facts: each one can only tighten what was already known.
  NamingSource after({
    required bool everyHopOnUsersNetwork,
    required bool anyHopHttps,
  }) => NamingSource(
    origin,
    everyHopOnUsersNetwork:
        this.everyHopOnUsersNetwork && everyHopOnUsersNetwork,
    anyHopHttps: this.anyHopHttps || anyHopHttps,
  );

  /// Whether an address a response named may be dialled: a scheme the app
  /// dials that does not lower the transport, and a host on the user's own
  /// network only when this source is wholly on it.
  bool allowsAddress(Uri address) =>
      switch (address.scheme) {
        'https' => true,
        'http' => !https,
        _ => false,
      } &&
      isAsciiHost(address.host) &&
      (!isLocalHost(address.host) || onUsersNetwork);

  /// Whether a DNS resolver, which is not a URL, may be used. An entry this
  /// cannot read is refused, because the engine would still take it verbatim.
  bool allowsResolver(String entry) =>
      _resolverAllowed(entry, onUsersNetwork: onUsersNetwork, https: https);
}

/// Whether a DNS resolver may be used under [origin], the subscription that
/// named it, as read from the stored address. A null [origin] is the strictest
/// case: https, and not on the user's own network.
bool resolverAllowed(Uri? origin, String entry) => _resolverAllowed(
  entry,
  onUsersNetwork: origin != null && isLocalHost(origin.host),
  https: origin == null || origin.scheme == 'https',
);

bool _resolverAllowed(
  String entry, {
  required bool onUsersNetwork,
  required bool https,
}) =>
    (onUsersNetwork || resolverIsLocal(entry) == false) &&
    (!https || !_isCleartextDirectResolver(entry));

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
