// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/net/fetch_leave.dart';
import '../../../data/vpn/windows_kill_switch.dart';
import 'let_through_offer.dart';

/// What the last download of one subscription left the kill switch to answer
/// for, whoever asked for it: the add stepper or an update.
@immutable
class HeldDownload {
  const HeldDownload({
    required this.ownOrigin,
    this.refused = false,
    this.unanswered = false,
    this.leave,
    this.end,
  });

  /// Where the subscription's own address goes, or null where it is never let
  /// through.
  final FetchOrigin? ownOrigin;

  /// The kill switch refused it, and nothing was asked.
  final bool refused;

  /// It went as any other and the address did not answer.
  final bool unanswered;

  /// The person's leave it went with, null where it went without.
  final FetchLeave? leave;

  /// How it ended, where that and not the subscription is why no answer came.
  final LetThroughEnd? end;

  /// What the next leave would let it reach: the subscription's own origin
  /// where nothing was asked or nothing answered, or the one the provider
  /// redirected to. Null where the download gives nothing to ask about.
  FetchOrigin? get originToLetThrough => switch (end) {
    NeedsOrigin(:final origin) => origin,
    NotLetThrough() || BrokenOff() => null,
    NoServiceAnswer() => ownOrigin,
    null => refused || leave == null && unanswered ? ownOrigin : null,
  };

  /// The leave a press gives: [originToLetThrough], and what was allowed on the
  /// way to it.
  FetchLeave? get nextLeave {
    final origin = originToLetThrough;
    if (origin == null) return null;
    return FetchLeave({
      if (end is NeedsOrigin || end is NoServiceAnswer) ...?leave?.origins,
      origin,
    });
  }

  /// Whether the last leave was for [host], at whatever port.
  bool _hostIsAllowed(String host) =>
      leave?.origins.any((origin) => origin.host == host) ?? false;

  /// Where it stands with the kill switch, or null where the reason is the
  /// subscription's own. [offered]: the person can be asked to let a download
  /// through; [holds]: the kill switch refuses an ordinary one.
  KillSwitchStep? step({required bool offered, required bool holds}) {
    switch (end) {
      case NotLetThrough():
        return const LetThroughFailed(brokenOff: false);
      case BrokenOff():
        return const LetThroughFailed(brokenOff: true);
      case NeedsOrigin() || NoServiceAnswer() || null:
        break;
    }

    final origin = originToLetThrough;
    if (origin != null && offered) {
      return switch (end) {
        NoServiceAnswer(:final running) => NoServiceToLetThrough(
          running: running,
        ),
        _ => AskToLetThrough(
          origin,
          redirected: end != null,
          namesPort: !origin.hasDefaultPort || _hostIsAllowed(origin.host),
        ),
      };
    }
    if (!refused && end == null) return null;
    return holds ? const DownloadHeld() : const HoldEnded();
  }
}

/// What the kill switch has to do with a download, where it goes before the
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

/// Where [download] stands with the kill switch.
KillSwitchStep? watchKillSwitchStep(WidgetRef ref, HeldDownload download) =>
    download.step(
      offered: ref.watch(
        letThroughOfferedProvider(afterFailedFetch: !download.refused),
      ),
      holds: ref.watch(windowsKillSwitchHoldsProvider),
    );
