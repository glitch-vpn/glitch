// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/net/fetch_leave.dart';
import '../../../data/vpn/windows_kill_switch.dart';
import 'add_config_flow.dart';
import 'let_through_offer.dart';

/// What the kill switch has to do with step 3.1, where it goes before the
/// subscription's own reason.
sealed class KillSwitchStep {
  const KillSwitchStep();
}

/// The person can let one download through to [origin], where the provider
/// [redirected] to it or the link itself names it.
final class AskToLetThrough extends KillSwitchStep {
  const AskToLetThrough(
    this.origin, {
    required this.redirected,
    required this.namesPort,
  });

  final FetchOrigin origin;
  final bool redirected;

  /// The host alone would not say where the download goes: the port is not the
  /// scheme's own, or it is all that a redirect changed.
  final bool namesPort;

  String get address => namesPort ? origin.hostAndPort : origin.host;
}

/// The download was allowed, and there was no service to let it through: it did
/// not start or, where it is [running], it does not answer. The next press asks
/// it again for what was allowed.
final class NoServiceToLetThrough extends KillSwitchStep {
  const NoServiceToLetThrough({required this.running});

  final bool running;
}

/// The kill switch holds the download, and it cannot be let through.
final class DownloadHeld extends KillSwitchStep {
  const DownloadHeld();
}

/// Nothing holds the download any more: the next one goes as any other.
final class HoldEnded extends KillSwitchStep {
  const HoldEnded();
}

/// The download was let through and ended without an answer.
final class LetThroughFailed extends KillSwitchStep {
  const LetThroughFailed({required this.brokenOff});

  /// It was cut once under way, rather than given no way out.
  final bool brokenOff;
}

/// Where [flow]'s step 3.1 stands with the kill switch, or null where the
/// reason is the subscription's own or the app tries by itself.
KillSwitchStep? watchKillSwitchStep(WidgetRef ref, AddConfigFlow flow) {
  if (flow.appIsTrying) return null;
  final end = flow.letThroughEnd;
  switch (end) {
    case NotLetThrough():
      return const LetThroughFailed(brokenOff: false);
    case BrokenOff():
      return const LetThroughFailed(brokenOff: true);
    case NeedsOrigin() || NoServiceAnswer() || null:
      break;
  }

  final origin = flow.originToLetThrough;
  final holdsBack = flow.killSwitchHolds || end != null;
  if (origin != null &&
      ref.watch(
        letThroughOfferedProvider(afterFailedFetch: !flow.killSwitchHolds),
      )) {
    return switch (end) {
      NoServiceAnswer(:final running) => NoServiceToLetThrough(
        running: running,
      ),
      _ => AskToLetThrough(
        origin,
        redirected: end != null,
        namesPort: !origin.hasDefaultPort || flow.hostIsAllowed(origin.host),
      ),
    };
  }
  if (!holdsBack) return null;
  return ref.watch(windowsKillSwitchHoldsProvider)
      ? const DownloadHeld()
      : const HoldEnded();
}
