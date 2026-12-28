// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:io' show HttpHeaders, HttpStatus;

import '../../core/utils/untrusted_input.dart';

/// Every request is a GET, so a `303` is followed as the `302` is.
bool isFollowedRedirect(int status) =>
    status == HttpStatus.movedPermanently ||
    status == HttpStatus.found ||
    status == HttpStatus.seeOther ||
    status == HttpStatus.temporaryRedirect ||
    status == HttpStatus.permanentRedirect;

/// Whether a redirect may be followed. A hop may keep or raise the transport's
/// security but never lower it: `https→http` would send the URL's token and
/// `x-hwid` in cleartext by our own hand. It may only land on a scheme the app
/// dials — `file:` and `data:` are not fetches.
bool redirectAllowed(Uri from, Uri to) =>
    _schemeAllowed(to.scheme, heldToHttps: from.scheme != 'http');

bool _schemeAllowed(String scheme, {required bool heldToHttps}) =>
    switch (scheme) {
      'https' => true,
      'http' => !heldToHttps,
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
    _hostAllowed(to.host, onUsersNetwork: isLocalHost(origin.host));

bool _hostAllowed(String host, {required bool onUsersNetwork}) =>
    isAsciiHost(host) && (!isLocalHost(host) || onUsersNetwork);

/// The addresses a fetch asked, with its trust limits and permanent redirects.
/// Every hop is added, the first included.
class HopTrail {
  final List<Uri> asked = [];
  bool get redirected => asked.length > 1;

  bool everyHopOnUsersNetwork = true;
  bool anyHopHttps = false;

  bool _permanent = true;
  Uri? movedTo;
  String? newUrl;
  String? newDomain;

  /// Whether the last redirect led from `https` to plain `http`, which is refused
  /// ([redirectAllowed]).
  bool endedAtInsecureRedirect = false;

  void redirect(int status, HttpHeaders headers, Uri? next) {
    if (!redirected) {
      newUrl = headers['new-url']?.singleOrNull;
      newDomain = headers['new-domain']?.singleOrNull;
    }
    final from = asked.last;
    final location = Uri.tryParse(
      headers.value(HttpHeaders.locationHeader) ?? '',
    );
    endedAtInsecureRedirect =
        location != null &&
        from.isScheme('https') &&
        from.resolveUri(location).isScheme('http');
    _permanent &=
        status == HttpStatus.movedPermanently ||
        status == HttpStatus.permanentRedirect;
    if (_permanent && next != null) {
      movedTo = next.host == asked.firstOrNull?.host ? null : next;
    }
  }

  void add(Uri hop) {
    asked.add(hop);
    everyHopOnUsersNetwork &= isLocalHost(hop.host);
    anyHopHttps |= hop.scheme == 'https';
  }
}

/// Where the addresses a response names came from: the subscription's address
/// and what the fetch did on the way.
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

  bool get heldToHttps => origin.scheme == 'https' || anyHopHttps;

  NamingSource after({
    required bool everyHopOnUsersNetwork,
    required bool anyHopHttps,
  }) => NamingSource(
    origin,
    everyHopOnUsersNetwork:
        this.everyHopOnUsersNetwork && everyHopOnUsersNetwork,
    anyHopHttps: this.anyHopHttps || anyHopHttps,
  );

  bool allowsAddress(Uri address) =>
      _schemeAllowed(address.scheme, heldToHttps: heldToHttps) &&
      _hostAllowed(address.host, onUsersNetwork: onUsersNetwork);

  bool allowsResolver(String entry) => _resolverAllowed(
    entry,
    onUsersNetwork: onUsersNetwork,
    heldToHttps: heldToHttps,
  );
}

/// Whether a geo address a subscription's group stores may be dialled, judged as
/// at delivery against the stored subscription address [origin], the one answer
/// that is still known. A null [origin] is the strictest case: https, and not on
/// the user's own network.
bool storedGeoAddressAllowed(Uri? origin, String address) {
  final parsed = Uri.tryParse(address.trim());
  if (parsed == null) return false;
  return _schemeAllowed(
        parsed.scheme,
        heldToHttps: origin == null || origin.scheme == 'https',
      ) &&
      _hostAllowed(
        parsed.host,
        onUsersNetwork: origin != null && isLocalHost(origin.host),
      );
}

/// Whether a DNS resolver may be used under [origin], the subscription that
/// named it, as read from the stored address. A null [origin] is the strictest
/// case: https, and not on the user's own network.
bool resolverAllowed(Uri? origin, String entry) => _resolverAllowed(
  entry,
  onUsersNetwork: origin != null && isLocalHost(origin.host),
  heldToHttps: origin == null || origin.scheme == 'https',
);

bool _resolverAllowed(
  String entry, {
  required bool onUsersNetwork,
  required bool heldToHttps,
}) =>
    (onUsersNetwork || resolverIsLocal(entry) == false) &&
    (!heldToHttps || !_isCleartextDirectResolver(entry));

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
