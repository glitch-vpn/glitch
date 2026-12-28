// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import '../../core/utils/untrusted_input.dart';
import '../sources/link_parser.dart';
import '../sources/link_syntax.dart';
import 'address_policy.dart';

/// A provider naming a new subscription address: `new-url` moves the whole address,
/// `new-domain` only its host. No `toString`: [newUrl] authorises a fetch the
/// way the stored address does.
class PendingMove {
  const PendingMove({this.newUrl, this.newDomain});

  final String? newUrl;
  final String? newDomain;
}

/// The address a response's `new-url` or `new-domain` moves [storedUrl] to,
/// judged against it and the fetch that carried the name ([source]: the host
/// that answered and its hops), or null when nothing is to move.
///
/// Nothing moves from a stored address or an answering host on `http`, which
/// whoever writes on that path can speak for, nor to a value the add field
/// would not take, a host the engines would read differently, the stored
/// address itself, or a target on the user's own network that the stored
/// address and the fetch are not both on: the local-address rule keys off the
/// stored address, so storing it would let the provider's `autorouting`, geo
/// and `fallback-url` addresses reach that network from then on. `new-url` wins
/// when both are named.
///
/// An unreadable value is dropped rather than failing the refresh: the field is
/// a stranger's and optional.
String? judgeMove({
  required String storedUrl,
  required PendingMove move,
  required NamingSource source,
}) {
  final stored = Uri.tryParse(storedUrl.trim());
  if (stored == null || !_isFetchable(storedUrl.trim())) return null;
  if (stored.scheme != 'https' || source.origin.scheme != 'https') return null;

  // The address that is replaced counts as much as the host that answered, and
  // a fetch answered by a fallback host is judged against both.
  final held = NamingSource(
    stored,
    everyHopOnUsersNetwork: source.everyHopOnUsersNetwork,
    anyHopHttps: false,
  );

  final target = switch ((move.newUrl, move.newDomain)) {
    (final String url, _) => _fullAddress(url),
    (_, final String domain) => _withHost(stored, domain),
    _ => null,
  };
  if (target == null || target.removeFragment() == stored.removeFragment()) {
    return null;
  }

  if (isLocalHost(target.host) &&
      !(source.onUsersNetwork && held.onUsersNetwork)) {
    return null;
  }
  if (!(source.allowsAddress(target) && held.allowsAddress(target))) {
    return null;
  }

  return target.toString();
}

bool _isFetchable(String address) =>
    address.length <= maximumLinkLength && isFetchableUrl(address);

/// An address the add field takes, whose host the engines read as it is
/// written: the link host grammar's, with no escape in the host and no trailing
/// dots that a resolver would trim.
Uri? _fullAddress(String value) {
  final address = value.trim();
  if (!_isFetchable(address) || !hasWellFormedAuthority(address)) return null;

  final uri = Uri.tryParse(address);
  if (uri == null || !isAsciiHost(uri.host)) return null;

  final hostText = _hostText(address);
  if (hostText.contains('%') || hostText.endsWith('..')) return null;
  return uri;
}

/// The host as written, with no userinfo and no port.
String _hostText(String address) {
  final rest = address.substring(address.indexOf('://') + 3);
  final end = rest.indexOf(RegExp(r'[/?#]'));
  final authority = end < 0 ? rest : rest.substring(0, end);
  final hostPart = authority.substring(authority.lastIndexOf('@') + 1);
  if (hostPart.startsWith('[')) return hostPart;
  final colon = hostPart.lastIndexOf(':');
  return colon < 0 ? hostPart : hostPart.substring(0, colon);
}

/// The stored address with its host replaced: what a bare host names, and
/// nothing a host cannot carry — no scheme, port, path, query or user.
Uri? _withHost(Uri stored, String domain) {
  final host = domain.trim();
  if (host.isEmpty || host.contains(':')) return null;

  final named = Uri.tryParse('${stored.scheme}://$host');
  if (named == null ||
      named.host != host.toLowerCase() ||
      named.hasPort ||
      named.userInfo.isNotEmpty ||
      named.hasQuery ||
      named.hasFragment ||
      (named.path.isNotEmpty && named.path != '/')) {
    return null;
  }

  try {
    return _fullAddress(stored.replace(host: named.host).toString());
  } on Object {
    return null;
  }
}
