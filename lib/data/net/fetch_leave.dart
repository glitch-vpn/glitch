// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import '../../core/utils/untrusted_input.dart';

/// Where a request goes, without what it asks for: the scheme, the host and the
/// port. It is what the person is shown, and what they let through.
final class FetchOrigin {
  FetchOrigin.of(Uri address)
    : scheme = address.scheme,
      host = address.host,
      port = address.port;

  final String scheme;
  final String host;
  final int port;

  bool get isEncrypted => scheme == 'https';

  /// Whether an address of this scheme can leave the port out.
  bool get hasDefaultPort =>
      !Uri(scheme: scheme, host: host, port: port).hasPort;

  /// As an address writes it, an IPv6 host in brackets.
  String get hostAndPort => Uri(host: host, port: port).authority;

  @override
  bool operator ==(Object other) =>
      other is FetchOrigin &&
      other.scheme == scheme &&
      other.host == host &&
      other.port == port;

  @override
  int get hashCode => Object.hash(scheme, host, port);

  /// Without the host, which a log does not keep.
  @override
  String toString() => 'FetchOrigin($scheme)';
}

/// The origin to name when asking to let the download of [url] through, or null
/// for an address that is never let through: one the app does not fetch, and one
/// on the user's own network, which the service does not dial.
FetchOrigin? letThroughOriginOf(String url) {
  final address = Uri.tryParse(url.trim());
  if (address == null || !isFetchableUrl(url) || isLocalHost(address.host)) {
    return null;
  }
  return FetchOrigin.of(address);
}

/// The person's word that one download of one subscription may pass the Windows
/// kill switch, to [origins] and nowhere else. It is spent with that download:
/// another press makes another.
class FetchLeave {
  FetchLeave(this.origins);

  final Set<FetchOrigin> origins;
  final _cancelled = Completer<void>();
  bool _spent = false;

  bool allows(Uri address) => origins.contains(FetchOrigin.of(address));

  /// Takes the leave for a download, its redirects within [origins] included.
  /// False when one has taken it already.
  bool spend() {
    if (_spent) return false;
    return _spent = true;
  }

  bool get isCancelled => _cancelled.isCompleted;
  Future<void> get cancelled => _cancelled.future;

  /// Ends the download at once and closes its connection.
  void cancel() {
    if (!_cancelled.isCompleted) _cancelled.complete();
  }
}

/// Why a download that was let through ended without an answer, where the reason
/// is the leave's and not the address's.
sealed class LetThroughEnd {
  const LetThroughEnd();
}

/// The provider redirected to [origin], which the person has not let through.
/// Nothing was sent there.
final class NeedsOrigin extends LetThroughEnd {
  const NeedsOrigin(this.origin);

  final FetchOrigin origin;
}

/// The service gave no way past the kill switch, or the leave was spent.
final class NotLetThrough extends LetThroughEnd {
  const NotLetThrough();
}

/// There was no service to give the way, and nobody was asked for the
/// subscription: it is not running and did not start or, where it is [running],
/// it does not answer or is older than the app.
final class NoServiceAnswer extends LetThroughEnd {
  const NoServiceAnswer({required this.running});

  final bool running;
}

/// The connection was cut: by a cancel, by the service (a connect, a change of
/// the switch or of the user, sleep), or by the host, which looks the same.
final class BrokenOff extends LetThroughEnd {
  const BrokenOff();
}
