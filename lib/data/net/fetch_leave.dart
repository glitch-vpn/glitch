// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import '../../core/utils/untrusted_input.dart';

/// The origin of [address], its scheme, host and port alone: what the person is
/// shown, and what they let through.
Uri fetchOriginOf(Uri address) => Uri.parse(address.origin);

/// The origin to name when asking to let the download of [url] through, or null
/// for an address that is never let through: one the app does not fetch, and one
/// on the user's own network, which the service does not dial.
Uri? letThroughOriginOf(String url) {
  final address = Uri.tryParse(url.trim());
  if (address == null || !isFetchableUrl(url) || isLocalHost(address.host)) {
    return null;
  }
  return fetchOriginOf(address);
}

/// The person's word that one download of one subscription may pass the Windows
/// kill switch: to [origins], and wherever its provider leads it over `https`.
/// Every press makes a new one, and it is void once that download has ended.
class FetchLeave {
  FetchLeave(this.origins, {this.reachesAnyHttp = false});

  /// What the person was asked about.
  final Set<Uri> origins;

  /// Whether they were told that not all is encrypted, of every subscription at
  /// once. Otherwise [origins] are the only ones it may reach over plain `http`.
  final bool reachesAnyHttp;

  /// The time this download has had, without its waits for a turn.
  final taken = Stopwatch();

  /// Whether a host of this download has been connected to, TLS or not.
  bool isUsed = false;

  /// Why the download ended without an answer, where the reason is the leave's
  /// and not the address's. The download writes it.
  LetThroughEnd? end;

  final _cancelled = Completer<void>();

  bool allows(Uri address) =>
      address.isScheme('https') ||
      reachesAnyHttp ||
      origins.contains(fetchOriginOf(address));

  bool get isCancelled => _cancelled.isCompleted;
  Future<void> get cancelled => _cancelled.future;

  /// Ends the download at once and closes its connection. Nothing is asked with
  /// this leave from then on.
  void cancel() {
    if (!isCancelled) _cancelled.complete();
  }
}

sealed class LetThroughEnd {
  const LetThroughEnd();
}

/// The download leads to [origin] over plain `http`, which the person has not
/// let through. Nothing was sent there.
final class NeedsOrigin extends LetThroughEnd {
  const NeedsOrigin(this.origin);

  final Uri origin;
}

/// The service gave no way past the kill switch.
final class NotLetThrough extends LetThroughEnd {
  const NotLetThrough();
}

/// There was no service to give the way, and nobody was asked for the
/// subscription.
final class NoServiceAnswer extends LetThroughEnd {
  const NoServiceAnswer();
}

/// The connection was cut: by a cancel, by the service (a connect, a change of
/// the switch or of the user, sleep), or by the host, which looks the same.
final class BrokenOff extends LetThroughEnd {
  const BrokenOff();
}
